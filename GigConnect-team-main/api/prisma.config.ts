import 'dotenv/config';
import { defineConfig } from 'prisma/config';

export default defineConfig({
  // One schema file per module (register §3); the folder is read as one schema.
  schema: 'prisma/schema',
  migrations: {
    path: 'prisma/migrations',
    seed: 'tsx prisma/seed.ts',
  },
  datasource: {
    url: process.env['DATABASE_URL'],
  },
});
