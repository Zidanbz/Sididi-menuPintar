const {
  daysInclusive,
  inRange,
  isDateString,
  parseRange,
} = require('../public/javascripts/helper/dateRange');

describe('date range helper', () => {
  test('validates and parses explicit range', () => {
    expect(parseRange({ startDate: '2026-06-01', endDate: '2026-06-07' })).toEqual({
      startDate: '2026-06-01',
      endDate: '2026-06-07',
    });
    expect(daysInclusive('2026-06-01', '2026-06-07')).toBe(7);
  });

  test('rejects reversed or malformed ranges', () => {
    expect(parseRange({ startDate: '2026-06-08', endDate: '2026-06-07' })).toEqual({
      error: 'Rentang tanggal tidak valid',
    });
    expect(isDateString('06/06/2026')).toBe(false);
    expect(isDateString('2026-99-99')).toBe(false);
  });

  test('checks date membership inclusively', () => {
    expect(inRange('2026-06-01', '2026-06-01', '2026-06-07')).toBe(true);
    expect(inRange('2026-06-08', '2026-06-01', '2026-06-07')).toBe(false);
  });
});
