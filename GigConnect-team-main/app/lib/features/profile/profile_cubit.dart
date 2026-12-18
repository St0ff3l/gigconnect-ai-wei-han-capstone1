import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../api/generated/gig_connect_api.dart';
import '../../core/api/api_failure.dart';
import '../../core/media/photo_picker.dart';
import '../../core/profile/profile_repository.dart';
import '../../core/verification/verification_repository.dart';

class ProfileState extends Equatable {
  const ProfileState({
    this.profile,
    this.verification,
    this.skills = const [],
    this.busy = false,
    this.failure,
  });

  /// Null until the first load.
  final ProfileDto? profile;
  final VerificationSummaryDto? verification;

  /// The fixed list; loaded for the edit screen.
  final List<SkillDto> skills;
  final bool busy;
  final ApiFailure? failure;

  bool get verified => verification?.verified ?? false;

  bool get ssmVerified =>
      verification?.items.any(
        (i) =>
            i.type == VerificationType.ssm &&
            i.status == VerificationItemStatus.approved,
      ) ??
      false;

  /// The subtitle of the Verification row.
  String get verificationLabel {
    final items = verification?.items.where((i) => i.isRequired) ?? const [];
    if (verified) return ssmVerified ? 'Verified · SSM verified' : 'Verified';
    if (items.any((i) => i.status == VerificationItemStatus.rejected)) {
      return 'Needs attention';
    }
    final open = items.any(
      (i) =>
          i.status == VerificationItemStatus.pending ||
          i.status == VerificationItemStatus.inReview,
    );
    return open ? 'Being checked' : 'Not verified yet';
  }

  ProfileState copyWith({
    ProfileDto? profile,
    VerificationSummaryDto? verification,
    List<SkillDto>? skills,
    bool? busy,
    ApiFailure? Function()? failure,
  }) => ProfileState(
    profile: profile ?? this.profile,
    verification: verification ?? this.verification,
    skills: skills ?? this.skills,
    busy: busy ?? this.busy,
    failure: failure != null ? failure() : this.failure,
  );

  @override
  List<Object?> get props => [
    profile,
    verification,
    skills,
    busy,
    failure?.code,
    failure?.message,
  ];
}

/// Screens 17 and 29, and the edit screen (FR-06).
class ProfileCubit extends Cubit<ProfileState> {
  ProfileCubit(this._profile, this._verification) : super(const ProfileState());

  final ProfileRepository _profile;
  final VerificationRepository _verification;

  /// [forEditing] also loads the skills list.
  Future<void> load({bool forEditing = false}) => _run(() async {
    final (profile, verification, skills) = await (
      _profile.profile(),
      _verification.summary(),
      forEditing ? _profile.skills() : Future.value(state.skills),
    ).wait;
    emit(
      state.copyWith(
        profile: profile,
        verification: verification,
        skills: skills,
      ),
    );
  });

  /// Returns true when saved.
  Future<bool> save({
    String? fullName,
    String? phone,
    String? about,
    List<String>? skillIds,
    String? businessName,
    AddressDto? address,
  }) => _run(() async {
    final profile = await _profile.update(
      fullName: fullName,
      phone: phone,
      about: about,
      skillIds: skillIds,
      businessName: businessName,
      address: address,
    );
    emit(state.copyWith(profile: profile));
  });

  Future<bool> setPhoto(PickedPhoto photo) => _run(() async {
    emit(state.copyWith(profile: await _profile.setPhoto(photo)));
  });

  Future<bool> removePhoto() => _run(() async {
    emit(state.copyWith(profile: await _profile.removePhoto()));
  });

  /// One request at a time; a failure stays in the state for the screen to show.
  Future<bool> _run(Future<void> Function() request) async {
    if (state.busy) return false;
    emit(state.copyWith(busy: true, failure: () => null));
    try {
      await request();
      if (!isClosed) emit(state.copyWith(busy: false));
      return true;
    } on ApiFailure catch (failure) {
      if (!isClosed) emit(state.copyWith(busy: false, failure: () => failure));
      return false;
    } on ParallelWaitError<Object?, Object?> catch (e) {
      // load() runs its requests together; report the first that failed.
      final errors = e.errors;
      final first = errors is (Object?, Object?, Object?)
          ? (errors.$1 ?? errors.$2 ?? errors.$3)
          : null;
      final failure = first is ApiFailure ? first : ApiFailure.from(first ?? e);
      if (!isClosed) emit(state.copyWith(busy: false, failure: () => failure));
      return false;
    }
  }
}
