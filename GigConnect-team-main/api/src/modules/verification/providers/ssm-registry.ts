import type { ProviderOutcome } from './ekyc-provider.js';

export interface SsmResult {
  outcome: ProviderOutcome;
  reference: string;
  /** Shown to the user when the outcome is REJECTED. */
  reason?: string;
}

/**
 * SSM Registry port (NFR-10). No machine-to-machine SSM lookup is confirmed yet (OI-01): an
 * adapter that cannot check a number returns UNCLEAR, and an Admin checks the certificate (ADR-14).
 */
export abstract class SsmRegistry {
  abstract readonly name: string;
  abstract lookUp(input: { ssmNumber: string; businessName: string | null }): Promise<SsmResult>;
}
