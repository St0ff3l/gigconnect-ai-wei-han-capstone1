import { HttpStatus, Inject, Injectable } from '@nestjs/common';
import { StorageDisk, StorageFileNotFoundError, detectContentType } from '@nestjs/storage';
import { randomUUID } from 'node:crypto';
import { Redis } from 'ioredis';
import { Prisma } from '../../../generated/prisma/client.js';
import { AccountType } from '../../../generated/prisma/enums.js';
import { apiError } from '../../../platform/http/api-error.js';
import { isInMalaysia } from '../../../platform/maps/maps-provider.js';
import { PrismaService } from '../../../platform/prisma/prisma.service.js';
import { REDIS } from '../../../platform/redis/redis.module.js';
import { ProfileAssistant } from './assistant/profile-assistant.js';
import type { CreatePhotoUploadDto, PhotoUploadDto, ProfileDto, SkillDto, UpdateProfileDto } from './dto/profile.dto.js';
import { PHOTO_CONTENT_TYPES, PHOTO_UPLOADS_PER_DAY, SIGNED_URL_TTL, STUDENT_ABOUT_MAX } from './profile.constants.js';

const EXTENSIONS: Record<string, string> = { 'image/jpeg': '.jpg', 'image/png': '.png' };

const profileInclude = {
  studentProfile: { include: { university: true, skills: { include: { skill: true } } } },
  posterProfile: true,
} satisfies Prisma.UserInclude;

type UserWithProfile = Prisma.UserGetPayload<{ include: typeof profileInclude }>;

/** FR-06: the user's own profile (skills, photo, "About", business details). */
@Injectable()
export class ProfileService {
  constructor(
    private readonly prisma: PrismaService,
    private readonly disk: StorageDisk,
    private readonly assistant: ProfileAssistant,
    @Inject(REDIS) private readonly redis: Redis,
  ) {}

  listSkills(): Promise<SkillDto[]> {
    return this.prisma.skill.findMany({ select: { id: true, name: true }, orderBy: { sortOrder: 'asc' } });
  }

  async get(userId: string): Promise<ProfileDto> {
    return this.toDto(await this.load(userId));
  }

  async update(userId: string, dto: UpdateProfileDto): Promise<ProfileDto> {
    const user = await this.load(userId);
    const student = user.studentProfile !== null;
    const about = dto.about === undefined ? undefined : dto.about || null;

    if (dto.fullName !== undefined && dto.fullName !== user.fullName && user.fullNameLockedAt) {
      throw apiError(
        HttpStatus.CONFLICT,
        'NAME_LOCKED',
        'Your name was checked against your ID, so it can no longer be changed.',
      );
    }
    if (student ? dto.businessName !== undefined || dto.address !== undefined : dto.skillIds !== undefined) {
      throw apiError(HttpStatus.BAD_REQUEST, 'FIELD_NOT_FOR_ACCOUNT', 'That detail does not belong to this kind of account.');
    }
    if (student && about && about.length > STUDENT_ABOUT_MAX) {
      throw apiError(HttpStatus.BAD_REQUEST, 'ABOUT_TOO_LONG', `Keep "About me" to ${STUDENT_ABOUT_MAX} characters.`);
    }
    if (dto.skillIds?.length) {
      const known = await this.prisma.skill.count({ where: { id: { in: dto.skillIds } } });
      if (known !== dto.skillIds.length) {
        throw apiError(HttpStatus.BAD_REQUEST, 'UNKNOWN_SKILL', 'Choose skills from the list.');
      }
    }

    if (dto.address?.name && !isInMalaysia(dto.address.latitude, dto.address.longitude)) {
      throw apiError(HttpStatus.BAD_REQUEST, 'LOCATION_OUTSIDE_MALAYSIA', 'Choose an address in Malaysia.');
    }
    const businessName = dto.businessName === undefined ? undefined : dto.businessName || null;
    const address = dto.address && {
      addressName: dto.address.name || null,
      addressArea: dto.address.name ? dto.address.area || null : null,
      latitude: dto.address.name ? dto.address.latitude : null,
      longitude: dto.address.name ? dto.address.longitude : null,
    };
    await this.prisma.user.update({
      where: { id: userId },
      data: {
        fullName: dto.fullName,
        phone: dto.phone,
        // A business name makes the account a business poster, as at sign-up (FR-01).
        ...(businessName !== undefined && {
          accountType: businessName ? AccountType.BUSINESS_POSTER : AccountType.INDIVIDUAL_POSTER,
        }),
        ...(student
          ? {
              studentProfile: {
                update: {
                  about,
                  ...(dto.skillIds && {
                    skills: { deleteMany: {}, create: dto.skillIds.map((skillId) => ({ skillId })) },
                  }),
                },
              },
            }
          : { posterProfile: { update: { about, businessName, ...address } } }),
      },
    });
    return this.get(userId);
  }

