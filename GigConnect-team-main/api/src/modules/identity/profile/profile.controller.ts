import { Body, Controller, Delete, Get, HttpCode, HttpStatus, Patch, Post, Put, UseGuards } from '@nestjs/common';
import { ApiBearerAuth, ApiCreatedResponse, ApiOkResponse, ApiTags } from '@nestjs/swagger';
import { AccessTokenGuard, CurrentUser, type AuthUser } from '../auth/access-token.guard.js';
import {
  CreatePhotoUploadDto,
  PhotoUploadDto,
  ProfileAssistantReplyDto,
  ProfileAssistantRequestDto,
  ProfileDto,
  SetPhotoDto,
  SkillDto,
  UpdateProfileDto,
} from './dto/profile.dto.js';
import { ProfileAssistantService } from './profile-assistant.service.js';
import { ProfileService } from './profile.service.js';

@ApiTags('profile')
@ApiBearerAuth()
@UseGuards(AccessTokenGuard)
@Controller()
export class ProfileController {
  constructor(
    private readonly profile: ProfileService,
    private readonly assistant: ProfileAssistantService,
  ) {}

  /** The fixed list students pick from (FR-06). */
  @Get('skills')
  @ApiOkResponse({ type: [SkillDto] })
  listSkills(): Promise<SkillDto[]> {
    return this.profile.listSkills();
  }

  /** Screens 17 and 29: the signed-in user's own profile. */
  @Get('profile')
  @ApiOkResponse({ type: ProfileDto })
  getProfile(@CurrentUser() user: AuthUser): Promise<ProfileDto> {
    return this.profile.get(user.id);
  }

  @Patch('profile')
  @ApiOkResponse({ type: ProfileDto })
  updateProfile(@CurrentUser() user: AuthUser, @Body() dto: UpdateProfileDto): Promise<ProfileDto> {
    return this.profile.update(user.id, dto);
  }

  /** Returns a pre-signed URL; the app PUTs the photo straight to the private bucket (ADR-08). */
  @Post('profile/photo/upload')
  @ApiCreatedResponse({ type: PhotoUploadDto })
  createPhotoUpload(@CurrentUser() user: AuthUser, @Body() dto: CreatePhotoUploadDto): Promise<PhotoUploadDto> {
    return this.profile.createPhotoUpload(user.id, dto);
  }

  /** Makes the uploaded image the profile photo. */
  @Put('profile/photo')
  @ApiOkResponse({ type: ProfileDto })
  setPhoto(@CurrentUser() user: AuthUser, @Body() dto: SetPhotoDto): Promise<ProfileDto> {
    return this.profile.setPhoto(user.id, dto.photoId);
  }

  @Delete('profile/photo')
  @ApiOkResponse({ type: ProfileDto })
  removePhoto(@CurrentUser() user: AuthUser): Promise<ProfileDto> {
    return this.profile.removePhoto(user.id);
  }

  /** One turn of the AI profile chat (students only). Nothing is saved by this call. */
  @Post('profile/assistant')
  @HttpCode(HttpStatus.OK)
  @ApiOkResponse({ type: ProfileAssistantReplyDto })
  askProfileAssistant(
    @CurrentUser() user: AuthUser,
    @Body() dto: ProfileAssistantRequestDto,
  ): Promise<ProfileAssistantReplyDto> {
    return this.assistant.turn(user.id, dto.messages);
  }
}
