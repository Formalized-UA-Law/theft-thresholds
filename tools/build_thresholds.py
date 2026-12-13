#!/usr/bin/env python3
"""Tie the theft-threshold kernel to lines of two codes.

Article 51 of the Code of Administrative Offences splits petty theft by
value: ``не перевищує 0,5`` in part one, ``становить від 0,5 до двох`` in
part two. The note to article 185 of the Criminal Code names significant
damage (``від ста до двохсот п'ятдесяти``), large size (``в двісті
п'ятдесят і більше разів``) and especially large size (``в шістсот і
більше разів``). Article 165-1 of the Code of Administrative Offences is a
control case: ``не перевищує трьохсот`` against ``більше трьохсот``.

Article 289 of the Criminal Code repeats the meeting at two hundred fifty
inside its own parts two and three.

Every mention of the tax-free minimum in both codes is classified. A
sanction line, a line that names a fine, and the articles that only set
fine sizes are counted and not read. Every other mention must match one
known wording of a value condition, or the build stops. The conditions
are then compared inside each article: a closed high end that equals a
closed low end is a meeting, a closed high end that equals a strict low
end is a clean cut.
"""

from __future__ import annotations

import hashlib
import json
import math
import re
import subprocess
import sys
from collections import defaultdict
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
DEFAULT_CORPUS = ROOT.parent / "source-of-truth"
DEFAULT_SKELETON = ROOT.parent / "skeleton"

CORPUS_COMMIT = "736055ecb1cecf8a1a739a04ae59545ebcbd44fd"
SKELETON_COMMIT = "19efb0127dc0829e390e164e9a661e62ed630a57"

ACTS = [
    {
        "act": "administrativeOffenses",
        "nreg": "8073-10",
        "editionDate": "2026-11-15",
        "sourceSha256": "3293361485b42657a2fd5fc686e196c3d4987e95e2076b4b0251d962e25759b0",
        "articles": 784,
        "scope": {"51": "theft", "165-1": "control"},
    },
    {
        "act": "criminal",
        "nreg": "2341-14",
        "editionDate": "2026-11-28",
        "sourceSha256": "eb134ee0ddcfbbf2c7dc6dbfc50c2d7ab06377df36506bbe954c23a2fa3d8d61",
        "articles": 566,
        "scope": {"185": "note", "289": "vehicle"},
    },
]

SURVEY_KINDS = ("sanction", "fine", "rate", "cap", "band", "atLeast", "above")

HEADING_RE = re.compile(r"^###### Стаття\s+(\d+(?:\s*-\s*\d+)*)\.?\s*(.*)$")
SECTION_RE = re.compile(r"^#{1,5}\s+\S")
PART_RE = re.compile(r"^(\d+)\\\.(?:\s|$)")
LINK_RE = re.compile(r"\[([^\]]*)\]\([^)]*\)")

MINIMUM_STEM = "неоподатковуван"
SUBSISTENCE_STEM = "прожитков"
UNIT_STEMS = {MINIMUM_STEM: "taxFreeMinimum", SUBSISTENCE_STEM: "subsistenceMinimum"}
SANCTION_STARTS = ("тягне", "тягнуть", "карається", "караються")
UNITS = {
    "один": 1, "одна": 1, "одну": 1, "одного": 1, "однієї": 1, "одному": 1,
    "два": 2, "дві": 2, "двох": 2,
    "три": 3, "трьох": 3,
    "чотири": 4, "чотирьох": 4,
    "п'ять": 5, "п'яти": 5, "п'ятьом": 5,
    "шість": 6, "шести": 6,
    "сім": 7, "семи": 7,
    "вісім": 8, "восьми": 8,
    "дев'ять": 9, "дев'яти": 9,
    "десять": 10, "десяти": 10,
    "одинадцять": 11, "одинадцяти": 11,
    "дванадцять": 12, "дванадцяти": 12,
    "тринадцять": 13, "тринадцяти": 13,
    "чотирнадцять": 14, "чотирнадцяти": 14,
    "п'ятнадцять": 15, "п'ятнадцяти": 15,
    "шістнадцять": 16, "шістнадцяти": 16,
    "сімнадцять": 17, "сімнадцяти": 17,
    "вісімнадцять": 18, "вісімнадцяти": 18,
    "дев'ятнадцять": 19, "дев'ятнадцяти": 19,
    "двадцять": 20, "двадцяти": 20,
    "тридцять": 30, "тридцяти": 30,
    "сорок": 40, "сорока": 40,
    "п'ятдесят": 50, "п'ятдесяти": 50,
    "шістдесят": 60, "шістдесяти": 60,
    "сімдесят": 70, "сімдесяти": 70,
    "вісімдесят": 80, "вісімдесяти": 80,
    "дев'яносто": 90, "дев'яноста": 90,
    "сто": 100, "ста": 100,
    "двісті": 200, "двохсот": 200,
    "триста": 300, "трьохсот": 300,
    "чотириста": 400, "чотирьохсот": 400,
    "п'ятсот": 500, "п'ятисот": 500,
    "шістсот": 600, "шестисот": 600,
    "сімсот": 700, "семисот": 700,
    "вісімсот": 800, "восьмисот": 800,
    "дев'ятсот": 900, "дев'ятисот": 900,
}
SCALES = {
    "тисяча": 1000, "тисячу": 1000, "тисячі": 1000, "тисяч": 1000,
    "мільйон": 1000000, "мільйони": 1000000, "мільйонів": 1000000,
}
DECIMAL_RE = re.compile(r"^(\d+),(\d+)$")
DIGITS_RE = re.compile(r"^\d+$")
FILLER = {"установлений", "встановлений", "установлених", "встановлених", "законодавством", "законом", "рівень"}
EXCEED = {"перевищує", "перевищують"}
JOINERS = {"і", "чи", "або", "та"}
FINE_STEM = "штраф"
FINE_ARTICLES = {"criminal": {"53", "96-7"}}
NUM = r"([0-9а-яіїєґ', ]+?)"
FINE_RE = re.compile(rf"штрафу від {NUM} до {NUM} {MINIMUM_STEM}")
TERM_RE = re.compile(rf"позбавленням волі на строк від {NUM} до {NUM} років")


class ParseError(ValueError):
    pass


