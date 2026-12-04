// Exact JS port of Settliv's SplitCalculator.splitEqual & BalanceEngine._simplifyDebts
// Integer paise arithmetic + Indian digit grouping.

export function formatIndianDigits(intVal) {
  const neg = intVal < 0;
  const s = Math.abs(Math.trunc(intVal)).toString();
  if (s.length <= 3) return (neg ? '-' : '') + s;
  const last3 = s.slice(-3);
  let rest = s.slice(0, -3);
  const parts = [];
  while (rest.length > 2) {
    parts.unshift(rest.slice(-2));
    rest = rest.slice(0, -2);
  }
  if (rest.length > 0) parts.unshift(rest);
  return (neg ? '-' : '') + parts.join(',') + ',' + last3;
}

export function formatINR(paise) {
  const neg = paise < 0;
  const abs = Math.abs(Math.round(paise));
  const rupees = Math.floor(abs / 100);
  const rem = abs % 100;
  const grouped = formatIndianDigits(rupees);
  const dec = rem === 0 ? '' : '.' + rem.toString().padStart(2, '0');
  return `${neg ? '-' : ''}\u20B9${grouped}${dec}`;
}

export function splitEqualPaise(totalPaise, memberIds, paidBy) {
  if (!memberIds.length || totalPaise <= 0) return {};
  const count = memberIds.length;
  const base = Math.floor(totalPaise / count);
  let remainder = totalPaise % count;
  const result = {};
  for (const id of memberIds) {
    result[id] = base;
  }
  if (remainder > 0) {
    if (Object.prototype.hasOwnProperty.call(result, paidBy)) {
      result[paidBy] += 1;
      remainder -= 1;
    }
    for (const id of memberIds) {
      if (remainder <= 0) break;
      if (id === paidBy) continue;
      result[id] += 1;
      remainder -= 1;
    }
  }
  return result;
}

export function simplifyDebts(netBalances) {
  const creditors = [];
  const debtors = [];
  for (const [personId, balance] of Object.entries(netBalances)) {
    if (balance > 0) creditors.push({ id: personId, val: balance });
    else if (balance < 0) debtors.push({ id: personId, val: Math.abs(balance) });
  }
  creditors.sort((a, b) => b.val - a.val);
  debtors.sort((a, b) => b.val - a.val);

  const results = [];
  let cIdx = 0;
  let dIdx = 0;
  while (cIdx < creditors.length && dIdx < debtors.length) {
    const c = creditors[cIdx];
    const d = debtors[dIdx];
    const settleAmount = Math.min(c.val, d.val);
    if (settleAmount > 0) {
      results.push({
        fromPersonId: d.id,
        toPersonId: c.id,
        amount: settleAmount,
      });
    }
    c.val -= settleAmount;
    d.val -= settleAmount;
    if (c.val === 0) cIdx += 1;
    if (d.val === 0) dIdx += 1;
  }
  return results;
}

export function computeGroupEqualBalances(rows) {
  const memberIds = rows.map((r) => r.id);
  const net = {};
  for (const id of memberIds) net[id] = 0;
  let totalPaise = 0;

  for (const row of rows) {
    const paid = Math.max(0, Math.round(row.paidPaise || 0));
    if (paid <= 0) continue;
    totalPaise += paid;
    net[row.id] += paid;
    const shares = splitEqualPaise(paid, memberIds, row.id);
    for (const [pid, share] of Object.entries(shares)) {
      net[pid] -= share;
    }
  }

  return {
    totalPaise,
    netBalances: net,
    debts: simplifyDebts(net),
  };
}
