import { INestApplication } from '@nestjs/common';
import { Test, type TestingModuleBuilder } from '@nestjs/testing';
import request from 'supertest';
import { App } from 'supertest/types.js';
import { AppModule } from '../../src/app.module.js';
import { configureApp } from '../../src/configure-app.js';
import { Mailer, type MailMessage } from '../../src/platform/mail/mailer.js';

export class FakeMailer extends Mailer {
  readonly sent: MailMessage[] = [];
  async send(message: MailMessage): Promise<void> {
    this.sent.push(message);
  }
  last(to: string): MailMessage | undefined {
    return this.sent.filter((m) => m.to === to).at(-1);
  }
  lastCode(to: string): string {
    return /\d{6}/.exec(this.last(to)?.text ?? '')![0];
  }
}

/**
 * The whole API with email captured in memory. Needs PostgreSQL (migrated and seeded), Redis
 * and the private bucket from docker-compose.yml, or the CI services.
 */
export async function createTestApp(
  configure: (builder: TestingModuleBuilder) => TestingModuleBuilder = (builder) => builder,
): Promise<{ app: INestApplication<App>; mailer: FakeMailer }> {
  const mailer = new FakeMailer();
  const moduleRef = await configure(
    Test.createTestingModule({ imports: [AppModule] }).overrideProvider(Mailer).useValue(mailer),
  ).compile();
  const app = moduleRef.createNestApplication<INestApplication<App>>();
  configureApp(app);
  await app.init();
  return { app, mailer };
}

export const PASSWORD = 'correct-horse-battery';

/** Signs up a student at Taylor's and confirms the email. Returns the `Authorization` header value. */
export async function signUpStudent(
  app: INestApplication<App>,
  mailer: FakeMailer,
  email: string,
  overrides: Record<string, unknown> = {},
): Promise<{ auth: string; userId: string }> {
  const http = request(app.getHttpServer());
  const universities = await http.get('/v1/universities').expect(200);
  const universityId = universities.body.find((u: { name: string }) => u.name === "Taylor's University").id;
  const res = await http
    .post('/v1/auth/sign-up/student')
    .send({
      fullName: 'Aisyah Rahman',
      universityId,
      email,
      phone: '012 345 6789',
      password: PASSWORD,
      isInternational: false,
      acceptedTerms: true,
      ...overrides,
    })
    .expect(201);
  const auth = `Bearer ${res.body.accessToken}`;
  await http.post('/v1/auth/email/verify').set('Authorization', auth).send({ code: mailer.lastCode(email) }).expect(200);
  return { auth, userId: res.body.user.id };
}

export async function signUpPoster(
  app: INestApplication<App>,
  email: string,
  businessName?: string,
): Promise<{ auth: string; userId: string }> {
  const res = await request(app.getHttpServer())
    .post('/v1/auth/sign-up/poster')
    .send({ fullName: 'Farah Lim', email, phone: '+60128884421', businessName, password: PASSWORD, acceptedTerms: true })
    .expect(201);
  return { auth: `Bearer ${res.body.accessToken}`, userId: res.body.user.id };
}
