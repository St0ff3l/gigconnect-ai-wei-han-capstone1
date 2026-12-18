import { INestApplication } from '@nestjs/common';
import { randomUUID } from 'node:crypto';
import request from 'supertest';
import { App } from 'supertest/types.js';
import { MockProfileAssistant } from '../src/modules/identity/profile/assistant/mock-profile-assistant.js';
import {
  ProfileAssistant,
  type AssistantTurn,
} from '../src/modules/identity/profile/assistant/profile-assistant.js';
import { createTestApp, FakeMailer, signUpPoster, signUpStudent } from './support/test-app.js';

const jpeg = (fill = 7) =>
  Buffer.concat([Buffer.from([0xff, 0xd8, 0xff, 0xe0, 0, 0x10, 0x4a, 0x46, 0x49, 0x46, 0, 1, 1, 0, 0, 1]), Buffer.alloc(300, fill)]);

/** An assistant the tests script: the mock's answers unless `next` is set. */
class ScriptedAssistant extends MockProfileAssistant {
  next: AssistantTurn | Error | null = null;
  override async turn(...args: Parameters<MockProfileAssistant['turn']>): Promise<AssistantTurn> {
    const next = this.next;
    this.next = null;
    if (next instanceof Error) throw next;
    return next ?? super.turn(...args);
  }
}

