import { Logger, Module } from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import { JwtModule } from '@nestjs/jwt';
import { AccessTokenGuard } from './auth/access-token.guard.js';
import { AuthCodesService } from './auth/auth-codes.service.js';
import { AuthController } from './auth/auth.controller.js';
import { AuthService } from './auth/auth.service.js';
import { LoginLockService } from './auth/login-lock.service.js';
import { TokensService } from './auth/tokens.service.js';
import { IdentityDirectoryService } from './directory/identity-directory.service.js';
import { ClaudeProfileAssistant } from './profile/assistant/claude-profile-assistant.js';
import { MockProfileAssistant } from './profile/assistant/mock-profile-assistant.js';
import { NoProfileAssistant, ProfileAssistant } from './profile/assistant/profile-assistant.js';
import { ProfileAssistantService } from './profile/profile-assistant.service.js';
import { ProfileController } from './profile/profile.controller.js';
import { ProfileService } from './profile/profile.service.js';
import { UniversitiesController } from './universities/universities.controller.js';

/** PROFILE_ASSISTANT: "off" (default), "mock" (canned answers) or "claude" (needs ANTHROPIC_API_KEY). */
function profileAssistant(config: ConfigService): ProfileAssistant {
  const choice = config.get<string>('PROFILE_ASSISTANT') || 'off';
  if (choice === 'mock') return new MockProfileAssistant();
  if (choice === 'off') return new NoProfileAssistant();
  if (choice !== 'claude') throw new Error(`PROFILE_ASSISTANT="${choice}" is not one of off, mock, claude`);
  const apiKey = config.get<string>('ANTHROPIC_API_KEY');
  if (!apiKey) {
    // Leader decision D8: without a key the app falls back to the normal edit form.
    new Logger('Profile').warn('PROFILE_ASSISTANT is "claude" but ANTHROPIC_API_KEY is empty: the AI profile chat is off');
    return new NoProfileAssistant();
  }
  return new ClaudeProfileAssistant(apiKey, config.get<string>('PROFILE_ASSISTANT_MODEL') || 'claude-opus-5-5');
}

// M1 Identity & Profile. Owns: users, student_profiles, poster_profiles, universities, consent_records, device_tokens (register §3).
// Other modules call this one through its exported services or outbox events, never its tables.
@Module({
  imports: [JwtModule.register({})],
  controllers: [AuthController, UniversitiesController, ProfileController],
  providers: [
    AuthService,
    TokensService,
    AuthCodesService,
    LoginLockService,
    AccessTokenGuard,
    IdentityDirectoryService,
    ProfileService,
    ProfileAssistantService,
    { provide: ProfileAssistant, inject: [ConfigService], useFactory: profileAssistant },
  ],
  exports: [TokensService, AccessTokenGuard, IdentityDirectoryService],
})
export class IdentityModule {}
