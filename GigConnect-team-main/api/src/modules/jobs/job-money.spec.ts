import { jobMoney } from './job-money.js';

describe('jobMoney (BR-05)', () => {
  it('matches screen 23: RM16 an hour for 6 hours', () => {
    expect(jobMoney(1600, 360)).toEqual({ totalPerWorkerSen: 9600, platformFeeSen: 960, posterPaysPerWorkerSen: 10560 });
  });

  it('handles half hours', () => {
    expect(jobMoney(1250, 90)).toEqual({ totalPerWorkerSen: 1875, platformFeeSen: 188, posterPaysPerWorkerSen: 2063 });
  });

  it('keeps every amount in whole sen', () => {
    // RM16.25 × 0.5 h = 812.5 sen, and 10% of 813 = 81.3 sen.
    const money = jobMoney(1625, 30);
    expect(money).toEqual({ totalPerWorkerSen: 813, platformFeeSen: 81, posterPaysPerWorkerSen: 894 });
    expect(Object.values(money).every(Number.isInteger)).toBe(true);
  });
});
