import 'package:gigconnect/api/generated/gig_connect_api.dart';
import 'package:gigconnect/core/api/api_failure.dart';
import 'package:gigconnect/core/media/photo_picker.dart';
import 'package:gigconnect/core/profile/profile_repository.dart';

const fakeSkills = [
  SkillDto(id: 's-barista', name: 'Barista'),
  SkillDto(id: 's-service', name: 'Customer service'),
  SkillDto(id: 's-canva', name: 'Canva'),
  SkillDto(id: 's-events', name: 'Event crew'),
];

ProfileDto fakeProfile({
  AccountType accountType = AccountType.localStudent,
  String fullName = 'Aisyah Rahman',
  bool fullNameLocked = false,
  String? photoUrl,
  String? universityName = "Taylor's University",
  List<SkillDto> skills = const [],
  String? about,
  String? businessName,
  String? addressName,
  bool assistantAvailable = true,
}) => ProfileDto(
  id: 'u1',
  fullName: fullName,
  fullNameLocked: fullNameLocked,
  email: 'aisyah@sd.taylors.edu.my',
  phone: '+60123456789',
  accountType: accountType,
  photoUrl: photoUrl,
  universityName: universityName,
  skills: skills,
  about: about,
  businessName: businessName,
  addressName: addressName,
  latitude: addressName == null ? null : 3.0757,
  longitude: addressName == null ? null : 101.5864,
  assistantAvailable: assistantAvailable,
);

/// A poster's profile: no university, no skills, no AI chat.
ProfileDto fakePosterProfile({String? businessName, String? addressName}) =>
    fakeProfile(
      accountType: businessName == null
          ? AccountType.individualPoster
          : AccountType.businessPoster,
      fullName: 'Farah Lim',
      universityName: null,
      businessName: businessName,
      addressName: addressName,
      assistantAvailable: false,
    );

typedef ProfileUpdate = ({
  String? fullName,
  String? phone,
  String? about,
  List<String>? skillIds,
  String? businessName,
  AddressDto? address,
});

/// Stands in for the profile API. [update] applies the change to [current].
class FakeProfileRepository implements ProfileRepository {
  FakeProfileRepository({ProfileDto? current})
    : current = current ?? fakeProfile();

  ProfileDto current;
  ProfileUpdate? lastUpdate;
  int photosSet = 0;

  /// The assistant's answers, in order. An [ApiFailure] entry makes that turn fail.
  final assistantReplies = <Object>[];
  final assistantRequests = <List<AssistantMessageDto>>[];

  @override
  Future<ProfileDto> profile() async => current;

  @override
  Future<List<SkillDto>> skills() async => fakeSkills;

  @override
  Future<ProfileDto> update({
    String? fullName,
    String? phone,
    String? about,
    List<String>? skillIds,
    String? businessName,
    AddressDto? address,
  }) async {
    lastUpdate = (
      fullName: fullName,
      phone: phone,
      about: about,
      skillIds: skillIds,
      businessName: businessName,
      address: address,
    );
    final business = businessName == null
        ? current.businessName
        : (businessName.isEmpty ? null : businessName);
    return current = fakeProfile(
      accountType: current.universityName != null
          ? current.accountType
          : (business == null
                ? AccountType.individualPoster
                : AccountType.businessPoster),
      fullName: fullName ?? current.fullName,
      fullNameLocked: current.fullNameLocked,
      photoUrl: current.photoUrl,
      universityName: current.universityName,
      skills: skillIds == null
          ? current.skills
          : [
              for (final skill in fakeSkills)
                if (skillIds.contains(skill.id)) skill,
            ],
      about: about == null ? current.about : (about.isEmpty ? null : about),
      businessName: business,
      addressName: address == null
          ? current.addressName
          : (address.name.isEmpty ? null : address.name),
      assistantAvailable: current.assistantAvailable,
    );
  }

  @override
  Future<ProfileDto> setPhoto(PickedPhoto photo) async {
    photosSet++;
    return current = _withPhoto('https://bucket.test/photo-$photosSet.jpg');
  }

  @override
  Future<ProfileDto> removePhoto() async => current = _withPhoto(null);

  @override
  Future<ProfileAssistantReplyDto> askAssistant(
    List<AssistantMessageDto> messages,
  ) async {
    assistantRequests.add(messages);
    final next = assistantReplies.removeAt(0);
    if (next is ApiFailure) throw next;
    return next as ProfileAssistantReplyDto;
  }

  ProfileDto _withPhoto(String? photoUrl) => fakeProfile(
    accountType: current.accountType,
    fullName: current.fullName,
    fullNameLocked: current.fullNameLocked,
    photoUrl: photoUrl,
    universityName: current.universityName,
    skills: current.skills,
    about: current.about,
    businessName: current.businessName,
    addressName: current.addressName,
    assistantAvailable: current.assistantAvailable,
  );
}
