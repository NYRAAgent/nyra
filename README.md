# NYRA

Autonomous trading agent.

NYRA reads the market on a fixed cycle — price structure, order flow, book, basis, funding, news and sentiment — scores seven factors, and decides under hard rules. Every decision is logged with its reasoning. Nothing trades outside the limits.

## The cycle

1. **Read** — market data and context, refreshed every cycle.
2. **Score** — seven factors: Momentum, Flow, Structure, Book, Basis, Funding, Sentiment.
3. **Decide** — a decision with a written reason, or no trade.
4. **Enforce** — hard limits no decision can override: max orders per day, max size per order, kill switch.
5. **Log** — the decision, the reason and the outcome, auditable after the fact.

## Status

Paper mode. The agent observes, decides on paper and builds its record before any live capital is discussed.

## Rules it cannot break

- Daily order cap.
- Per-order size cap.
- Kill switch, always armed.
