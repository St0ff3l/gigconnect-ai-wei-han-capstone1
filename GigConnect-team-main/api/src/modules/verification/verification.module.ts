import { Logger, Module } from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import { IdentityModule } from '../identity/identity.module.js';
import { ComplianceService } from './compliance.service.js';
import { EkycProvider } from './providers/ekyc-provider.js';
import { MockEkycProvider } from './providers/mock-ekyc.provider.js';
import { MockSsmRegistry } from './providers/mock-ssm.registry.js';
import { SsmRegistry } from './providers/ssm-registry.js';
import { VerificationCasesService } from './verification-cases.service.js';
import { VerificationMaintenanceService } from './verification-maintenance.service.js';
import { VerificationStatusService } from './verification-status.service.js';
import { VerificationController } from './verification.controller.js';
import { VerificationService } from './verification.service.js';

/** Picks the adapter named in the environment (NFR-10). Only the mocks exist so far (OI-01, D-06). */
function adapter<T>(setting: string, adapters: Record<string, () => T>) {
  return (config: ConfigService): T => {
    // No default: a missing setting must stop the server, not quietly pick the mock that
    // approves everything. Production refuses the mock unless ALLOW_MOCK_PROVIDERS is set.
    const name = config.get<string>(setting);
    if (!name) throw new Error(`${setting} is not set. Use "mock" for development (see .env.example)`);
    const create = adapters[name];
    if (!create) throw new Error(`${setting}="${name}" is not a known provider (${Object.keys(adapters).join(', ')})`);
    if (name === 'mock') new Logger('Verification').warn(`${setting} is the mock: it approves every normal submission`);
    return create();
  };
}

// M2 Verification. Owns: verification_cases, documents (register §3).
// Other modules call this one through its exported services or outbox events, never its tables.
@Module({
  imports: [IdentityModule],
  controllers: [VerificationController],
  providers: [
    VerificationService,
    VerificationCasesService,
    VerificationStatusService,
    ComplianceService,
    VerificationMaintenanceService,
    {
      provide: EkycProvider,
      inject: [ConfigService],
      useFactory: adapter<EkycProvider>('EKYC_PROVIDER', { mock: () => new MockEkycProvider() }),
    },
    {
      provide: SsmRegistry,
      inject: [ConfigService],
      useFactory: adapter<SsmRegistry>('SSM_PROVIDER', { mock: () => new MockSsmRegistry() }),
    },
  ],
  exports: [VerificationStatusService],
})
export class VerificationModule {}
