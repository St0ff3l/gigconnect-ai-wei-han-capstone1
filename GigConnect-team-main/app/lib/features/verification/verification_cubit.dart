import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../api/generated/gig_connect_api.dart';
import '../../core/api/api_failure.dart';
import '../../core/media/photo_picker.dart';
import '../../core/verification/verification_repository.dart';

/// A photo row on the verification screens.
class UploadSlot extends Equatable {
  const UploadSlot({this.documentId, this.uploading = false});

  /// Set once the photo is in the bucket.
  final String? documentId;
  final bool uploading;

  @override
  List<Object?> get props => [documentId, uploading];
}

class VerificationState extends Equatable {
  const VerificationState({
    this.summary,
    this.uploads = const {},
    this.busy = false,
    this.failure,
    this.retrying = false,
  });

  /// Null until the first load.
  final VerificationSummaryDto? summary;
  final Map<DocumentKindValue, UploadSlot> uploads;
  final bool busy;
  final ApiFailure? failure;

  /// True after "Retake photos" on the result screen (screen 31).
  final bool retrying;

  VerificationItemDto? item(VerificationType type) {
    for (final i in summary?.items ?? const <VerificationItemDto>[]) {
      if (i.type == type) return i;
    }
    return null;
  }

  /// The checks made from the ID photo and the selfie.
  List<VerificationItemDto> get photoChecks => [
    ?item(VerificationType.studentId),
    ?item(VerificationType.identity),
  ];

  String? documentId(DocumentKindValue kind) => uploads[kind]?.documentId;

  VerificationState copyWith({
    VerificationSummaryDto? summary,
    Map<DocumentKindValue, UploadSlot>? uploads,
    bool? busy,
    ApiFailure? Function()? failure,
    bool? retrying,
  }) => VerificationState(
    summary: summary ?? this.summary,
    uploads: uploads ?? this.uploads,
    busy: busy ?? this.busy,
    failure: failure != null ? failure() : this.failure,
    retrying: retrying ?? this.retrying,
  );

  @override
  List<Object?> get props => [
    summary,
    uploads,
    busy,
    failure?.code,
    failure?.message,
    retrying,
  ];
}

extension VerificationItemStatusX on VerificationItemDto {
  bool get isApproved => status == VerificationItemStatus.approved;
  bool get isRejected => status == VerificationItemStatus.rejected;

  /// With the provider, the university or an Admin.
  bool get isOpen =>
      status == VerificationItemStatus.pending ||
      status == VerificationItemStatus.inReview;

  /// Not started, rejected with tries left, or expired: the user can send photos.
  bool get canSubmit => !isApproved && !isOpen && attemptsLeft > 0;
}

/// Screens 04, 05, 19 and 31 (FR-03, FR-04, FR-05).
class VerificationCubit extends Cubit<VerificationState> {
  VerificationCubit(this._repository, this._picker)
    : super(const VerificationState());

  final VerificationRepository _repository;
  final PhotoPicker _picker;

  Future<void> load() => _run(() async {
    emit(state.copyWith(summary: await _repository.summary()));
  });

  /// Picks a photo and sends it to the bucket straight away, so the row can say "Uploaded".
  Future<void> pick(DocumentKindValue kind, PhotoSource source) async {
    final photo = await _picker.pick(
      source,
      selfie: kind == DocumentKindValue.selfie,
    );
    if (photo == null || isClosed) return;
    _setUpload(kind, const UploadSlot(uploading: true));
    emit(state.copyWith(failure: () => null));
    try {
      final id = await _repository.upload(DocumentKindKnown(kind), photo);
      _setUpload(kind, UploadSlot(documentId: id));
    } on ApiFailure catch (failure) {
      _setUpload(kind, null);
      emit(state.copyWith(failure: () => failure));
    }
  }

  /// "Retake photos" on the result screen.
  void retry() => emit(state.copyWith(retrying: true, failure: () => null));

  /// "Submit for verification": the ID photo and the selfie.
  Future<void> submit({required bool student}) => _run(() async {
    final idKind = student
        ? DocumentKindValue.studentIdCard
        : DocumentKindValue.idCard;
    final idDocument = state.documentId(idKind);
    final selfie = state.documentId(DocumentKindValue.selfie);
    if (idDocument == null || selfie == null) {
      throw ApiFailure(
        code: 'PHOTOS_MISSING',
        message: student
            ? 'Add your student ID card and a selfie.'
            : 'Add your ID card and a selfie.',
      );
    }
    final summary = await _repository.submit(
      idDocumentId: idDocument,
      selfieDocumentId: selfie,
    );
    final uploads = {...state.uploads}
      ..remove(idKind)
      ..remove(DocumentKindValue.selfie);
    emit(state.copyWith(summary: summary, uploads: uploads, retrying: false));
  });

  /// The optional SSM number and certificate of a business poster, on their own screen.
  Future<void> submitSsm(String ssmNumber) => _run(() async {
    final certificate = state.documentId(DocumentKindValue.ssmCertificate);
    if (ssmNumber.isEmpty || certificate == null) {
      throw const ApiFailure(
        code: 'SSM_INCOMPLETE',
        message: 'For the SSM badge, add both the SSM number and a photo of the certificate.',
      );
    }
    final summary = await _repository.submitSsm(
      ssmNumber: ssmNumber,
      certificateDocumentId: certificate,
    );
    final uploads = {...state.uploads}
      ..remove(DocumentKindValue.ssmCertificate);
    emit(state.copyWith(summary: summary, uploads: uploads));
  });

  Future<void> requestHumanReview(VerificationType type) => _run(() async {
    emit(state.copyWith(summary: await _repository.requestHumanReview(type)));
  });

  void _setUpload(DocumentKindValue kind, UploadSlot? slot) {
    if (isClosed) return;
    final uploads = {...state.uploads};
    slot == null ? uploads.remove(kind) : uploads[kind] = slot;
    emit(state.copyWith(uploads: uploads));
  }

  /// One request at a time; a failure stays in the state for the screen to show.
  Future<void> _run(Future<void> Function() request) async {
    if (state.busy) return;
    emit(state.copyWith(busy: true, failure: () => null));
    try {
      await request();
      if (!isClosed) emit(state.copyWith(busy: false));
    } on ApiFailure catch (failure) {
      if (!isClosed) emit(state.copyWith(busy: false, failure: () => failure));
    }
  }
}
