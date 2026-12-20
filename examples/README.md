# Examples — NYRA public formats

These examples cover NYRA's public formats only: the decision log and the status. They are samples, not live records, and the agent itself is not open source.

## Files

- `decision-log.sample.log` — four sample decision-log entries in the format documented in the repository README: one NO_TRADE with mixed factors, one NO_TRADE blocked by a hard rule, one LONG entry, and one SHORT entry. The first line of the file states that it is a format example only.
- `validate_log.py` — checks a decision-log file against the public format: every entry must carry all seven factor scores, each score within -2..+2, a decision of LONG, SHORT, or NO_TRADE, and a rules line. Standard library only.
- `status-card.js` — renders the documented public status fields as a plain-text card. Sample data only. Node only, no dependencies.

## Run

From this directory:

```sh
python3 validate_log.py decision-log.sample.log
node status-card.js
```

The validator prints one line per entry and a final count, and exits with a non-zero status when any entry is invalid or the file cannot be read.

## Expected output

For the sample log, the validator prints:

```text
#4822 2026-12-19 06:30 UTC — ETH-PERP: OK — NO_TRADE (7 factors scored)
#4823 2026-12-19 06:45 UTC — ETH-PERP: OK — NO_TRADE (7 factors scored)
#4824 2026-12-19 07:00 UTC — ETH-PERP: OK — LONG (7 factors scored)
#4825 2026-12-19 07:15 UTC — ETH-PERP: OK — SHORT (7 factors scored)
Validated 4 entries: 4 valid, 0 invalid.
```

The status card prints:

```text
NYRA — Status
-------------------------
Mode:         PREVIEW
Balance:      $300.00
Position:     FLAT
Orders today: 0 / 12
Max order:    $80.00
Kill switch:  ARMED
Engine:       PAUSED
-------------------------
Preview: full cycle on live data, no real capital yet. Live execution begins Tuesday, December 22, with $300 in real capital.
```

## Scope

These examples cover NYRA's public formats (decision log and status) only; the agent itself is not open source.