def parse_key(raw: str) -> tuple[int, ...]:
    parts = tuple(int(piece) for piece in re.split(r"\s*-\s*", raw) if piece)
    if not parts or len(parts) > 3 or any(part <= 0 for part in parts):
        raise ParseError(f"article key: {raw}")
    return parts


def code_of(key: tuple[int, ...]) -> int:
    a = key[0]
    b = key[1] if len(key) > 1 else 0
    c = key[2] if len(key) > 2 else 0
    if b >= 100 or c >= 100:
        raise ParseError(f"article key does not fit the code: {key}")
    return a * 10000 + b * 100 + c


def article_label(key: tuple[int, ...]) -> str:
    return "-".join(str(part) for part in key)


def soften(line: str) -> str:
    text = (
        line.replace("\u2019", "'")
        .replace("\u2018", "'")
        .replace("\u02bc", "'")
        .replace("`", "'")
    )
    text = LINK_RE.sub(r"\1", text)
    text = re.sub(r"<[^>]+>", " ", text)
    text = text.replace("\\", "")
    text = text.lower()
    text = re.sub(r"[^0-9a-zа-яіїєґ',\s]", " ", text)
    text = re.sub(r"(?<!\d),|,(?!\d)", " ", text)
    return re.sub(r"\s+", " ", text).strip()




def is_number_word(word: str) -> bool:
    return (
        word in UNITS
        or word in SCALES
        or DECIMAL_RE.match(word) is not None
        or DIGITS_RE.match(word) is not None
    )


