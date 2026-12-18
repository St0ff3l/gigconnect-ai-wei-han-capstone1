import Anthropic from '@anthropic-ai/sdk';
import { HttpStatus, Inject, Injectable, Logger } from '@nestjs/common';
import { Redis } from 'ioredis';
import { apiError } from '../../../platform/http/api-error.js';
import { PrismaService } from '../../../platform/prisma/prisma.service.js';
import { REDIS } from '../../../platform/redis/redis.module.js';
import { ProfileAssistant } from './assistant/profile-assistant.js';
import type { AssistantMessageDto, ProfileAssistantReplyDto } from './dto/profile.dto.js';
import { ASSISTANT_TURNS_PER_HOUR, MAX_SKILLS, STUDENT_ABOUT_MAX } from './profile.constants.js';

/**
 * The AI profile chat for students (FR-06; leader decisions D7 to D9, 16 Nov 2026). It only
 * suggests: the student saves a suggestion through the normal profile update.
 */
@Injectable()
export class ProfileAssistantService {
  private readonly logger = new Logger(ProfileAssistantService.name);

  constructor(
    private readonly prisma: PrismaService,
    private readonly assistant: ProfileAssistant,
    @Inject(REDIS) private readonly redis: Redis,
  ) {}

  async turn(userId: string, messages: AssistantMessageDto[]): Promise<ProfileAssistantReplyDto> {
    const student = await this.prisma.studentProfile.findUnique({ where: { userId }, select: { userId: true } });
    if (!student) {
      throw apiError(HttpStatus.FORBIDDEN, 'ASSISTANT_FOR_STUDENTS', 'The profile assistant is for students.');
    }
    if (!this.assistant.available) {
      throw apiError(HttpStatus.SERVICE_UNAVAILABLE, 'ASSISTANT_UNAVAILABLE', 'The assistant is not available. Fill in your profile yourself.');
    }
    if (messages.at(-1)?.role !== 'user') {
      throw apiError(HttpStatus.BAD_REQUEST, 'ASSISTANT_BAD_TURN', 'The last message must be yours.');
    }
    await this.countTurn(userId);

    const skills = await this.prisma.skill.findMany({ orderBy: { sortOrder: 'asc' } });
    let turn;
    try {
      turn = await this.assistant.turn(messages, skills.map((s) => s.name));
    } catch (e) {
      // Wrong key or wrong model name: a setup fault, worth an error in the log.
      if (e instanceof Anthropic.AuthenticationError || e instanceof Anthropic.NotFoundError) {
        this.logger.error(`Profile assistant is misconfigured: ${e.message}`);
      } else if (e instanceof Anthropic.RateLimitError || e instanceof Anthropic.APIConnectionError) {
        this.logger.warn(`Profile assistant is busy or unreachable: ${e.message}`);
      } else {
        this.logger.error(`Profile assistant failed: ${String(e)}`);
      }
      throw apiError(
        HttpStatus.SERVICE_UNAVAILABLE,
        'ASSISTANT_UNAVAILABLE',
        'The assistant could not answer. Try again in a moment, or fill in your profile yourself.',
      );
    }

    // The model's answer is a suggestion, never trusted: only listed skills pass, within the limits.
    const byName = new Map(skills.map((s) => [s.name.toLowerCase(), s]));
    const proposed = turn.proposal?.skills.map((name) => byName.get(name.trim().toLowerCase())).filter((s) => s !== undefined);
    return {
      reply: turn.reply.trim(),
      proposal: turn.proposal
        ? {
            skills: [...new Set(proposed)].slice(0, MAX_SKILLS).map(({ id, name }) => ({ id, name })),
            about: turn.proposal.about.trim().slice(0, STUDENT_ABOUT_MAX),
          }
        : null,
    };
  }

  /** Each turn costs money: a student gets 40 an hour. */
  private async countTurn(userId: string): Promise<void> {
    const key = `profile:assistant:${userId}`;
    const turns = await this.redis.incr(key);
    if (turns === 1) await this.redis.expire(key, 60 * 60);
    if (turns > ASSISTANT_TURNS_PER_HOUR) {
      throw apiError(HttpStatus.TOO_MANY_REQUESTS, 'ASSISTANT_LIMIT', 'You have used the assistant a lot this hour. Try again later, or fill in your profile yourself.', {
        retryAfterSeconds: Math.max(await this.redis.ttl(key), 1),
      });
    }
  }
}
