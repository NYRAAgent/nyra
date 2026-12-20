"""Validator for NYRA's public decision-log format.

The decision log is the public record of NYRA's decisions, as documented
in the repository README. Each entry is a block of lines, separated from
the next entry by a blank line:

    #4821 2026-12-19 06:15 UTC — ETH-PERP
    Price: $3,112.40
    Momentum: -1 | Flow: -2 | Structure: -1 | Book: 0 | Basis: 0 | Funding: +1 | Sentiment: -1
    Decision: NO_TRADE
    Reason: Weak momentum, negative flow, price below range support. No setup.
    Rules: 0/12 orders today, size $0, kill switch armed.
    Outcome: —

This script checks a log file against that format. It prints one line
per entry and a final count, and it exits with a non-zero status when any
entry is invalid or the file cannot be read. It only reads the file; it
never changes it. Standard library only.

Usage:
    python3 validate_log.py decision-log.sample.log
"""

import re
import sys

FACTORS = (
    "Momentum",
    "Flow",
    "Structure",
    "Book",
    "Basis",
    "Funding",
    "Sentiment",
)

DECISIONS = ("LONG", "SHORT", "NO_TRADE")

HEADER_PATTERN = re.compile(
    r"^#(?P<entry_id>\d+)\s+"
    r"(?P<timestamp>\d{4}-\d{2}-\d{2} \d{2}:\d{2} UTC)\s+—\s+"
    r"(?P<market>\S+)$"
)

FACTOR_PATTERN = re.compile(
    r"(Momentum|Flow|Structure|Book|Basis|Funding|Sentiment):\s*([+-]?\d+)"
)


def is_entry_block(block):
    """Return True when a block of lines looks like a log entry.

    Comment blocks (lines starting with '# ' that carry no decision
    and no factor scores) are not entries and are skipped.
    """
    lines = [line.strip() for line in block.strip().splitlines() if line.strip()]
    if not lines:
        return False
    if HEADER_PATTERN.match(lines[0]):
        return True
    return lines[0].startswith("#") and any(
        "Decision:" in line or "Momentum:" in line for line in lines
    )


def parse_entry(block):
    """Parse one entry block.

    Returns a tuple of (label, errors, decision). The label identifies
    the entry in the report; errors is a list of problems found, empty
    when the entry is valid; decision is the entry's decision, or None
    when the Decision line is missing or unreadable.
    """
    lines = [line.strip() for line in block.strip().splitlines() if line.strip()]
    errors = []
    decision = None
    label = lines[0] if lines else "unknown entry"

    if not lines:
        return label, ["entry is empty"], decision

    match = HEADER_PATTERN.match(lines[0])
    if match is None:
        errors.append("first line is not a cycle header (#id date time UTC — market)")
    else:
        label = "#{} {} — {}".format(
            match.group("entry_id"), match.group("timestamp"), match.group("market")
        )

    factors_line = None
    fields = {}
    for line in lines[1:]:
        if "Momentum:" in line:
            factors_line = line
            continue
        if ":" not in line:
            errors.append("malformed line: {}".format(line))
            continue
        key, value = line.split(":", 1)
        fields[key.strip()] = value.strip()

    if "Price" not in fields:
        errors.append("missing Price line")
    elif not fields["Price"].startswith("$"):
        errors.append("Price line does not start with '$'")

    if factors_line is None:
        errors.append("missing factor scores line")
    else:
        scores = {}
        for name, value in FACTOR_PATTERN.findall(factors_line):
            try:
                scores[name] = int(value)
            except ValueError:
                errors.append("factor {} has a non-numeric score: {}".format(name, value))
        for name in FACTORS:
            if name not in scores:
                errors.append("missing factor: {}".format(name))
            elif not -2 <= scores[name] <= 2:
                errors.append(
                    "factor {} score {} is outside -2..+2".format(name, scores[name])
                )

    decision = fields.get("Decision")
    if decision is None:
        errors.append("missing Decision line")
    elif decision not in DECISIONS:
        errors.append(
            "Decision must be one of LONG, SHORT, NO_TRADE, not {!r}".format(decision)
        )

    if not fields.get("Reason"):
        errors.append("missing Reason line")
    if not fields.get("Rules"):
        errors.append("missing Rules line")
    if not fields.get("Outcome"):
        errors.append("missing Outcome line")

    return label, errors, decision


def validate(path):
    """Validate the log file at path. Returns an exit status."""
    try:
        with open(path, "r", encoding="utf-8") as handle:
            text = handle.read()
    except OSError as exc:
        print("error: cannot read {}: {}".format(path, exc), file=sys.stderr)
        return 2

    text = text.replace("\r\n", "\n")
    blocks = [block for block in text.split("\n\n") if block.strip()]
    entries = [block for block in blocks if is_entry_block(block)]

    if not entries:
        print("error: no decision-log entries found in {}".format(path), file=sys.stderr)
        return 2

    valid = 0
    invalid = 0
    for block in entries:
        label, errors, decision = parse_entry(block)
        if errors:
            invalid += 1
            print("{}: INVALID".format(label))
            for error in errors:
                print("  - {}".format(error))
        else:
            valid += 1
            print("{}: OK — {} (7 factors scored)".format(label, decision))

    print("Validated {} entries: {} valid, {} invalid.".format(valid + invalid, valid, invalid))
    return 0 if invalid == 0 else 1


def main(argv):
    """Entry point. Expects exactly one argument: the log file to check."""
    if len(argv) != 2:
        print("usage: python3 validate_log.py <decision-log-file>", file=sys.stderr)
        return 2
    return validate(argv[1])


if __name__ == "__main__":
    sys.exit(main(sys.argv))
