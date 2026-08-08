function isDateString(value) {
  if (typeof value !== 'string' || !/^\d{4}-\d{2}-\d{2}$/.test(value)) {
    return false;
  }
  const date = new Date(`${value}T00:00:00Z`);
  return !Number.isNaN(date.getTime()) && date.toISOString().slice(0, 10) === value;
}

function defaultRange(days = 7) {
  const end = new Date();
  const start = new Date(end);
  start.setUTCDate(start.getUTCDate() - days + 1);
  return {
    startDate: start.toISOString().slice(0, 10),
    endDate: end.toISOString().slice(0, 10),
  };
}

function parseRange(query, days = 7) {
  const fallback = defaultRange(days);
  const startDate = query.startDate || fallback.startDate;
  const endDate = query.endDate || fallback.endDate;

  if (
    !isDateString(startDate) ||
    !isDateString(endDate) ||
    startDate > endDate ||
    daysInclusive(startDate, endDate) > 366
  ) {
    return { error: 'Rentang tanggal tidak valid' };
  }

  return { startDate, endDate };
}

function daysInclusive(startDate, endDate) {
  const start = new Date(`${startDate}T00:00:00Z`);
  const end = new Date(`${endDate}T00:00:00Z`);
  return Math.floor((end - start) / 86400000) + 1;
}

function inRange(value, startDate, endDate) {
  return typeof value === 'string' && value >= startDate && value <= endDate;
}

module.exports = {
  daysInclusive,
  inRange,
  isDateString,
  parseRange,
};
