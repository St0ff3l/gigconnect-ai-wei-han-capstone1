import { PLATFORM_FEE_PERCENT } from './jobs.constants.js';

export interface JobMoney {
  /** What one worker receives: pay rate × paid hours. */
  totalPerWorkerSen: number;
  /** BR-05: 10% of the pay, charged to the poster on top. */
  platformFeeSen: number;
  /** What the poster pays when accepting one worker. */
  posterPaysPerWorkerSen: number;
}

/** The totals of screen 23. All amounts are whole sen (register §4); halves round up. */
export function jobMoney(payRateSen: number, paidMinutes: number): JobMoney {
  const totalPerWorkerSen = Math.round((payRateSen * paidMinutes) / 60);
  const platformFeeSen = Math.round((totalPerWorkerSen * PLATFORM_FEE_PERCENT) / 100);
  return { totalPerWorkerSen, platformFeeSen, posterPaysPerWorkerSen: totalPerWorkerSen + platformFeeSen };
}