  /** Step 1 of a new photo: a pre-signed URL the app PUTs the image to (ADR-08). */
  async createPhotoUpload(userId: string, dto: CreatePhotoUploadDto): Promise<PhotoUploadDto> {
    // An upload that is never confirmed stays in the bucket until the next setPhoto, so links are capped.
    const key = `profile:photo-uploads:${userId}`;
    const uploads = await this.redis.incr(key);
    if (uploads === 1) await this.redis.expire(key, 24 * 60 * 60);
    if (uploads > PHOTO_UPLOADS_PER_DAY) {
      throw apiError(HttpStatus.TOO_MANY_REQUESTS, 'TOO_MANY_UPLOADS', 'Too many photo uploads today. Try again tomorrow.');
    }
    const photoId = randomUUID();
    const signed = await this.disk.signedUpload(this.photoKey(userId, photoId, dto.contentType), {
      contentType: dto.contentType,
      contentLength: dto.sizeBytes,
      expiresIn: SIGNED_URL_TTL,
    });
    // HTTP clients set Content-Length themselves, and browsers refuse to let a page set it.
    const { 'content-length': _length, ...headers } = signed.headers;
    return { photoId, uploadUrl: signed.url, headers, expiresAt: signed.expiresAt.toISOString() };
  }

  /** Step 2: checks the uploaded file really is an image, then makes it the profile photo. */
  async setPhoto(userId: string, photoId: string): Promise<ProfileDto> {
    let key: string | undefined;
    for (const contentType of PHOTO_CONTENT_TYPES) {
      const candidate = this.photoKey(userId, photoId, contentType);
      const bytes = await this.disk.getBuffer(candidate).catch((e: unknown) => {
        if (e instanceof StorageFileNotFoundError) return null;
        throw e;
      });
      if (!bytes) continue;
      // The declared type is the client's claim; the first bytes show what the file is.
      if (detectContentType(bytes.subarray(0, 16)) !== contentType) {
        await this.disk.delete(candidate);
        throw apiError(HttpStatus.BAD_REQUEST, 'PHOTO_UNREADABLE', 'That file is not a JPEG or PNG photo. Choose another.');
      }
      key = candidate;
    }
    if (!key) {
      throw apiError(HttpStatus.BAD_REQUEST, 'PHOTO_NOT_UPLOADED', 'The photo did not finish uploading. Try again.');
    }
    await this.prisma.user.update({ where: { id: userId }, data: { photoKey: key } });
    await this.deletePhotosExcept(userId, key);
    return this.get(userId);
  }

  async removePhoto(userId: string): Promise<ProfileDto> {
    await this.prisma.user.update({ where: { id: userId }, data: { photoKey: null } });
    await this.deletePhotosExcept(userId, null);
    return this.get(userId);
  }

  private photoKey(userId: string, photoId: string, contentType: string): string {
    return `profiles/${userId}/${photoId}${EXTENSIONS[contentType]}`;
  }

  /** Removes the previous photo and any upload that was never confirmed. */
  private async deletePhotosExcept(userId: string, keep: string | null): Promise<void> {
    const stale: string[] = [];
    for await (const entry of this.disk.listAll({ prefix: `profiles/${userId}/` })) {
      if (entry.key !== keep) stale.push(entry.key);
    }
    if (stale.length > 0) await this.disk.delete(stale);
  }

  private load(userId: string): Promise<UserWithProfile> {
    return this.prisma.user.findUniqueOrThrow({ where: { id: userId }, include: profileInclude });
  }

  private async toDto(user: UserWithProfile): Promise<ProfileDto> {
    const student = user.studentProfile;
    return {
      id: user.id,
      fullName: user.fullName,
      fullNameLocked: user.fullNameLockedAt !== null,
      email: user.email,
      phone: user.phone,
      accountType: user.accountType,
      photoUrl: user.photoKey
        ? await this.disk.signedUrl(user.photoKey, { expiresIn: SIGNED_URL_TTL, disposition: 'inline' })
        : null,
      universityName: student?.university.name ?? null,
      skills: (student?.skills ?? [])
        .map(({ skill }) => skill)
        .sort((a, b) => a.sortOrder - b.sortOrder)
        .map(({ id, name }) => ({ id, name })),
      about: student?.about ?? user.posterProfile?.about ?? null,
      businessName: user.posterProfile?.businessName ?? null,
      addressName: user.posterProfile?.addressName ?? null,
      addressArea: user.posterProfile?.addressArea ?? null,
      latitude: user.posterProfile?.latitude ?? null,
      longitude: user.posterProfile?.longitude ?? null,
      // The chat is for students (leader decision D9, 16 Nov 2026).
      assistantAvailable: student !== null && this.assistant.available,
    };
  }
}
