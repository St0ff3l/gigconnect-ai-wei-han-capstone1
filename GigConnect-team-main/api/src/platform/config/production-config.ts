/** Words that mark a value copied from `.env.example` or CI rather than generated. */
const PLACEHOLDER = /dev-only|change-me|^ci-/i;
const MIN_SECRET_LENGTH = 32;

/**
 * The settings that are fine on a laptop but unsafe on a server. Empty when nothing is wrong
 * or when NODE_ENV is not "production".
 */
export function productionConfigProblems(env: NodeJS.ProcessEnv): string[] {
  if (env.NODE_ENV !== 'production') return [];
  const problems: string[] = [];

  for (const name of ['JWT_ACCESS_SECRET', 'JWT_REFRESH_SECRET']) {
    const value = env[name] ?? '';
    if (value.length < MIN_SECRET_LENGTH || PLACEHOLDER.test(value)) {
      problems.push(`${name} must be a generated secret of at least ${MIN_SECRET_LENGTH} characters (openssl rand -base64 48)`);
    }
  }
  if (env.JWT_ACCESS_SECRET && env.JWT_ACCESS_SECRET === env.JWT_REFRESH_SECRET) {
    problems.push('JWT_ACCESS_SECRET and JWT_REFRESH_SECRET must be different');
  }
  if (env.COOKIE_SECURE !== 'true') {
    problems.push('COOKIE_SECURE must be "true", so the refresh cookie travels over HTTPS only');
  }
  if (!env.APP_WEB_URL?.startsWith('https://')) {
    problems.push('APP_WEB_URL must be an https:// address');
  }
  const origins = (env.CORS_ORIGINS ?? '').split(',').map((o) => o.trim()).filter(Boolean);
  if (origins.length === 0 || origins.some((o) => !o.startsWith('https://'))) {
    problems.push('CORS_ORIGINS must list the https:// addresses of the web app');
  }
  // The mocks approve every normal upload (OI-01, D-06). A deployment may still use them, for a
  // demonstration, but only when someone has said so on purpose.
  for (const name of ['EKYC_PROVIDER', 'SSM_PROVIDER']) {
    if (env[name] === 'mock' && env.ALLOW_MOCK_PROVIDERS !== 'true') {
      problems.push(`${name} is "mock", which approves every submission. Set ALLOW_MOCK_PROVIDERS="true" only for a demonstration`);
    }
  }
  return problems;
}

/** Stops the server before it listens when a production setting is unsafe. */
export function assertProductionConfig(env: NodeJS.ProcessEnv = process.env): void {
  const problems = productionConfigProblems(env);
  if (problems.length > 0) {
    throw new Error(`Unsafe production settings:\n- ${problems.join('\n- ')}`);
  }
}
