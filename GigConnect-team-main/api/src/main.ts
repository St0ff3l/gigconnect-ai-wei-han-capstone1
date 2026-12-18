import { NestFactory } from '@nestjs/core';
import { SwaggerModule } from '@nestjs/swagger';
import { AppModule } from './app.module.js';
import { configureApp } from './configure-app.js';
import { assertProductionConfig } from './platform/config/production-config.js';
import { buildOpenApi } from './platform/openapi/openapi.js';

async function bootstrap() {
  const app = await NestFactory.create(AppModule);
  // After create: ConfigModule has loaded .env into process.env by now.
  assertProductionConfig();
  configureApp(app);
  // Credentials on: the web app's refresh token travels in an httpOnly cookie (ADR-13).
  app.enableCors({
    origin: (process.env.CORS_ORIGINS ?? 'http://localhost:8080').split(','),
    credentials: true,
  });
  // The interactive docs list every route, admin ones included: development only, unless
  // API_DOCS="on". The committed openapi.json is built separately (pnpm openapi).
  if (process.env.NODE_ENV !== 'production' || process.env.API_DOCS === 'on') {
    SwaggerModule.setup('docs', app, () => buildOpenApi(app));
  }
  await app.listen(process.env.PORT ?? 3000);
}
await bootstrap();
