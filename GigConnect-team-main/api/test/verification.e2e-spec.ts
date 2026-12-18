import { INestApplication } from '@nestjs/common';
import { randomUUID } from 'node:crypto';
import request from 'supertest';
import { App } from 'supertest/types.js';
import { VerificationMaintenanceService } from '../src/modules/verification/verification-maintenance.service.js';
import { PrismaService } from '../src/platform/prisma/prisma.service.js';
import { createTestApp, FakeMailer, signUpPoster, signUpStudent } from './support/test-app.js';

// A real JPEG header followed by filler: the API checks the first bytes, not the picture.
const jpeg = (fill = 7) =>
  Buffer.concat([Buffer.from([0xff, 0xd8, 0xff, 0xe0, 0, 0x10, 0x4a, 0x46, 0x49, 0x46, 0, 1, 1, 0, 0, 1]), Buffer.alloc(300, fill)]);

describe('Verification (e2e, FR-03, FR-04, FR-05)', () => {
  let app: INestApplication<App>;
  let mailer: FakeMailer;
  let prisma: PrismaService;
  const run = randomUUID().slice(0, 8);
  const http = () => request(app.getHttpServer());

  beforeAll(async () => {
    ({ app, mailer } = await createTestApp());
    prisma = app.get(PrismaService);
  });

  afterAll(async () => {
    await app.close();
  });

  /** Asks for an upload URL and PUTs the file to the bucket through it, as the app does. */
  async function upload(auth: string, kind: string, fileName: string, body = jpeg()): Promise<string> {
    const res = await http()
      .post('/v1/verification/documents')
      .set('Authorization', auth)
      .send({ kind, contentType: 'image/jpeg', sizeBytes: body.length, fileName })
      .expect(201);
    const put = await fetch(res.body.uploadUrl, { method: 'PUT', headers: res.body.headers, body });
    expect(put.status).toBe(200);
    return res.body.documentId;
  }

  async function submit(auth: string, idKind: string, idName = 'card.jpg', selfieName = 'selfie.jpg') {
    const idDocumentId = await upload(auth, idKind, idName);
    const selfieDocumentId = await upload(auth, 'SELFIE', selfieName);
    return http()
      .post('/v1/verification/submit')
      .set('Authorization', auth)
      .send({ idDocumentId, selfieDocumentId, biometricConsent: true });
  }

  const item = (body: { items: { type: string }[] }, type: string) =>
    body.items.find((i) => i.type === type) as Record<string, unknown>;

  it('verifies a local student from a student ID card and a selfie', async () => {
    const { auth, userId } = await signUpStudent(app, mailer, `aisyah.${run}@sd.taylors.edu.my`);

    const before = await http().get('/v1/verification').set('Authorization', auth).expect(200);
    expect(before.body.verified).toBe(false);
    expect(before.body.items.map((i: { type: string; status: string }) => [i.type, i.status])).toEqual([
      ['STUDENT_ID', 'NOT_STARTED'],
      ['IDENTITY', 'NOT_STARTED'],
    ]);

    const res = await submit(auth, 'STUDENT_ID_CARD');
    expect(res.status).toBe(200);
    expect(res.body.verified).toBe(true);
    expect(item(res.body, 'STUDENT_ID')).toMatchObject({ status: 'APPROVED', isRequired: true });
    // A student ID approval lasts 12 months; an identity approval does not expire (D6).
    const validUntil = new Date(item(res.body, 'STUDENT_ID').validUntil as string);
    expect(validUntil.getTime() - Date.now()).toBeGreaterThan(360 * 24 * 60 * 60 * 1000);
    expect(item(res.body, 'IDENTITY').validUntil).toBeNull();

    // Explicit consent to the selfie check is recorded (NFR-06), and every change is audited (NFR-12).
    const consents = await prisma.consentRecord.findMany({ where: { userId } });
    expect(consents.map((c) => c.purpose).sort()).toEqual(['BIOMETRIC_VERIFICATION', 'TERMS_AND_PRIVACY']);
    const cases = await prisma.verificationCase.findMany({ where: { userId } });
    const audit = await prisma.auditLog.findMany({ where: { targetId: { in: cases.map((c) => c.id) } } });
    expect(audit.map((a) => a.action).sort()).toEqual([
      'VERIFICATION_APPROVED',
      'VERIFICATION_APPROVED',
      'VERIFICATION_SUBMITTED',
      'VERIFICATION_SUBMITTED',
    ]);

    // BR-14: the files are set to go 30 days after the decision, with their hash kept.
    const documents = await prisma.document.findMany({ where: { userId } });
    expect(documents).toHaveLength(2);
    for (const d of documents) {
      expect(d.sha256).toMatch(/^[0-9a-f]{64}$/);
      const days = (d.deleteAfter!.getTime() - Date.now()) / (24 * 60 * 60 * 1000);
      expect(days).toBeGreaterThan(29.9);
      expect(days).toBeLessThan(30.1);
    }

    expect((await submit(auth, 'STUDENT_ID_CARD')).body.code).toBe('ALREADY_VERIFIED');
  });

  it('refuses a submission without consent, without the files, or with a file that is not a photo', async () => {
    const { auth } = await signUpStudent(app, mailer, `nurul.${run}@sd.taylors.edu.my`);
    const idDocumentId = await upload(auth, 'STUDENT_ID_CARD', 'card.jpg');

    // Asked for an upload URL but never sent the file.
    const pending = await http()
      .post('/v1/verification/documents')
      .set('Authorization', auth)
      .send({ kind: 'SELFIE', contentType: 'image/jpeg', sizeBytes: 316 })
      .expect(201);
    const send = (body: Record<string, unknown>) =>
      http().post('/v1/verification/submit').set('Authorization', auth).send(body);

    await send({ idDocumentId, selfieDocumentId: pending.body.documentId, biometricConsent: false }).expect(400);
    const missing = await send({ idDocumentId, selfieDocumentId: pending.body.documentId, biometricConsent: true });
    expect(missing.body.code).toBe('DOCUMENT_NOT_UPLOADED');

    // HTML sent as "image/jpeg": the first bytes give it away.
    const html = Buffer.from('<html><script>alert(1)</script></html>'.padEnd(316, ' '));
    const fake = await upload(auth, 'SELFIE', 'selfie.jpg', html);
    const unreadable = await send({ idDocumentId, selfieDocumentId: fake, biometricConsent: true });
    expect(unreadable.body.code).toBe('DOCUMENT_UNREADABLE');

    // A student cannot upload a poster's document, and files over 10 MB are refused up front.
    const wrongKind = await http()
      .post('/v1/verification/documents')
      .set('Authorization', auth)
      .send({ kind: 'ID_CARD', contentType: 'image/jpeg', sizeBytes: 316 })
      .expect(400);
    expect(wrongKind.body.code).toBe('DOCUMENT_KIND_NOT_ALLOWED');
    await http()
      .post('/v1/verification/documents')
      .set('Authorization', auth)
      .send({ kind: 'SELFIE', contentType: 'image/jpeg', sizeBytes: 10 * 1024 * 1024 + 1 })
      .expect(400);

    await http().get('/v1/verification').expect(401);
  });

  it('refuses a file that does not match the upload URL', async () => {
    const { auth } = await signUpStudent(app, mailer, `daniel.${run}@sd.taylors.edu.my`);
    const res = await http()
      .post('/v1/verification/documents')
      .set('Authorization', auth)
      .send({ kind: 'SELFIE', contentType: 'image/jpeg', sizeBytes: 316 })
      .expect(201);
    const bigger = await fetch(res.body.uploadUrl, { method: 'PUT', headers: res.body.headers, body: Buffer.alloc(5000) });
    expect(bigger.status).toBe(403);
    const otherType = await fetch(res.body.uploadUrl, { method: 'PUT', headers: { 'content-type': 'text/html' }, body: jpeg() });
    expect(otherType.status).toBe(403);
  });

  it("does not accept another user's upload", async () => {
    const owner = await signUpStudent(app, mailer, `owner.${run}@sd.taylors.edu.my`);
    const other = await signUpStudent(app, mailer, `other.${run}@sd.taylors.edu.my`);
    const idDocumentId = await upload(owner.auth, 'STUDENT_ID_CARD', 'card.jpg');
    const selfieDocumentId = await upload(other.auth, 'SELFIE', 'selfie.jpg');
    const res = await http()
      .post('/v1/verification/submit')
      .set('Authorization', other.auth)
      .send({ idDocumentId, selfieDocumentId, biometricConsent: true })
      .expect(400);
    expect(res.body.code).toBe('DOCUMENT_NOT_FOUND');
  });

  it('gives 3 tries, then one human review (D6)', async () => {
    const { auth } = await signUpPoster(app, `tries.${run}@example.my`);

    const first = await submit(auth, 'ID_CARD', 'card.jpg', 'reject-selfie.jpg');
    expect(first.body.verified).toBe(false);
    expect(item(first.body, 'IDENTITY')).toMatchObject({
      status: 'REJECTED',
      reason: 'Your selfie did not match the photo on your ID.',
      checks: [
        { check: 'PHOTO_CLEAR', result: 'PASSED' },
        { check: 'FACE_MATCHES', result: 'FAILED' },
      ],
      attemptsLeft: 2,
      canRequestHumanReview: false,
    });
    const early = await http().post('/v1/verification/human-review').set('Authorization', auth).send({ type: 'IDENTITY' });
    expect(early.body.code).toBe('HUMAN_REVIEW_NOT_AVAILABLE');

    await submit(auth, 'ID_CARD', 'reject-card.jpg');
    const third = await submit(auth, 'ID_CARD', 'reject-card.jpg');
    expect(item(third.body, 'IDENTITY')).toMatchObject({ status: 'REJECTED', attemptsLeft: 0, canRequestHumanReview: true });
    expect((await submit(auth, 'ID_CARD')).body.code).toBe('NO_TRIES_LEFT');

    const review = await http()
      .post('/v1/verification/human-review')
      .set('Authorization', auth)
      .send({ type: 'IDENTITY' })
      .expect(200);
    expect(item(review.body, 'IDENTITY')).toMatchObject({ status: 'IN_REVIEW', waitingOn: 'ADMIN', canRequestHumanReview: false });
    await http().post('/v1/verification/human-review').set('Authorization', auth).send({ type: 'IDENTITY' }).expect(409);
    expect((await submit(auth, 'ID_CARD')).body.code).toBe('VERIFICATION_IN_PROGRESS');
  });

  it('sends an unclear result to the admin queue (ADR-14)', async () => {
    const { auth } = await signUpPoster(app, `unclear.${run}@example.my`);
    const res = await submit(auth, 'ID_CARD', 'unclear-card.jpg');
    expect(res.body.verified).toBe(false);
    expect(item(res.body, 'IDENTITY')).toMatchObject({ status: 'IN_REVIEW', waitingOn: 'ADMIN' });
  });

  it('lets a business poster publish without SSM, and adds the SSM badge when approved (D3)', async () => {
    const { auth } = await signUpPoster(app, `kopi.${run}@example.my`, 'Kopi Corner');
    const res = await submit(auth, 'ID_CARD');
    expect(res.body.verified).toBe(true);
    expect(item(res.body, 'SSM')).toMatchObject({ status: 'NOT_STARTED', isRequired: false });

    const ssm = (ssmNumber: string, certificateDocumentId: string) =>
      http().post('/v1/verification/ssm').set('Authorization', auth).send({ ssmNumber, certificateDocumentId });

    await ssm('12345', await upload(auth, 'SSM_CERTIFICATE', 'ssm.jpg')).expect(400);
    const rejected = await ssm('202301019999', await upload(auth, 'SSM_CERTIFICATE', 'ssm.jpg')).expect(200);
    expect(item(rejected.body, 'SSM')).toMatchObject({
      status: 'REJECTED',
      reason: 'No business with this SSM number was found.',
      attemptsLeft: 2,
    });
    // A failed SSM check does not take away the right to publish.
    expect(rejected.body.verified).toBe(true);

    const approved = await ssm('202301012345', await upload(auth, 'SSM_CERTIFICATE', 'ssm.jpg')).expect(200);
    expect(item(approved.body, 'SSM').status).toBe('APPROVED');

    const individual = await signUpPoster(app, `solo.${run}@example.my`);
    const notBusiness = await http()
      .post('/v1/verification/ssm')
      .set('Authorization', individual.auth)
      .send({ ssmNumber: '202301012345', certificateDocumentId: randomUUID() })
      .expect(403);
    expect(notBusiness.body.code).toBe('SSM_NOT_FOR_ACCOUNT');
  });

  describe('international students (FR-05)', () => {
    const office = 'international-office.taylor-s-university@gigconnect.local';
    const tokenIn = (text: string) => /compliance\?token=([\w-]+)/.exec(text)![1];

    async function submitted(name: string) {
      const email = `${name}.${run}@sd.taylors.edu.my`;
      const student = await signUpStudent(app, mailer, email, { isInternational: true, fullName: `Test ${name}` });
      const res = await submit(student.auth, 'STUDENT_ID_CARD');
      return { ...student, email, res };
    }

    it("emails the international office a one-time link and applies the office's answer", async () => {
      const { auth, email, res } = await submitted('wei');
      // Documents are approved, but the student cannot apply until the office confirms (BR-01).
      expect(res.body.verified).toBe(false);
      expect(item(res.body, 'INTL_COMPLIANCE')).toMatchObject({ status: 'IN_REVIEW', waitingOn: 'UNIVERSITY' });

      const message = mailer.last(office)!;
      expect(message.text).toContain(email);
      const token = tokenIn(message.text);

      const shown = await http().post('/v1/verification/compliance/look-up').send({ token }).expect(200);
      expect(shown.body).toMatchObject({ studentName: 'Test wei', studentEmail: email, universityName: "Taylor's University" });
      const days = (new Date(shown.body.expiresAt).getTime() - Date.now()) / (24 * 60 * 60 * 1000);
      expect(Math.round(days)).toBe(14);

      await http().post('/v1/verification/compliance/look-up').send({ token: `${token}x` }).expect(404);
      await http().post('/v1/verification/compliance/decide').send({ token, decision: 'CONFIRM' }).expect(204);
      // The link works once.
      const again = await http().post('/v1/verification/compliance/decide').send({ token, decision: 'CANNOT_CONFIRM' }).expect(404);
      expect(again.body.code).toBe('COMPLIANCE_LINK_INVALID');

      const after = await http().get('/v1/verification').set('Authorization', auth).expect(200);
      expect(after.body.verified).toBe(true);
      expect(item(after.body, 'INTL_COMPLIANCE').status).toBe('APPROVED');
    });

    it('keeps the student unverified when the office cannot confirm, and offers a human review', async () => {
      const { auth } = await submitted('ravi');
      const token = tokenIn(mailer.last(office)!.text);
      await http().post('/v1/verification/compliance/decide').send({ token, decision: 'CANNOT_CONFIRM' }).expect(204);

      const after = await http().get('/v1/verification').set('Authorization', auth).expect(200);
      expect(after.body.verified).toBe(false);
      expect(item(after.body, 'INTL_COMPLIANCE')).toMatchObject({
        status: 'REJECTED',
        reason: "Your university's international office could not confirm your eligibility.",
        canRequestHumanReview: true,
      });
    });

    it('moves the case to an Admin when the office does not answer in 14 days', async () => {
      const { auth, userId } = await submitted('lena');
      const token = tokenIn(mailer.last(office)!.text);
      await prisma.verificationCase.updateMany({
        where: { userId, type: 'INTL_COMPLIANCE' },
        data: { linkExpiresAt: new Date(Date.now() - 1000) },
      });
      await http().post('/v1/verification/compliance/look-up').send({ token }).expect(404);

      await app.get(VerificationMaintenanceService).run();
      const after = await http().get('/v1/verification').set('Authorization', auth).expect(200);
      expect(item(after.body, 'INTL_COMPLIANCE')).toMatchObject({ status: 'IN_REVIEW', waitingOn: 'ADMIN' });
    });
  });

  it('expires a student ID approval after its validity and deletes ID images when due (D6, BR-14)', async () => {
    const { auth, userId } = await signUpStudent(app, mailer, `expiry.${run}@sd.taylors.edu.my`);
    expect((await submit(auth, 'STUDENT_ID_CARD')).body.verified).toBe(true);

    const past = new Date(Date.now() - 1000);
    await prisma.verificationCase.updateMany({ where: { userId, type: 'STUDENT_ID' }, data: { validUntil: past } });
    await prisma.document.updateMany({ where: { userId }, data: { deleteAfter: past } });
    const before = await prisma.document.findMany({ where: { userId } });
    const result = await app.get(VerificationMaintenanceService).run();
    expect(result.casesExpired).toBeGreaterThanOrEqual(1);
    expect(result.filesDeleted).toBeGreaterThanOrEqual(2);

    const after = await http().get('/v1/verification').set('Authorization', auth).expect(200);
    expect(after.body.verified).toBe(false);
    // Expired, with 3 new tries.
    expect(item(after.body, 'STUDENT_ID')).toMatchObject({ status: 'EXPIRED', attemptsLeft: 3 });
    expect(item(after.body, 'IDENTITY').status).toBe('APPROVED');

    // The rows stay with their hash; the files are gone from the bucket.
    const documents = await prisma.document.findMany({ where: { userId } });
    expect(documents.every((d) => d.deletedAt !== null && d.sha256 !== null && d.originalName === null)).toBe(true);
    const { StorageDisk } = await import('@nestjs/storage');
    for (const d of before) expect(await app.get(StorageDisk).exists(d.storageKey)).toBe(false);
  });

  it('keeps the audit log append-only (NFR-12)', async () => {
    const entry = await prisma.auditLog.findFirstOrThrow();
    await expect(prisma.auditLog.update({ where: { id: entry.id }, data: { action: 'CHANGED' } })).rejects.toThrow(/append-only/);
    await expect(prisma.auditLog.delete({ where: { id: entry.id } })).rejects.toThrow(/append-only/);
  });
});
