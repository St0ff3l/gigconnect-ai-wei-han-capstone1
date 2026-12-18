import { Injectable } from '@nestjs/common';
import { randomUUID } from 'node:crypto';
import { SsmRegistry, type SsmResult } from './ssm-registry.js';

/**
 * Stand-in until an SSM lookup is confirmed (OI-01; leader decision D2, 16 Nov 2026). It approves
 * every number except test numbers: one ending in 9999 is rejected, and one ending in 0000 goes
 * to the admin queue.
 */
@Injectable()
export class MockSsmRegistry extends SsmRegistry {
  readonly name = 'mock';

  async lookUp({ ssmNumber }: { ssmNumber: string; businessName: string | null }): Promise<SsmResult> {
    const reference = `mock-${randomUUID()}`;
    if (ssmNumber.endsWith('0000')) return { outcome: 'UNCLEAR', reference };
    if (ssmNumber.endsWith('9999')) {
      return { outcome: 'REJECTED', reference, reason: 'No business with this SSM number was found.' };
    }
    return { outcome: 'APPROVED', reference };
  }
}
