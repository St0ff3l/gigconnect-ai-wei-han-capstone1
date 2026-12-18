// Writes the OpenAPI contract to api/openapi.json without starting a server or touching the
// database: `pnpm openapi`. CI fails when the committed file is out of date.
import { writeFileSync } from 'node:fs';
import { resolve } from 'node:path';
import { NestFactory } from '@nestjs/core';
import { AppModule } from '../../app.module.js';
import { configureApp } from '../../configure-app.js';
import { buildOpenApi } from './openapi.js';

const app = await NestFactory.create(AppModule, { logger: false });
configureApp(app);
const target = resolve(import.meta.dirname, '../../../openapi.json');
writeFileSync(target, `${JSON.stringify(buildOpenApi(app), null, 2)}\n`);
await app.close();
console.log(`Wrote ${target}`);