def number_of(phrase: str) -> tuple[int, int]:
    words = phrase.split()
    if not words:
        raise ParseError("empty number")
    decimal = DECIMAL_RE.match(words[0])
    if decimal:
        if len(words) != 1:
            raise ParseError(f"decimal inside a compound number: {phrase}")
        num = int(decimal.group(1) + decimal.group(2))
        den = 10 ** len(decimal.group(2))
        shared = math.gcd(num, den)
        return (num // shared, den // shared)
    if DIGITS_RE.match(words[0]):
        if len(words) != 1:
            raise ParseError(f"digits inside a compound number: {phrase}")
        return (int(words[0]), 1)
    total = 0
    current = 0
    for word in words:
        if word in SCALES:
            total += (current if current else 1) * SCALES[word]
            current = 0
        elif word in UNITS:
            current += UNITS[word]
        else:
            raise ParseError(f"number word: {word}")
    return (total + current, 1)


def take_number(tokens: list[str]) -> tuple[list[str], str]:
    """Split off the longest run of number words at the end of ``tokens``."""
    cut = len(tokens)
    while cut > 0 and is_number_word(tokens[cut - 1]):
        cut -= 1
    return tokens[:cut], " ".join(tokens[cut:])


def classify_mention(tokens: list[str]) -> dict:
    """Classify the words that end just before one mention of the minimum."""
    while tokens and tokens[-1] in FILLER:
        tokens = tokens[:-1]
    if tokens and tokens[-1] in EXCEED and "разів" in tokens[-4:-1] and "більше" in tokens[-4:-1]:
        middle = [item for item in tokens[-4:-1] if item not in ("разів", "більше")]
        if len(middle) != 1 or middle[0] not in JOINERS:
            raise ParseError(f"times wording: {' '.join(tokens[-6:])}")
        before, phrase = take_number(tokens[:-4])
        if not phrase or not before or before[-1] not in ("у", "в"):
            raise ParseError(f"times wording without a number: {' '.join(tokens[-7:])}")
        return {"kind": "atLeast", "low": frac_dict(number_of(phrase)), "lowPhrase": phrase}
    if tokens[-2:] == ["та", "більше"]:
        before, phrase = take_number(tokens[:-2])
        if not phrase or not before or before[-1] != "становить":
            raise ParseError(f"and-more wording: {' '.join(tokens[-6:])}")
        return {"kind": "atLeast", "low": frac_dict(number_of(phrase)), "lowPhrase": phrase}
    before, phrase = take_number(tokens)
    if not phrase:
        raise ParseError(f"mention without a number: {' '.join(tokens[-6:])}")
    if before and before[-1] == "до":
        earlier, low_phrase = take_number(before[:-1])
        if not low_phrase or not earlier or earlier[-1] != "від":
            raise ParseError(f"upper end without a lower end: {' '.join(tokens[-8:])}")
        return {
            "kind": "band",
            "low": frac_dict(number_of(low_phrase)),
            "high": frac_dict(number_of(phrase)),
            "lowPhrase": low_phrase,
            "highPhrase": phrase,
        }
    if before[-2:] in (["не", "перевищує"], ["не", "більше"]):
        return {"kind": "cap", "high": frac_dict(number_of(phrase)), "highPhrase": phrase}
    if before[-3:] == ["більше", "ніж", "на"]:
        before = before[:-2]
    if before and before[-1] in ("перевищує", "більше", "понад"):
        return {"kind": "above", "low": frac_dict(number_of(phrase)), "lowPhrase": phrase}
    raise ParseError(f"unknown wording: {' '.join(tokens[-8:])}")


def survey_line(soft: str, act: str, article: str) -> list[dict]:
    """Every mention of the minimum on one softened line, classified.

    A line that names a fine, and the articles that only set fine sizes,
    are counted and not read: a fine is not a value threshold.
    """
    tokens = soft.split()
    spots = [
        (index, unit)
        for index, token in enumerate(tokens)
        for stem, unit in UNIT_STEMS.items()
        if token.startswith(stem)
    ]
    if not spots:
        return []
    if any(token.startswith(FINE_STEM) for token in tokens) or article in FINE_ARTICLES.get(act, set()):
        return [{"kind": "fine"} for _spot in spots]
    if any(token.startswith("дорівню") for token in tokens):
        return [{"kind": "rate"} for _spot in spots]
    found = []
    start = 0
    for spot, unit in spots:
        item = classify_mention(tokens[start:spot])
        item["unit"] = unit
        found.append(item)
        start = spot + 1
    return found


def frac_dict(frac: tuple[int, int]) -> dict[str, int]:
    num, den = frac
    if num <= 0 or den <= 0 or math.gcd(num, den) != 1:
        raise ParseError(f"fraction is not a positive reduced rational: {frac}")
    return {"num": num, "den": den}


def rules_in(soft: str, act: str, article: str, subject: str) -> list[dict]:
    """Records of one softened line of an article this slice turns into functions."""
    if soft.startswith(SANCTION_STARTS):
        if subject == "theft":
            fine = FINE_RE.search(soft)
            if fine is None:
                raise ParseError("sanction line without a fine band")
            return [
                {
                    "kind": "fineBand",
                    "low": frac_dict(number_of(fine.group(1))),
                    "high": frac_dict(number_of(fine.group(2))),
                    "lowPhrase": fine.group(1),
                    "highPhrase": fine.group(2),
                }
            ]
        if subject == "vehicle":
            term = TERM_RE.search(soft)
            if term is None:
                return []
            return [
                {
                    "kind": "termBand",
                    "low": frac_dict(number_of(term.group(1))),
                    "high": frac_dict(number_of(term.group(2))),
                    "lowPhrase": term.group(1),
                    "highPhrase": term.group(2),
                }
            ]
        return []
    found: list[dict] = []
    for item in survey_line(soft, act, article):
        if item["kind"] in ("fine", "rate"):
            raise ParseError("a fine or a rate inside an article read for value thresholds")
        record = dict(item)
        if item["kind"] == "above":
            record["kind"] = "floor"
            record["strict"] = True
        elif item["kind"] == "atLeast":
            record["kind"] = "floor"
            record["strict"] = False
        found.append(record)
    return found


def walk(lines: list[str], spec: dict) -> dict:
    records: list[dict] = []
    conditions: list[dict] = []
    survey = {kind: 0 for kind in SURVEY_KINDS}
    article: dict | None = None
    seen: dict[tuple[int, ...], int] = defaultdict(int)
    headings = 0
    struck = False
    for line_no, line in enumerate(lines, 1):
        opening = "/\\*" in line
        closing = "\\*/" in line
        if line.lstrip().startswith(">"):
            if closing:
                struck = False
            continue
        heading = HEADING_RE.match(line)
        if heading:
            key = parse_key(heading.group(1))
            headings += 1
            seen[key] += 1
            article = {
                "article": article_label(key),
                "key": key,
                "code": code_of(key),
                "headingOrdinal": seen[key],
                "part": None,
                "excluded": "виключено" in heading.group(2).lower(),
            }
            struck = (struck or opening) and not closing
            continue
        if SECTION_RE.match(line):
            article = None
            struck = (struck or opening) and not closing
            continue
        inside = struck or opening
        struck = (struck or opening) and not closing
        if inside or article is None:
            continue
        part = PART_RE.match(line)
        if part:
            article["part"] = int(part.group(1))
        soft = soften(line)
        if not soft:
            continue
        where = {
            "act": spec["act"],
            "article": article["article"],
            "key": list(article["key"]),
            "code": article["code"],
            "headingOrdinal": article["headingOrdinal"],
            "part": article["part"],
            "line": line_no,
            "excluded": article["excluded"],
        }
        try:
            if soft.startswith(SANCTION_STARTS):
                survey["sanction"] += sum(
                    1 for token in soft.split() if token.startswith(tuple(UNIT_STEMS))
                )
            else:
                for item in survey_line(soft, spec["act"], article["article"]):
                    survey[item["kind"]] += 1
                    if item["kind"] in ("fine", "rate"):
                        continue
                    condition = dict(where)
                    condition.update(item)
                    conditions.append(condition)
            if article["article"] not in spec["scope"]:
                continue
            found = rules_in(soft, spec["act"], article["article"], spec["scope"][article["article"]])
        except ParseError as exc:
            raise ParseError(
                f"{spec['act']} line {line_no} article {article['article']}: {exc}"
            ) from exc
        for item in found:
            record = {
                "act": spec["act"],
                "article": article["article"],
                "key": list(article["key"]),
                "code": article["code"],
                "headingOrdinal": article["headingOrdinal"],
                "part": article["part"],
                "line": line_no,
                "excluded": article["excluded"],
                "subject": spec["scope"][article["article"]],
            }
            record.update(item)
            records.append(record)
    if headings != spec["articles"]:
        raise ParseError(f"{spec['act']} heading count {headings} != {spec['articles']}")
    grouped: dict[tuple[int, int, str], list[dict]] = defaultdict(list)
    for record in records:
        grouped[(record["code"], record["headingOrdinal"], record["kind"])].append(record)
    for group in grouped.values():
        group.sort(key=lambda item: item["line"])
        for index, record in enumerate(group, 1):
            record["index"] = index
    by_article: dict[tuple[int, int], int] = defaultdict(int)
    for condition in conditions:
        by_article[(condition["code"], condition["headingOrdinal"])] += 1
        condition["index"] = by_article[(condition["code"], condition["headingOrdinal"])]
    return {"records": records, "conditions": conditions, "survey": survey, "headings": headings}


def ends_of(condition: dict) -> tuple[tuple | None, tuple | None]:
    """Low and high end of a condition as ``(closed, num, den)``, or ``None``."""
    kind = condition["kind"]
    low = pair(condition.get("low"))
    high = pair(condition.get("high"))
    if kind == "cap":
        return None, (True, *high)
    if kind == "band":
        return (True, *low), (True, *high)
    if kind == "atLeast":
        return (True, *low), None
    if kind == "above":
        return (False, *low), None
    raise ParseError(f"condition kind {kind}")


def pairs_where(conditions: list[dict], low_closed: bool) -> list[list]:
    found = []
    for first in conditions:
        high = ends_of(first)[1]
        if high is None:
            continue
        for second in conditions:
            if (first["act"], first["code"], first["headingOrdinal"], first["unit"]) != (
                second["act"],
                second["code"],
                second["headingOrdinal"],
                second["unit"],
            ):
                continue
            low = ends_of(second)[0]
            if low is not None and low[0] == low_closed and low[1:] == high[1:]:
                found.append([first["act"], first["line"], second["line"]])
    return found


def same_article(first: dict, second: dict) -> bool:
    keys = ("act", "code", "headingOrdinal", "unit")
    return all(first[key] == second[key] for key in keys)


def below(first: tuple, second: tuple) -> bool:
    """``first < second`` for two ``(num, den)`` pairs, by cross product."""
    return first[0] * second[1] < second[0] * first[1]


def reaches(condition: dict, low_number: tuple, high_number: tuple) -> bool:
    low, high = ends_of(condition)
    return (low is None or below(low[1:], high_number)) and (
        high is None or below(low_number, high[1:])
    )


def open_meetings(conditions: list[dict]) -> list[list]:
    """Pairs of one article whose strict ends leave out the number between them."""
    found = []
    for first in conditions:
        high = ends_of(first)[1]
        if high is None or high[0]:
            continue
        for second in conditions:
            low = ends_of(second)[0]
            if not same_article(first, second) or low is None or low[0]:
                continue
            if low[1:] == high[1:]:
                found.append([first["act"], first["line"], second["line"]])
    return found


def holes(conditions: list[dict]) -> list[list]:
    """Pairs of one article with numbers between them that no condition reaches."""
    found = []
    for first in conditions:
        high = ends_of(first)[1]
        if high is None:
            continue
        for second in conditions:
            low = ends_of(second)[0]
            if not same_article(first, second) or low is None:
                continue
            if not below(high[1:], low[1:]):
                continue
            if any(
                same_article(first, third) and reaches(third, high[1:], low[1:])
                for third in conditions
            ):
                continue
            found.append([first["act"], first["line"], second["line"]])
    return found


# Pairs of the two codes on one subject and one measure, matched by reading both
# texts. Each side is ``(line, index in its article)``.
CROSS_PAIRS = [
    {"subject": "declaration", "lower": [7704, 1], "upper": [10287, 1]},
    {"subject": "sportsBet", "lower": [7803, 1], "upper": [10569, 1]},
    {"subject": "voterGift", "lower": [11043, 1], "upper": [4701, 1]},
    {"subject": "stateProperty", "lower": [8634, 1], "upper": [10158, 1]},
    {"subject": "singleContribution", "lower": [6609, 2], "upper": [6084, 1]},
]
EXPECTED_JUNCTIONS = ["closedMeet", "cleanCut", "cleanCut", "hole", "noUpperEnd"]


def condition_at(conditions: list[dict], act: str, line: int, index: int) -> dict:
    found = [
        record
        for record in conditions
        if record["act"] == act and record["line"] == line and record["index"] == index
    ]
    if len(found) != 1:
        raise ParseError(f"cross pair side {act} {line} {index}: {len(found)} conditions")
    return found[0]


def junction(first: dict, second: dict) -> str:
    high = ends_of(first)[1]
    low = ends_of(second)[0]
    if high is None or low is None:
        return "noUpperEnd"
    if below(high[1:], low[1:]):
        return "hole"
    if below(low[1:], high[1:]):
        return "overlap"
    if high[0] and low[0]:
        return "closedMeet"
    if not high[0] and not low[0]:
        return "openMeet"
    return "cleanCut"


def cross_junctions(conditions: list[dict]) -> list[dict]:
    found = []
    for pair in CROSS_PAIRS:
        first = condition_at(conditions, "administrativeOffenses", *pair["lower"])
        second = condition_at(conditions, "criminal", *pair["upper"])
        if first["unit"] != second["unit"]:
            raise ParseError(f"cross pair units {pair}")
        found.append({**pair, "junction": junction(first, second)})
    return found


def git_head(path: Path) -> str:
    result = subprocess.run(
        ["git", "-C", str(path), "rev-parse", "HEAD"],
        check=True,
        capture_output=True,
        text=True,
    )
    return result.stdout.strip()


def sha256(path: Path) -> str:
    return hashlib.sha256(path.read_bytes()).hexdigest()


def skeleton_groups(skeleton: Path, spec: dict) -> dict[int, list[dict]]:
    data = json.loads((skeleton / "data" / "skeleton.json").read_text(encoding="utf-8"))
    act = next(item for item in data["acts"] if item["slug"] == spec["nreg"])
    if act["lean"] != spec["act"]:
        raise ParseError("skeleton lean name changed")
    if len(act["articles"]) != spec["articles"]:
        raise ParseError("skeleton article count changed")
    groups: dict[int, list[dict]] = defaultdict(list)
    for article in act["articles"]:
        groups[article["code"]].append(article)
    return groups


def check_against_skeleton(records: list[dict], groups: dict[int, list[dict]]) -> None:
    for record in records:
        group = groups.get(record["code"])
        if not group:
            raise ParseError(f"line {record['line']}: code {record['code']} is not in the skeleton")
        ordinal = record["headingOrdinal"]
        if ordinal < 1 or ordinal > len(group):
            raise ParseError(f"line {record['line']}: heading ordinal {ordinal} for {record['code']}")
        article = group[ordinal - 1]
        if article["key"] != record["key"] or article["excluded"] != record["excluded"]:
            raise ParseError(f"line {record['line']}: article {record['article']} does not match the skeleton")


def pair(frac: dict | None) -> tuple[int, int] | None:
    return None if frac is None else (frac["num"], frac["den"])


def signature(record: dict) -> tuple:
    return (
        record["act"],
        record["line"],
        record["article"],
        record["kind"],
        pair(record.get("low")),
        pair(record.get("high")),
        record.get("strict"),
    )


EXPECTED = [
    ("administrativeOffenses", 1746, "51", "cap", None, (1, 2), None),
    ("administrativeOffenses", 1749, "51", "fineBand", (50, 1), (100, 1), None),
    ("administrativeOffenses", 1752, "51", "band", (1, 2), (2, 1), None),
    ("administrativeOffenses", 1755, "51", "fineBand", (100, 1), (300, 1), None),
    ("administrativeOffenses", 1761, "51", "fineBand", (300, 1), (600, 1), None),
    ("administrativeOffenses", 1767, "51", "fineBand", (600, 1), (1000, 1), None),
    ("administrativeOffenses", 6603, "165-1", "cap", None, (300, 1), None),
    ("administrativeOffenses", 6609, "165-1", "floor", (300, 1), None, True),
    ("criminal", 5178, "185", "band", (100, 1), (250, 1), None),
    ("criminal", 5181, "185", "floor", (250, 1), None, False),
    ("criminal", 5184, "185", "floor", (600, 1), None, False),
    ("criminal", 8115, "289", "band", (100, 1), (250, 1), None),
    ("criminal", 8118, "289", "termBand", (5, 1), (8, 1), None),
    ("criminal", 8121, "289", "floor", (250, 1), None, False),
    ("criminal", 8124, "289", "termBand", (8, 1), (12, 1), None),
]
EXPECTED_COUNTS = {"cap": 2, "band": 3, "fineBand": 4, "termBand": 2, "floor": 4}
EXPECTED_SURVEY = {
    "administrativeOffenses": {
        "sanction": 1229, "fine": 49, "rate": 0, "cap": 7, "band": 2, "atLeast": 11, "above": 4,
    },
    "criminal": {
        "sanction": 317, "fine": 30, "rate": 0, "cap": 0, "band": 3, "atLeast": 81, "above": 11,
    },
}
EXPECTED_MEETINGS = [
    ["administrativeOffenses", 1746, 1752],
    ["criminal", 5178, 5181],
    ["criminal", 8115, 8121],
]
EXPECTED_CUTS = [["administrativeOffenses", 6603, 6609], ["criminal", 10287, 10293]]
EXPECTED_OPEN_MEETINGS: list[list] = []
EXPECTED_HOLES: list[list] = []
EXPECTED_HIGH_ENDS = 12
EXPECTED_CONDITIONS = 119
EXPECTED_SUBSISTENCE = 6


def check_corpus(data: dict) -> None:
    got = [signature(record) for record in data["records"]]
    if got != EXPECTED:
        for left, right in zip(got, EXPECTED):
            if left != right:
                raise ParseError(f"record {left} != {right}")
        raise ParseError(f"length {len(got)} != {len(EXPECTED)}")
    if data["counts"] != EXPECTED_COUNTS:
        raise ParseError(f"counts {data['counts']}")
    if data["survey"] != EXPECTED_SURVEY:
        raise ParseError(f"survey {data['survey']}")
    if len(data["conditions"]) != EXPECTED_CONDITIONS:
        raise ParseError(f"conditions {len(data['conditions'])}")
    subsistence = [item for item in data["conditions"] if item["unit"] == "subsistenceMinimum"]
    if len(subsistence) != EXPECTED_SUBSISTENCE:
        raise ParseError(f"subsistence conditions {len(subsistence)}")
    if data["closedMeetings"] != EXPECTED_MEETINGS:
        raise ParseError(f"closed meetings {data['closedMeetings']}")
    if data["cleanCuts"] != EXPECTED_CUTS:
        raise ParseError(f"clean cuts {data['cleanCuts']}")
    if data["openMeetings"] != EXPECTED_OPEN_MEETINGS:
        raise ParseError(f"open meetings {data['openMeetings']}")
    if data["holes"] != EXPECTED_HOLES:
        raise ParseError(f"holes {data['holes']}")
    junctions = [pair["junction"] for pair in data["crossPairs"]]
    if junctions != EXPECTED_JUNCTIONS:
        raise ParseError(f"cross junctions {junctions}")
    high_ends = sum(1 for record in data["conditions"] if ends_of(record)[1] is not None)
    if high_ends != EXPECTED_HIGH_ENDS:
        raise ParseError(f"high ends {high_ends}")
    if any(record["excluded"] for record in data["conditions"]):
        raise ParseError("condition under an excluded heading")
    if any(record["excluded"] for record in data["records"]):
        raise ParseError("record under an excluded heading")


def self_test() -> None:
    def parse(text: str, subject: str = "note", article: str = "185") -> list[dict]:
        return rules_in(soften(text), "criminal", article, subject)

    first = parse(
        "Дрібне викрадення чужого майна, якщо вартість такого майна на момент вчинення "
        "правопорушення не перевищує 0,5 неоподатковуваного мінімуму доходів громадян, -"
    )
    if len(first) != 1 or first[0]["kind"] != "cap" or pair(first[0]["high"]) != (1, 2):
        raise ParseError(f"part one {first}")
    second = parse(
        "Дія, передбачена частиною першою цієї статті, якщо вартість такого майна становить "
        "від 0,5 до двох неоподатковуваних мінімумів доходів громадян, -"
    )
    if len(second) != 1 or pair(second[0]["low"]) != (1, 2) or pair(second[0]["high"]) != (2, 1):
        raise ParseError(f"part two {second}")
    fine = parse(
        "тягне за собою накладення штрафу від п’ятдесяти до ста неоподатковуваних мінімумів "
        "доходів громадян або громадські роботи на строк від двадцяти до тридцяти годин",
        "theft",
    )
    if len(fine) != 1 or fine[0]["kind"] != "fineBand" or pair(fine[0]["high"]) != (100, 1):
        raise ParseError(f"fine {fine}")
    term = parse(
        "караються позбавленням волі на строк від восьми до дванадцяти років з конфіскацією майна або без такої;",
        "vehicle",
        "289",
    )
    if len(term) != 1 or pair(term[0]["low"]) != (8, 1) or pair(term[0]["high"]) != (12, 1):
        raise ParseError(f"term {term}")
    significant = parse(
        "2\\. значна шкода визнається із врахуванням матеріального становища потерпілого та якщо йому "
        "спричинені збитки на суму від ста до двохсот п’ятдесяти неоподатковуваних мінімумів доходів громадян."
    )
    if len(significant) != 1 or pair(significant[0]["high"]) != (250, 1):
        raise ParseError(f"significant {significant}")
    large = parse(
        "3\\. у великих розмірах визнається кримінальне правопорушення на суму, яка в двісті п’ятдесят "
        "і більше разів перевищує неоподатковуваний мінімум доходів громадян."
    )
    if len(large) != 1 or large[0]["strict"] or pair(large[0]["low"]) != (250, 1):
        raise ParseError(f"large {large}")
    above = parse("Несплата єдиного внеску у сумі більше трьохсот неоподатковуваних мінімумів доходів громадян -")
    if len(above) != 1 or not above[0]["strict"] or pair(above[0]["low"]) != (300, 1):
        raise ParseError(f"above {above}")
    three = survey_line(
        soften(
            "у значному розмірі, якщо її розмір у двадцять і більше разів перевищує неоподатковуваний мінімум, "
            "у великому - у двісті і більше разів перевищує неоподатковуваний мінімум, "
            "в особливо великому - у тисячу і більше разів перевищує неоподатковуваний мінімум"
        ),
        "criminal",
        "176",
    )
    if [pair(item["low"]) for item in three] != [(20, 1), (200, 1), (1000, 1)]:
        raise ParseError(f"three floors {three}")
    if parse("1\\. Таємне викрадення чужого майна (крадіжка) -"):
        raise ParseError("a line without minimums was read")
    counted = survey_line(
        soften("якщо розмір штрафу не перевищує трьох неоподатковуваних мінімумів доходів громадян"),
        "administrativeOffenses",
        "258",
    )
    if counted != [{"kind": "fine"}]:
        raise ParseError(f"a fine was read as a value {counted}")
    for phrase in (
        "якщо вартість близько двох неоподатковуваних мінімумів доходів громадян",
        "якщо вартість до двох неоподатковуваних мінімумів доходів громадян",
        "якщо вартість перевищує кілька неоподатковуваних мінімумів доходів громадян",
    ):
        try:
            parse(phrase)
        except ParseError:
            continue
        raise ParseError(f"unknown wording was accepted: {phrase}")
    if number_of("двохсот п'ятдесяти") != (250, 1) or number_of("сто вісімдесят тисяч") != (180000, 1):
        raise ParseError("number_of")
    if number_of("тисячу") != (1000, 1) or number_of("0,06") != (3, 50):
        raise ParseError("number_of scale or decimal")
    if code_of((51,)) != 510000 or code_of((165, 1)) != 1650100 or code_of((185,)) != 1850000:
        raise ParseError("code_of")


def counts_of(records: list[dict]) -> dict[str, int]:
    return {
        kind: sum(1 for record in records if record["kind"] == kind)
        for kind in ("cap", "band", "fineBand", "termBand", "floor")
    }


def lean_bool(value: bool) -> str:
    return "true" if value else "false"


def lean_part(value: int | None) -> str:
    return "0" if value is None else str(value)


def lean_frac(frac: dict) -> str:
    return f"{{ num := {frac['num']}, den := {frac['den']} }}"


def emit_common(record: dict) -> list[str]:
    return [
        f"act := Act.{record['act']}",
        f"code := {record['code']}",
        f"headingOrdinal := {record['headingOrdinal']}",
        f"part := {lean_part(record['part'])}",
        f"index := {record['index']}",
        f"line := {record['line']}",
    ]


def emit_cap(record: dict) -> str:
    fields = emit_common(record) + [
        f"high := {lean_frac(record['high'])}",
        f"excluded := {lean_bool(record['excluded'])}",
    ]
    return "  { " + ", ".join(fields) + " },"


def emit_band(record: dict) -> str:
    fields = emit_common(record) + [
        f"low := {lean_frac(record['low'])}",
        f"high := {lean_frac(record['high'])}",
        f"fine := {lean_bool(record['kind'] == 'fineBand')}",
        f"excluded := {lean_bool(record['excluded'])}",
    ]
    return "  { " + ", ".join(fields) + " },"


def emit_term(record: dict) -> str:
    fields = emit_common(record) + [
        f"low := {lean_frac(record['low'])}",
        f"high := {lean_frac(record['high'])}",
        f"excluded := {lean_bool(record['excluded'])}",
    ]
    return "  { " + ", ".join(fields) + " },"


def lean_end(end: tuple | None) -> str:
    if end is None:
        return "End.none"
    name = "closed" if end[0] else "strict"
    return f"End.{name} {{ num := {end[1]}, den := {end[2]} }}"


def emit_condition(record: dict) -> str:
    low, high = ends_of(record)
    fields = emit_common(record) + [
        f"unit := MoneyUnit.{record['unit']}",
        f"low := {lean_end(low)}",
        f"high := {lean_end(high)}",
        f"excluded := {lean_bool(record['excluded'])}",
    ]
    return "  { " + ", ".join(fields) + " },"


def lean_pairs(pairs: list[list]) -> str:
    return "[" + ", ".join(f"(Act.{act}, {first}, {second})" for act, first, second in pairs) + "]"


def emit_floor(record: dict) -> str:
    fields = emit_common(record) + [
        f"low := {lean_frac(record['low'])}",
        f"strict := {lean_bool(record['strict'])}",
        f"excluded := {lean_bool(record['excluded'])}",
    ]
    return "  { " + ", ".join(fields) + " },"


def emit_list(name: str, element: str, rows: list[str]) -> list[str]:
    if not rows:
        return [f"def {name} : List {element} := []", ""]
    return [f"def {name} : List {element} := [", *rows, "]", ""]


def stored(list_name: str, act: str, code: int, line: int, tests: list[str]) -> str:
    body = " && ".join(
        [f"(item.act == Act.{act})", f"decide (item.code = {code})", f"decide (item.line = {line})"]
        + tests
    )
    return f"{list_name}.any (fun item => {body}) = true"


def emit_lean(data: dict) -> str:
    records = data["records"]
    caps = [record for record in records if record["kind"] == "cap"]
    bands = [record for record in records if record["kind"] in ("band", "fineBand")]
    floors = [record for record in records if record["kind"] == "floor"]
    terms = [record for record in records if record["kind"] == "termBand"]
    counts = data["counts"]
    ao, cr = "administrativeOffenses", "criminal"
    lines = [
        "import TheftThresholds.Basic",
        "",
        "set_option maxHeartbeats 0",
        "set_option maxRecDepth 20000",
        "",
        "namespace TheftThresholds.Generated",
        "",
        "open TheftThresholds",
        "",
        f"/- Corpus commit `{data['corpusCommit']}`. -/",
        "",
    ]
    lines += emit_list("caps", "Cap", [emit_cap(record) for record in caps])
    lines += emit_list("bands", "Band", [emit_band(record) for record in bands])
    lines += emit_list("floors", "Floor", [emit_floor(record) for record in floors])
    lines += emit_list("termBands", "TermBand", [emit_term(record) for record in terms])
    lines += emit_list(
        "conditions", "Condition", [emit_condition(record) for record in data["conditions"]]
    )
    lines += [
        "theorem caps_ok : capsOk caps = true := by decide",
        "theorem bands_ok : bandsOk bands = true := by decide",
        "theorem floors_ok : floorsOk floors = true := by decide",
        "theorem term_bands_ok : termBandsOk termBands = true := by decide",
        "theorem conditions_ok : conditionsOk conditions = true := by decide",
        "",
        f"theorem cap_count : caps.length = {counts['cap']} := rfl",
        f"theorem band_count : bands.length = {counts['band'] + counts['fineBand']} := rfl",
        "theorem fine_band_count :",
        f"    (bands.filter (·.fine)).length = {counts['fineBand']} := by decide",
        f"theorem floor_count : floors.length = {counts['floor']} := rfl",
        f"theorem term_band_count : termBands.length = {counts['termBand']} := rfl",
        f"theorem condition_count : conditions.length = {len(data['conditions'])} := rfl",
        "",
        "/-- Among all stored value conditions of the two codes, these are the only pairs",
        "of one article whose closed ends meet at one number. -/",
        "theorem closed_meetings :",
        f"    closedMeetings conditions = {lean_pairs(data['closedMeetings'])} := by decide",
        "",
        "/-- The only pairs of one article cut at one number by a closed and a strict end. -/",
        "theorem clean_cuts :",
        f"    cleanCuts conditions = {lean_pairs(data['cleanCuts'])} := by decide",
        "",
        "/-- No two conditions of one article leave out the number between them. -/",
        "theorem open_meetings :",
        f"    openMeetings conditions = {lean_pairs(data['openMeetings'])} := by decide",
        "",
        "/-- No two conditions of one article have a hole between them. -/",
        "theorem no_holes :",
        f"    holes conditions = {lean_pairs(data['holes'])} := by decide",
        "",
        "/-- So many conditions have a high end. Only after a high end can a hole begin. -/",
        "theorem high_end_count :",
        f"    (conditions.filter (·.high != End.none)).length = {EXPECTED_HIGH_ENDS} := by decide",
        "",
        "/-- Pairs of the two codes on one subject and one measure, matched by hand. -/",
        "def crossPairs : List CrossPair := [",
        *[
            f"  {{ lowerLine := {pair['lower'][0]}, lowerIndex := {pair['lower'][1]}, "
            f"upperLine := {pair['upper'][0]}, upperIndex := {pair['upper'][1]} }},"
            for pair in data["crossPairs"]
        ],
        "]",
        "",
        "/-- How the two conditions of every matched pair stand to each other. -/",
        "theorem cross_junctions :",
        "    crossJunctions conditions crossPairs = ["
        + ", ".join(f"some Junction.{pair['junction']}" for pair in data["crossPairs"])
        + "] := by decide",
        "",
        "/-- The numbers inside `statePropertyUpTo`, `substantialDamage` and",
        "`evasionSignificant` are the stored lines. -/",
        "theorem cross_numbers_are_stored :",
        "    (conditionAt conditions Act.administrativeOffenses 8634 1).map (·.high) =",
        "        some (End.closed (whole 5)) ∧",
        "      (conditionAt conditions Act.criminal 10158 1).map (·.low) =",
        "        some (End.closed (whole 100)) ∧",
        "      (conditionAt conditions Act.administrativeOffenses 6609 2).map (·.low) =",
        "        some (End.strict (whole 300)) ∧",
        "      (conditionAt conditions Act.criminal 6084 1).map (·.low) =",
        "        some (End.closed (whole 1000)) := by decide",
        "",
        "/-- The numbers inside `pettyFirst` and `pettySecond` are the stored lines of article 51. -/",
        "theorem petty_parts_are_stored :",
        "    " + stored("caps", ao, 510000, 1746, ["Frac.eq item.high half"]) + " ∧",
        "      "
        + stored(
            "bands",
            ao,
            510000,
            1752,
            ["Frac.eq item.low half", "Frac.eq item.high (whole 2)", "!item.fine"],
        )
        + " := by decide",
        "",
        "/-- The fines compared in `petty_fine_bands_share_only_one_hundred` are the stored lines. -/",
        "theorem petty_fines_are_stored :",
        "    "
        + stored(
            "bands",
            ao,
            510000,
            1749,
            ["Frac.eq item.low (whole 50)", "Frac.eq item.high (whole 100)", "item.fine"],
        )
        + " ∧",
        "      "
        + stored(
            "bands",
            ao,
            510000,
            1755,
            ["Frac.eq item.low (whole 100)", "Frac.eq item.high (whole 300)", "item.fine"],
        )
        + " := by decide",
        "",
        "/-- The numbers inside `significantSum`, `largeSize` and `especiallyLargeSize` are the",
        "stored lines of the note to article 185. -/",
        "theorem theft_note_is_stored :",
        "    "
        + stored(
            "bands",
            cr,
            1850000,
            5178,
            ["Frac.eq item.low (whole 100)", "Frac.eq item.high (whole 250)", "!item.fine"],
        )
        + " ∧",
        "      "
        + stored("floors", cr, 1850000, 5181, ["Frac.eq item.low (whole 250)", "!item.strict"])
        + " ∧",
        "      "
        + stored("floors", cr, 1850000, 5184, ["Frac.eq item.low (whole 600)", "!item.strict"])
        + " := by decide",
        "",
        "/-- The numbers inside `vehicleSecond` and `vehicleThird`, and the prison terms of",
        "parts two and three, are the stored lines of article 289. -/",
        "theorem vehicle_parts_are_stored :",
        "    "
        + stored(
            "bands",
            cr,
            2890000,
            8115,
            ["Frac.eq item.low (whole 100)", "Frac.eq item.high (whole 250)", "!item.fine"],
        )
        + " ∧",
        "      "
        + stored("floors", cr, 2890000, 8121, ["Frac.eq item.low (whole 250)", "!item.strict"])
        + " ∧",
        "      "
        + stored(
            "termBands", cr, 2890000, 8118, ["Frac.eq item.low (whole 5)", "Frac.eq item.high (whole 8)"]
        )
        + " ∧",
        "      "
        + stored(
            "termBands", cr, 2890000, 8124, ["Frac.eq item.low (whole 8)", "Frac.eq item.high (whole 12)"]
        )
        + " := by decide",
        "",
        "/-- The number inside `giftUpTo` and `giftAbove` is stored once in each code. -/",
        "theorem gift_parts_are_stored :",
        "    conditions.any (fun item => (item.act == Act.administrativeOffenses) &&",
        "      decide (item.code = 2121000) && decide (item.line = 11043) &&",
        "      (item.high == End.closed { num := 3, den := 50 })) = true ∧",
        "      conditions.any (fun item => (item.act == Act.criminal) &&",
        "        decide (item.code = 1600000) && decide (item.line = 4701) &&",
        "        (item.low == End.strict { num := 3, den := 50 })) = true := by decide",
        "",
        "/-- The numbers inside the declaration functions are stored: article 172-6 of the Code",
        "of Administrative Offences and parts one and two of article 366-2 of the Criminal Code,",
        "all in subsistence minimums. -/",
        "theorem declaration_parts_are_stored :",
        "    conditions.any (fun item => (item.act == Act.administrativeOffenses) &&",
        "      (item.unit == MoneyUnit.subsistenceMinimum) &&",
        "      decide (item.code = 1720600) && decide (item.line = 7704) &&",
        "      (item.low == End.closed (whole 150)) && (item.high == End.closed (whole 750))) = true ∧",
        "      conditions.any (fun item => (item.act == Act.criminal) &&",
        "        (item.unit == MoneyUnit.subsistenceMinimum) &&",
        "        decide (item.code = 3660200) && decide (item.line = 10287) &&",
        "        (item.low == End.closed (whole 750)) && (item.high == End.closed (whole 2500))) = true ∧",
        "      conditions.any (fun item => (item.act == Act.criminal) &&",
        "        (item.unit == MoneyUnit.subsistenceMinimum) &&",
        "        decide (item.code = 3660200) && decide (item.line = 10293) &&",
        "        (item.low == End.strict (whole 2500))) = true := by decide",
        "",
        "/-- The number inside `betUpTo` and `betAbove` is stored once in each code. -/",
        "theorem bet_parts_are_stored :",
        "    conditions.any (fun item => (item.act == Act.administrativeOffenses) &&",
        "      (item.unit == MoneyUnit.subsistenceMinimum) &&",
        "      decide (item.code = 1720901) && decide (item.line = 7803) &&",
        "      (item.high == End.closed (whole 20))) = true ∧",
        "      conditions.any (fun item => (item.act == Act.criminal) &&",
        "        (item.unit == MoneyUnit.subsistenceMinimum) &&",
        "        decide (item.code = 3690300) && decide (item.line = 10569) &&",
        "        (item.low == End.strict (whole 20))) = true := by decide",
        "",
        "/-- The numbers inside `unpaidUpTo` and `unpaidAbove` are the stored lines of article 165-1. -/",
        "theorem unpaid_parts_are_stored :",
        "    " + stored("caps", ao, 1650100, 6603, ["Frac.eq item.high (whole 300)"]) + " ∧",
        "      "
        + stored("floors", ao, 1650100, 6609, ["Frac.eq item.low (whole 300)", "item.strict"])
        + " := by decide",
        "",
        "end TheftThresholds.Generated",
        "",
    ]
    return "\n".join(lines)


def build(corpus: Path, skeleton: Path) -> dict:
    self_test()
    if git_head(corpus) != CORPUS_COMMIT:
        raise SystemExit("source-of-truth HEAD is not the pinned commit")
    if git_head(skeleton) != SKELETON_COMMIT:
        raise SystemExit("skeleton HEAD is not the pinned commit")
    records: list[dict] = []
    conditions: list[dict] = []
    survey: dict[str, dict[str, int]] = {}
    acts = []
    for spec in ACTS:
        act = corpus / "acts" / spec["nreg"]
        source_hash = sha256(act / "source.htm")
        meta = json.loads((act / "meta.json").read_text(encoding="utf-8"))
        if source_hash != spec["sourceSha256"] or meta["sha256"] != spec["sourceSha256"]:
            raise SystemExit(f"{spec['nreg']} source.htm hash does not match the pin")
        if meta["nreg"] != spec["nreg"] or meta["edition_date"] != spec["editionDate"]:
            raise SystemExit(f"{spec['nreg']} meta.json does not match the pin")
        text_path = act / "text.md"
        parsed = walk(text_path.read_text(encoding="utf-8").splitlines(), spec)
        check_against_skeleton(
            parsed["records"] + parsed["conditions"], skeleton_groups(skeleton, spec)
        )
        records.extend(parsed["records"])
        conditions.extend(parsed["conditions"])
        survey[spec["act"]] = parsed["survey"]
        acts.append(
            {
                "act": spec["act"],
                "nreg": spec["nreg"],
                "editionDate": spec["editionDate"],
                "sourceSha256": spec["sourceSha256"],
                "textSha256": sha256(text_path),
                "articleCount": parsed["headings"],
            }
        )
    data = {
        "corpusCommit": CORPUS_COMMIT,
        "skeletonCommit": SKELETON_COMMIT,
        "units": ["taxFreeMinimum", "subsistenceMinimum"],
        "acts": acts,
        "records": records,
        "conditions": conditions,
        "survey": survey,
        "closedMeetings": pairs_where(conditions, True),
        "cleanCuts": pairs_where(conditions, False),
        "openMeetings": open_meetings(conditions),
        "holes": holes(conditions),
        "crossPairs": cross_junctions(conditions),
    }
    data["counts"] = counts_of(records)
    check_corpus(data)
    return data


def write_outputs(data: dict) -> None:
    data_path = ROOT / "data" / "thresholds.json"
    lean_path = ROOT / "TheftThresholds" / "Generated.lean"
    data_path.parent.mkdir(parents=True, exist_ok=True)
    data_path.write_text(json.dumps(data, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    lean_path.parent.mkdir(parents=True, exist_ok=True)
    lean_path.write_text(emit_lean(data), encoding="utf-8")


def main() -> None:
    corpus = Path(sys.argv[1]) if len(sys.argv) > 1 else DEFAULT_CORPUS
    skeleton = Path(sys.argv[2]) if len(sys.argv) > 2 else DEFAULT_SKELETON
    data = build(corpus, skeleton)
    write_outputs(data)
    print(data["counts"])
    print(data["survey"])
    print("closed meetings", data["closedMeetings"])
    print("clean cuts", data["cleanCuts"])
    print("open meetings", data["openMeetings"])
    print("holes", data["holes"])
    for pair in data["crossPairs"]:
        print("cross", pair["subject"], pair["lower"], pair["upper"], pair["junction"])
    for record in data["records"]:
        print(
            f"{record['act']} L{record['line']} art {record['article']} {record['kind']} "
            f"{record.get('lowPhrase', '')} .. {record.get('highPhrase', '')}"
        )


if __name__ == "__main__":
    main()
