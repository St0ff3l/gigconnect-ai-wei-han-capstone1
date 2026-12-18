import { Injectable } from '@nestjs/common';
import { randomUUID } from 'node:crypto';
import { EkycProvider, type EkycDocument, type EkycResult, type EkycSubject } from './ekyc-provider.js';

const named = (word: string, ...documents: EkycDocument[]) =>
  documents.some((d) => d.originalName?.toLowerCase().includes(word));

/**
 * Stand-in until a real eKYC provider is chosen (leader decision D2, 16 Nov 2026). It approves
 * every upload except test files: a file name containing "reject" is rejected, and one
 * containing "unclear" goes to the admin queue. It reads no image.
 */
@Injectable()
export class MockEkycProvider extends EkycProvider {
  readonly name = 'mock';

  async checkStudentId(_subject: EkycSubject, card: EkycDocument): Promise<EkycResult> {
    const reference = `mock-${randomUUID()}`;
    if (named('unclear', card)) return { outcome: 'UNCLEAR', reference, checks: [] };
    if (named('reject', card)) {
      return {
        outcome: 'REJECTED',
        reference,
        reason: 'The photo was blurry, so the expiry date could not be read.',
        checks: [
          { check: 'PHOTO_CLEAR', result: 'FAILED' },
          { check: 'NAME_MATCHES', result: 'PASSED' },
          { check: 'ID_CURRENT', result: 'NOT_CHECKED' },
        ],
      };
    }
    return {
      outcome: 'APPROVED',
      reference,
      checks: [
        { check: 'PHOTO_CLEAR', result: 'PASSED' },
        { check: 'NAME_MATCHES', result: 'PASSED' },
        { check: 'ID_CURRENT', result: 'PASSED' },
      ],
    };
  }

  async checkIdentity(_subject: EkycSubject, idDocument: EkycDocument, selfie: EkycDocument): Promise<EkycResult> {
    const reference = `mock-${randomUUID()}`;
    if (named('unclear', idDocument, selfie)) return { outcome: 'UNCLEAR', reference, checks: [] };
    if (named('reject', idDocument)) {
      return {
        outcome: 'REJECTED',
        reference,
        reason: 'The photo of your ID was blurry, so we could not compare it with your selfie.',
        checks: [
          { check: 'PHOTO_CLEAR', result: 'FAILED' },
          { check: 'FACE_MATCHES', result: 'NOT_CHECKED' },
        ],
      };
    }
    if (named('reject', selfie)) {
      return {
        outcome: 'REJECTED',
        reference,
        reason: 'Your selfie did not match the photo on your ID.',
        checks: [
          { check: 'PHOTO_CLEAR', result: 'PASSED' },
          { check: 'FACE_MATCHES', result: 'FAILED' },
        ],
      };
    }
    return {
      outcome: 'APPROVED',
      reference,
      checks: [
        { check: 'PHOTO_CLEAR', result: 'PASSED' },
        { check: 'FACE_MATCHES', result: 'PASSED' },
      ],
    };
  }
}
