#!/usr/bin/env python3
"""Tie the theft-threshold kernel to lines of two codes.

Article 51 of the Code of Administrative Offences splits petty theft by
value: ``не перевищує 0,5`` in part one, ``становить від 0,5 до двох`` in
part two. The note to article 185 of the Criminal Code names significant
damage (``від ста до двохсот п'ятдесяти``), large size (``в двісті
п'ятдесят і більше разів``) and especially large size (``в шістсот і
більше разів``). Article 165-1 of the Code of Administrative Offences is a
control case: ``не перевищує трьохсот`` against ``більше трьохсот``.

Only these three articles are read, and only lines that count tax-free
minimums. A condition line must match one known wording, or the build
stops. Of the sanction lines only the fines of article 51 are stored.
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
        "scope": {"185": "theft"},
    },
]

HEADING_RE = re.compile(r"^###### Стаття\s+(\d+(?:\s*-\s*\d+)*)\.?\s*(.*)$")
SECTION_RE = re.compile(r"^#{1,5}\s+\S")
PART_RE = re.compile(r"^(\d+)\\\.(?:\s|$)")
LINK_RE = re.compile(r"\[([^\]]*)\]\([^)]*\)")

MINIMUM_STEM = "неоподатковуван"
SANCTION_STARTS = ("тягне", "тягнуть", "карається", "караються")
NUMBER_WORDS = {
    "0,5": (1, 2),
    "однієї": (1, 1),
    "двох": (2, 1),
    "п'ятдесяти": (50, 1),
    "п'ятдесят": (50, 1),
    "ста": (100, 1),
    "двохсот": (200, 1),
    "двісті": (200, 1),
    "трьохсот": (300, 1),
    "шестисот": (600, 1),
    "шістсот": (600, 1),
}
THOUSAND_WORD = "тисячі"
NUM = r"([0-9а-яіїєґ', ]+?)"
CAP_RE = re.compile(rf"не перевищує {NUM} {MINIMUM_STEM}")
BAND_RE = re.compile(rf"(?:становить|на суму) від {NUM} до {NUM} {MINIMUM_STEM}")
ABOVE_RE = re.compile(rf"у сумі більше {NUM} {MINIMUM_STEM}")
AT_LEAST_RE = re.compile(rf"яка в {NUM} і більше разів перевищує {MINIMUM_STEM}")
FINE_RE = re.compile(rf"штрафу від {NUM} до {NUM} {MINIMUM_STEM}")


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




def number_of(phrase: str) -> tuple[int, int]:
    words = phrase.split()
    if not words:
        raise ParseError("empty number")
    total = 0
    for word in words:
        if word == THOUSAND_WORD:
            if total == 0:
                raise ParseError(f"thousand without a count: {phrase}")
            total *= 1000
            continue
        value = NUMBER_WORDS.get(word)
        if value is None:
            raise ParseError(f"number word: {word}")
        if value[1] != 1:
            if len(words) != 1:
                raise ParseError(f"fraction inside a compound number: {phrase}")
            return value
        total += value[0]
    return (total, 1)


def frac_dict(frac: tuple[int, int]) -> dict[str, int]:
    num, den = frac
    if num <= 0 or den <= 0 or math.gcd(num, den) != 1:
        raise ParseError(f"fraction is not a positive reduced rational: {frac}")
    return {"num": num, "den": den}


def rules_in(soft: str) -> list[dict]:
    """Records of one softened line that counts tax-free minimums."""
    if MINIMUM_STEM not in soft:
        return []
    if soft.startswith(SANCTION_STARTS):
        fine = FINE_RE.search(soft)
        if fine is None:
            return []
        low, high = number_of(fine.group(1)), number_of(fine.group(2))
        return [
            {
                "kind": "fineBand",
                "low": frac_dict(low),
                "high": frac_dict(high),
                "lowPhrase": fine.group(1),
                "highPhrase": fine.group(2),
            }
        ]
    found: list[dict] = []
    for match in BAND_RE.finditer(soft):
        found.append(
            {
                "kind": "band",
                "low": frac_dict(number_of(match.group(1))),
                "high": frac_dict(number_of(match.group(2))),
                "lowPhrase": match.group(1),
                "highPhrase": match.group(2),
            }
        )
    for match in CAP_RE.finditer(soft):
        found.append(
            {"kind": "cap", "high": frac_dict(number_of(match.group(1))), "highPhrase": match.group(1)}
        )
    for match in ABOVE_RE.finditer(soft):
        found.append(
            {
                "kind": "floor",
                "strict": True,
                "low": frac_dict(number_of(match.group(1))),
                "lowPhrase": match.group(1),
            }
        )
    for match in AT_LEAST_RE.finditer(soft):
        found.append(
            {
                "kind": "floor",
                "strict": False,
                "low": frac_dict(number_of(match.group(1))),
                "lowPhrase": match.group(1),
            }
        )
    if len(found) != 1:
        raise ParseError(f"condition line with {len(found)} known wordings")
    return found


def walk(lines: list[str], spec: dict) -> dict:
    records: list[dict] = []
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
        if article["article"] not in spec["scope"]:
            continue
        soft = soften(line)
        if not soft:
            continue
        try:
            found = rules_in(soft)
        except ParseError as exc:
            raise ParseError(
                f"{spec['act']} line {line_no} article {article['article']}: {exc}"
            ) from exc
        for item in found:
            if item["kind"] == "fineBand" and spec["scope"][article["article"]] != "theft":
                continue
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
    return {"records": records, "headings": headings}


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
]
EXPECTED_COUNTS = {"cap": 2, "band": 2, "fineBand": 4, "floor": 3}


def check_corpus(data: dict) -> None:
    got = [signature(record) for record in data["records"]]
    if got != EXPECTED:
        for left, right in zip(got, EXPECTED):
            if left != right:
                raise ParseError(f"record {left} != {right}")
        raise ParseError(f"length {len(got)} != {len(EXPECTED)}")
    if data["counts"] != EXPECTED_COUNTS:
        raise ParseError(f"counts {data['counts']}")
    if any(record["excluded"] for record in data["records"]):
        raise ParseError("record under an excluded heading")


def self_test() -> None:
    def parse(text: str) -> list[dict]:
        return rules_in(soften(text))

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
        "доходів громадян або громадські роботи на строк від двадцяти до тридцяти годин"
    )
    if len(fine) != 1 or fine[0]["kind"] != "fineBand" or pair(fine[0]["high"]) != (100, 1):
        raise ParseError(f"fine {fine}")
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
    if parse("1\\. Таємне викрадення чужого майна (крадіжка) -"):
        raise ParseError("a line without minimums was read")
    if parse("карається штрафом від однієї тисячі до трьох тисяч неоподатковуваних мінімумів доходів громадян"):
        raise ParseError("a criminal fine was read as a threshold")
    for phrase in (
        "якщо вартість перевищує два неоподатковувані мінімуми доходів громадян",
        "якщо вартість не перевищує сорока неоподатковуваних мінімумів доходів громадян",
    ):
        try:
            parse(phrase)
        except ParseError:
            continue
        raise ParseError(f"unknown wording was accepted: {phrase}")
    if code_of((51,)) != 510000 or code_of((165, 1)) != 1650100 or code_of((185,)) != 1850000:
        raise ParseError("code_of")


def counts_of(records: list[dict]) -> dict[str, int]:
    return {
        kind: sum(1 for record in records if record["kind"] == kind)
        for kind in ("cap", "band", "fineBand", "floor")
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
    lines += [
        "theorem caps_ok : capsOk caps = true := by decide",
        "theorem bands_ok : bandsOk bands = true := by decide",
        "theorem floors_ok : floorsOk floors = true := by decide",
        "",
        f"theorem cap_count : caps.length = {counts['cap']} := rfl",
        f"theorem band_count : bands.length = {counts['band'] + counts['fineBand']} := rfl",
        "theorem fine_band_count :",
        f"    (bands.filter (·.fine)).length = {counts['fineBand']} := by decide",
        f"theorem floor_count : floors.length = {counts['floor']} := rfl",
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
        check_against_skeleton(parsed["records"], skeleton_groups(skeleton, spec))
        records.extend(parsed["records"])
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
        "unit": "taxFreeMinimum",
        "acts": acts,
        "records": records,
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
    for record in data["records"]:
        print(
            f"{record['act']} L{record['line']} art {record['article']} {record['kind']} "
            f"{record.get('lowPhrase', '')} .. {record.get('highPhrase', '')}"
        )


if __name__ == "__main__":
    main()
