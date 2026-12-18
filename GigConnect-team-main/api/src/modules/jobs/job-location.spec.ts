import { APPROX_MAX_METRES, APPROX_MIN_METRES, approximatePoint, metresBetween, roundedKm } from './job-location.js';

describe('job location (browse-jobs minutes D2)', () => {
  const kopiCorner = { latitude: 3.0757, longitude: 101.5864 };

  it('puts the approximate point 200 to 500 m from the exact place', () => {
    for (let i = 0; i < 500; i++) {
      const d = metresBetween(kopiCorner, approximatePoint(kopiCorner));
      expect(d).toBeGreaterThanOrEqual(APPROX_MIN_METRES - 1);
      expect(d).toBeLessThanOrEqual(APPROX_MAX_METRES + 1);
    }
  });

  it('never gives the exact place back', () => {
    const p = approximatePoint(kopiCorner, () => 0);
    expect(p).not.toEqual(kopiCorner);
    expect(metresBetween(kopiCorner, p)).toBeCloseTo(APPROX_MIN_METRES, 0);
  });

  it('measures a known distance: Kopi Corner to a point 0.02° east is about 2.3 km', () => {
    expect(metresBetween(kopiCorner, { latitude: 3.0727, longitude: 101.6068 })).toBeGreaterThan(2200);
    expect(metresBetween(kopiCorner, { latitude: 3.0727, longitude: 101.6068 })).toBeLessThan(2400);
  });

  it('rounds distances to 0.1 km', () => {
    expect(roundedKm(2149)).toBeCloseTo(2.1);
    expect(roundedKm(2150)).toBeCloseTo(2.2);
    expect(roundedKm(40)).toBe(0);
  });
});