describe('Profile (e2e, FR-06)', () => {
  let app: INestApplication<App>;
  let mailer: FakeMailer;
  const assistant = new ScriptedAssistant();
  const run = randomUUID().slice(0, 8);
  const http = () => request(app.getHttpServer());
  let skills: { id: string; name: string }[];
  const skillId = (name: string) => skills.find((s) => s.name === name)!.id;

  beforeAll(async () => {
    ({ app, mailer } = await createTestApp((builder) => builder.overrideProvider(ProfileAssistant).useValue(assistant)));
    const student = await signUpStudent(app, mailer, `skills.${run}@sd.taylors.edu.my`);
    skills = (await http().get('/v1/skills').set('Authorization', student.auth).expect(200)).body;
  });

  afterAll(async () => {
    await app.close();
  });

  const patch = (auth: string, body: Record<string, unknown>) =>
    http().patch('/v1/profile').set('Authorization', auth).send(body);

  it('lists the fixed skills in order', () => {
    expect(skills.length).toBeGreaterThanOrEqual(20);
    expect(skills.slice(0, 2).map((s) => s.name)).toEqual(['Barista', 'Customer service']);
  });

  it('lets a student set skills, "About me" and phone', async () => {
    const { auth } = await signUpStudent(app, mailer, `aisyah.${run}@sd.taylors.edu.my`);
    const start = await http().get('/v1/profile').set('Authorization', auth).expect(200);
    expect(start.body).toMatchObject({
      fullName: 'Aisyah Rahman',
      fullNameLocked: false,
      universityName: "Taylor's University",
      skills: [],
      about: null,
      photoUrl: null,
      businessName: null,
      assistantAvailable: true,
    });

    const saved = await patch(auth, {
      skillIds: [skillId('Canva'), skillId('Barista')],
      about: '  Second-year design student. Friendly and on time.  ',
      phone: '011 2222 3333',
    }).expect(200);
    // Skills come back in the list's order, not the order sent.
    expect(saved.body.skills.map((s: { name: string }) => s.name)).toEqual(['Barista', 'Canva']);
    expect(saved.body.about).toBe('Second-year design student. Friendly and on time.');
    expect(saved.body.phone).toBe('+601122223333');

    // A partial update leaves the rest alone; null clears "About me".
    const cleared = await patch(auth, { about: null }).expect(200);
    expect(cleared.body.about).toBeNull();
    expect(cleared.body.skills).toHaveLength(2);
    expect((await patch(auth, { skillIds: [] }).expect(200)).body.skills).toEqual([]);
  });

  it('refuses more than 10 skills, unknown skills, a long "About me" and poster fields for a student', async () => {
    const { auth } = await signUpStudent(app, mailer, `limits.${run}@sd.taylors.edu.my`);
    await patch(auth, { skillIds: skills.slice(0, 11).map((s) => s.id) }).expect(400);
    expect((await patch(auth, { skillIds: [randomUUID()] }).expect(400)).body.code).toBe('UNKNOWN_SKILL');
    expect((await patch(auth, { about: 'x'.repeat(301) }).expect(400)).body.code).toBe('ABOUT_TOO_LONG');
    await patch(auth, { about: 'x'.repeat(300) }).expect(200);
    expect((await patch(auth, { businessName: 'Kopi Corner' }).expect(400)).body.code).toBe('FIELD_NOT_FOR_ACCOUNT');
    await http().get('/v1/profile').expect(401);
  });

  it('lets a poster edit business details; a business name decides the account type', async () => {
    const { auth } = await signUpPoster(app, `farah.${run}@example.my`);
    const start = await http().get('/v1/profile').set('Authorization', auth).expect(200);
    expect(start.body).toMatchObject({ accountType: 'INDIVIDUAL_POSTER', universityName: null, assistantAvailable: false });

    const business = await patch(auth, { businessName: 'Kopi Corner', about: 'Neighbourhood café in SS15.' }).expect(200);
    expect(business.body).toMatchObject({
      accountType: 'BUSINESS_POSTER',
      businessName: 'Kopi Corner',
      about: 'Neighbourhood café in SS15.',
    });
    // The session's account type follows.
    expect((await http().get('/v1/auth/me').set('Authorization', auth).expect(200)).body.accountType).toBe('BUSINESS_POSTER');

    expect((await patch(auth, { businessName: null }).expect(200)).body).toMatchObject({
      accountType: 'INDIVIDUAL_POSTER',
      businessName: null,
    });
    // The generated Dart client cannot send null, so an empty string clears too.
    await patch(auth, { businessName: 'Kopi Corner' }).expect(200);
    expect((await patch(auth, { businessName: '', about: '' }).expect(200)).body).toMatchObject({
      accountType: 'INDIVIDUAL_POSTER',
      businessName: null,
      about: null,
    });
    expect((await patch(auth, { skillIds: [skillId('Barista')] }).expect(400)).body.code).toBe('FIELD_NOT_FOR_ACCOUNT');
    await patch(auth, { about: 'x'.repeat(500) }).expect(200);
    await patch(auth, { about: 'x'.repeat(501) }).expect(400);
  });

  it('refuses names with line breaks, angle brackets or a web address', async () => {
    const { auth } = await signUpPoster(app, `names.${run}@example.my`);
    for (const fullName of ['Farah\nClick http://evil.example', 'Farah <b>Lim</b>', 'Farah www.evil.example']) {
      await patch(auth, { fullName }).expect(400);
    }
    await patch(auth, { businessName: 'Kopi Corner\r\nBcc: someone@example.my' }).expect(400);
    // A right-to-left override makes "Farah\u202Egnp.exe" display as "Farahexe.png".
    await patch(auth, { fullName: 'Farah\u202Egnp.exe' }).expect(400);
    await patch(auth, { businessName: 'Kopi \u2067Corner' }).expect(400);
    // Arabic, Chinese and Tamil names still pass.
    await patch(auth, { fullName: 'عبدالله العطا' }).expect(200);
    await patch(auth, { fullName: '陈伟' }).expect(200);
    await patch(auth, { fullName: 'தமிழ் செல்வி' }).expect(200);
    // Ordinary Malaysian names and business names still pass.
    await patch(auth, { fullName: "Muhammad @ Ahmad bin Abdullah", businessName: 'Kopi Corner Sdn. Bhd.' }).expect(200);
    await patch(auth, { fullName: 'Siti Aminah a/p Rajan' }).expect(200);
  });

  it('caps photo upload links at 20 a day', async () => {
    const { auth } = await signUpPoster(app, `uploads.${run}@example.my`);
    const ask = () =>
      http().post('/v1/profile/photo/upload').set('Authorization', auth).send({ contentType: 'image/jpeg', sizeBytes: 1000 });
    for (let i = 0; i < 20; i++) await ask().expect(201);
    expect((await ask().expect(429)).body.code).toBe('TOO_MANY_UPLOADS');
  });

  it('locks the name once identity is verified', async () => {
    const { auth } = await signUpPoster(app, `locked.${run}@example.my`);
    await patch(auth, { fullName: 'Farah Lim Mei' }).expect(200);

    const upload = async (kind: string) => {
      const body = jpeg();
      const res = await http()
        .post('/v1/verification/documents')
        .set('Authorization', auth)
        .send({ kind, contentType: 'image/jpeg', sizeBytes: body.length })
        .expect(201);
      await fetch(res.body.uploadUrl, { method: 'PUT', headers: res.body.headers, body });
      return res.body.documentId;
    };
    const verified = await http()
      .post('/v1/verification/submit')
      .set('Authorization', auth)
      .send({ idDocumentId: await upload('ID_CARD'), selfieDocumentId: await upload('SELFIE'), biometricConsent: true })
      .expect(200);
    expect(verified.body.verified).toBe(true);

    expect((await http().get('/v1/profile').set('Authorization', auth).expect(200)).body.fullNameLocked).toBe(true);
    expect((await patch(auth, { fullName: 'Someone Else' }).expect(409)).body.code).toBe('NAME_LOCKED');
    // Sending the unchanged name with other edits is fine.
    await patch(auth, { fullName: 'Farah Lim Mei', about: 'Hello.' }).expect(200);
  });

  it('stores a profile photo in the private bucket and replaces the old one', async () => {
    const { auth } = await signUpStudent(app, mailer, `photo.${run}@sd.taylors.edu.my`);
    const put = async (body: Buffer<ArrayBuffer>, contentType = 'image/jpeg') => {
      const res = await http()
        .post('/v1/profile/photo/upload')
        .set('Authorization', auth)
        .send({ contentType, sizeBytes: body.length })
        .expect(201);
      expect((await fetch(res.body.uploadUrl, { method: 'PUT', headers: res.body.headers, body })).status).toBe(200);
      return res.body.photoId as string;
    };
    const setPhoto = (photoId: string) => http().put('/v1/profile/photo').set('Authorization', auth).send({ photoId });

    expect((await setPhoto(randomUUID()).expect(400)).body.code).toBe('PHOTO_NOT_UPLOADED');

    const first = await setPhoto(await put(jpeg(1))).expect(200);
    const firstUrl = first.body.photoUrl as string;
    const shown = await fetch(firstUrl);
    expect(shown.status).toBe(200);
    expect(Buffer.from(await shown.arrayBuffer()).equals(jpeg(1))).toBe(true);
    // The bucket is private: the same object without the signature is refused.
    expect((await fetch(firstUrl.split('?')[0])).status).toBe(403);

    const second = await setPhoto(await put(jpeg(2))).expect(200);
    expect(second.body.photoUrl).not.toBe(firstUrl);
    expect((await fetch(firstUrl)).status).toBe(404);

    // HTML declared as PNG is refused, and the current photo stays.
    const html = Buffer.from('<html><script>alert(1)</script></html>'.padEnd(316, ' '));
    expect((await setPhoto(await put(html, 'image/png')).expect(400)).body.code).toBe('PHOTO_UNREADABLE');
    expect((await http().get('/v1/profile').set('Authorization', auth).expect(200)).body.photoUrl).toEqual(expect.any(String));

    await http()
      .post('/v1/profile/photo/upload')
      .set('Authorization', auth)
      .send({ contentType: 'image/jpeg', sizeBytes: 5 * 1024 * 1024 + 1 })
      .expect(400);

    const removed = await http().delete('/v1/profile/photo').set('Authorization', auth).expect(200);
    expect(removed.body.photoUrl).toBeNull();
    expect((await fetch(second.body.photoUrl)).status).toBe(404);
  });

  describe('AI profile chat (leader decisions D7 to D9)', () => {
    const ask = (auth: string, messages: { role: string; content: string }[]) =>
      http().post('/v1/profile/assistant').set('Authorization', auth).send({ messages });

    it('asks, then proposes skills and an "About me" without saving anything', async () => {
      const { auth } = await signUpStudent(app, mailer, `chat.${run}@sd.taylors.edu.my`);
      const first = { role: 'user', content: 'I study design at Taylor’s.' };
      const question = await ask(auth, [first]).expect(200);
      expect(question.body.proposal).toBeNull();
      expect(question.body.reply).toEqual(expect.any(String));

      const proposed = await ask(auth, [
        first,
        { role: 'assistant', content: question.body.reply },
        { role: 'user', content: 'I worked as a barista and I use Canva a lot.' },
      ]).expect(200);
      expect(proposed.body.proposal.skills.map((s: { name: string }) => s.name)).toEqual(['Barista', 'Canva']);
      expect(proposed.body.proposal.skills[0].id).toBe(skillId('Barista'));

      // Only the student's own save changes the profile.
      const profile = await http().get('/v1/profile').set('Authorization', auth).expect(200);
      expect(profile.body).toMatchObject({ skills: [], about: null });
    });

    it('keeps only listed skills and cuts the suggestion to the limits', async () => {
      const { auth } = await signUpStudent(app, mailer, `clean.${run}@sd.taylors.edu.my`);
      assistant.next = {
        reply: '  Here is a suggestion.  ',
        proposal: {
          skills: ['barista', 'Rocket science', 'Barista', ...skills.slice(1, 14).map((s) => s.name)],
          about: 'y'.repeat(400),
        },
      };
      const res = await ask(auth, [{ role: 'user', content: 'Anything.' }]).expect(200);
      expect(res.body.reply).toBe('Here is a suggestion.');
      expect(res.body.proposal.skills).toHaveLength(10);
      expect(res.body.proposal.skills.map((s: { name: string }) => s.name)).not.toContain('Rocket science');
      expect(new Set(res.body.proposal.skills.map((s: { id: string }) => s.id)).size).toBe(10);
      expect(res.body.proposal.about).toHaveLength(300);
    });

    it('is for students only, needs the student to speak last, and reports a failure', async () => {
      const poster = await signUpPoster(app, `nochat.${run}@example.my`);
      expect((await ask(poster.auth, [{ role: 'user', content: 'Hi' }]).expect(403)).body.code).toBe('ASSISTANT_FOR_STUDENTS');

      const { auth } = await signUpStudent(app, mailer, `turns.${run}@sd.taylors.edu.my`);
      expect(
        (await ask(auth, [{ role: 'user', content: 'Hi' }, { role: 'assistant', content: 'Hello' }]).expect(400)).body.code,
      ).toBe('ASSISTANT_BAD_TURN');
      await ask(auth, []).expect(400);
      await ask(auth, [{ role: 'user', content: 'x'.repeat(1001) }]).expect(400);
      await ask(auth, Array.from({ length: 21 }, () => ({ role: 'user', content: 'Hi' }))).expect(400);

      assistant.next = new Error('model unreachable');
      expect((await ask(auth, [{ role: 'user', content: 'Hi' }]).expect(503)).body.code).toBe('ASSISTANT_UNAVAILABLE');
    });

    it('allows 40 turns an hour for each student', async () => {
      const { auth } = await signUpStudent(app, mailer, `many.${run}@sd.taylors.edu.my`);
      for (let turn = 1; turn <= 40; turn++) await ask(auth, [{ role: 'user', content: 'Hi' }]).expect(200);
      const limited = await ask(auth, [{ role: 'user', content: 'Hi' }]).expect(429);
      expect(limited.body.code).toBe('ASSISTANT_LIMIT');
      expect(limited.body.retryAfterSeconds).toBeGreaterThan(3500);
    });
  });
});
