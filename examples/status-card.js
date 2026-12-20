// NYRA — public status format (sample data only).
//
// This file renders the status format documented in the repository
// README as a plain-text card. The values below are sample data: they
// show the shape of the public status, not a live reading. No other
// information is included here. Node only, no dependencies.
//
// Run:
//   node status-card.js

const status = {
  mode: "PAPER",
  balance: 250.0,
  position: "FLAT",
  ordersToday: 0,
  dailyCap: 12,
  maxOrder: 80,
  killSwitch: "ARMED",
  engine: "PAUSED",
};

function formatMoney(amount) {
  return `$${amount.toFixed(2)}`;
}

function renderStatusCard(status) {
  const lines = [
    "NYRA — Status",
    "-------------------------",
    `Mode:         ${status.mode}`,
    `Balance:      ${formatMoney(status.balance)}`,
    `Position:     ${status.position}`,
    `Orders today: ${status.ordersToday} / ${status.dailyCap}`,
    `Max order:    ${formatMoney(status.maxOrder)}`,
    `Kill switch:  ${status.killSwitch}`,
    `Engine:       ${status.engine}`,
    "-------------------------",
    "Paper mode: orders are simulated.",
  ];
  return lines.join("\n");
}

console.log(renderStatusCard(status));
