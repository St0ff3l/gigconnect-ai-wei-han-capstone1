import 'package:dio/dio.dart';

import '../../api/generated/gig_connect_api.dart';
import '../api/api_failure.dart';
import '../media/photo_picker.dart';

/// The user's own profile (FR-06). Every method throws [ApiFailure].
abstract interface class ProfileRepository {
  Future<ProfileDto> profile();

  /// The fixed list students pick from.
  Future<List<SkillDto>> skills();

  /// Changes only the fields given. An empty string clears [about] or [businessName];
  /// an [address] with an empty name clears the address.
  Future<ProfileDto> update({
    String? fullName,
    String? phone,
    String? about,
    List<String>? skillIds,
    String? businessName,
    AddressDto? address,
  });

  Future<ProfileDto> setPhoto(PickedPhoto photo);
  Future<ProfileDto> removePhoto();

  /// One turn of the AI profile chat. [messages] is the whole conversation so far.
  Future<ProfileAssistantReplyDto> askAssistant(
    List<AssistantMessageDto> messages,
  );
}

class ApiProfileRepository implements ProfileRepository {
  ApiProfileRepository(this._api, {Dio? bucket}) : _bucket = bucket ?? Dio();

  /// Profile photos: JPEG or PNG, up to 5 MB.
  static const maxPhotoBytes = 5 * 1024 * 1024;

  final GigConnectApi _api;

  /// A plain client for the bucket, so the API's access token never travels to it.
  final Dio _bucket;

  @override
  Future<ProfileDto> profile() => _call(() => _api.profile.getProfile());

  @override
  Future<List<SkillDto>> skills() => _call(() => _api.profile.listSkills());

  @override
  Future<ProfileDto> update({
    String? fullName,
    String? phone,
    String? about,
    List<String>? skillIds,
    String? businessName,
    AddressDto? address,
  }) => _call(
    () => _api.profile.updateProfile(
      body: UpdateProfileDto(
        fullName: fullName,
        phone: phone,
        about: about,
        skillIds: skillIds,
        businessName: businessName,
        address: address,
      ),
    ),
  );

  @override
  Future<ProfileDto> setPhoto(PickedPhoto photo) => _call(() async {
    final contentType = photo.contentType;
    if (contentType == null || photo.bytes.length > maxPhotoBytes) {
      throw const ApiFailure(
        code: 'UNSUPPORTED_FILE_TYPE',
        message: 'Use a JPEG or PNG photo up to 5 MB.',
      );
    }
    final target = await _api.profile.createPhotoUpload(
      body: CreatePhotoUploadDto(
        contentType: PhotoContentType.fromJson(contentType),
        sizeBytes: photo.bytes.length,
      ),
    );
    await _bucket.put<void>(
      target.uploadUrl,
      data: photo.bytes,
      options: Options(headers: target.headers),
    );
    return _api.profile.setPhoto(body: SetPhotoDto(photoId: target.photoId));
  });

  @override
  Future<ProfileDto> removePhoto() => _call(() => _api.profile.removePhoto());

  @override
  Future<ProfileAssistantReplyDto> askAssistant(
    List<AssistantMessageDto> messages,
  ) => _call(
    () => _api.profile.askProfileAssistant(
      body: ProfileAssistantRequestDto(messages: messages),
    ),
  );

  Future<T> _call<T>(Future<T> Function() request) async {
    try {
      return await request();
    } catch (e) {
      throw ApiFailure.from(e);
    }
  }
}
