import { assertProductionConfig, productionConfigProblems } from './production-config.js';

const safe: NodeJS.ProcessEnv = {
  NODE_ENV: 'production',
  JWT_ACCESS_SECRET: 'a'.repeat(32) + 'access',
  JWT_REFRESH_SECRET: 'b'.repeat(32) + 'refresh',
  COOKIE_SECURE: 'true',
  APP_WEB_URL: 'https://app.example.my',
  CORS_ORIGINS: 'https://app.example.my',
  EKYC_PROVIDER: 'real',
  SSM_PROVIDER: 'real',
};

describe('productionConfigProblems', () => {
  it('accepts safe production settings', () => {
    expect(productionConfigProblems(safe)).toEqual([]);
  });

  it('checks nothing outside production', () => {
    expect(productionConfigProblems({ NODE_ENV: 'development', JWT_ACCESS_SECRET: 'x' })).toEqual([]);
    expect(productionConfigProblems({})).toEqual([]);
  });

  it('refuses the example and CI secrets, short secrets and one secret used twice', () => {
    expect(productionConfigProblems({ ...safe, JWT_ACCESS_SECRET: 'dev-only-access-secret-change-me-padding-padding' })).toHaveLength(1);
    expect(productionConfigProblems({ ...safe, JWT_REFRESH_SECRET: 'ci-refresh-secret-with-enough-length-to-pass' })).toHaveLength(1);
    expect(productionConfigProblems({ ...safe, JWT_ACCESS_SECRET: 'short' })).toHaveLength(1);
    expect(productionConfigProblems({ ...safe, JWT_REFRESH_SECRET: safe.JWT_ACCESS_SECRET })).toEqual([
      'JWT_ACCESS_SECRET and JWT_REFRESH_SECRET must be different',
    ]);
  });

  it('needs secure cookies and https addresses', () => {
    expect(productionConfigProblems({ ...safe, COOKIE_SECURE: 'false' })).toHaveLength(1);
    expect(productionConfigProblems({ ...safe, APP_WEB_URL: 'http://app.example.my' })).toHaveLength(1);
    expect(productionConfigProblems({ ...safe, CORS_ORIGINS: 'https://app.example.my,http://localhost:8080' })).toHaveLength(1);
    expect(productionConfigProblems({ ...safe, CORS_ORIGINS: undefined })).toHaveLength(1);
  });

  it('refuses the mock providers unless a demonstration is declared', () => {
    expect(productionConfigProblems({ ...safe, EKYC_PROVIDER: 'mock' })).toHaveLength(1);
    expect(productionConfigProblems({ ...safe, EKYC_PROVIDER: 'mock', SSM_PROVIDER: 'mock' })).toHaveLength(2);
    expect(productionConfigProblems({ ...safe, EKYC_PROVIDER: 'mock', SSM_PROVIDER: 'mock', ALLOW_MOCK_PROVIDERS: 'true' })).toEqual([]);
  });
});

describe('assertProductionConfig', () => {
  it('throws with every problem listed', () => {
    expect(() => assertProductionConfig({ ...safe, COOKIE_SECURE: 'false', EKYC_PROVIDER: 'mock' })).toThrow(
      /COOKIE_SECURE[\s\S]*EKYC_PROVIDER/,
    );
  });

  it('passes safe settings', () => {
    expect(() => assertProductionConfig(safe)).not.toThrow();
  });
});
