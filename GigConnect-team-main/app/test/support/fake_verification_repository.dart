import 'dart:typed_data';

import 'package:gigconnect/api/generated/gig_connect_api.dart';
import 'package:gigconnect/core/api/api_failure.dart';
import 'package:gigconnect/core/media/photo_picker.dart';
import 'package:gigconnect/core/verification/verification_repository.dart';

VerificationItemDto fakeItem(
  VerificationType type, {
  VerificationItemStatus status = VerificationItemStatus.notStarted,
  bool isRequired = true,
  int attemptsLeft = 3,
  String? reason,
  List<VerificationCheckDto> checks = const [],
  bool canRequestHumanReview = false,
  VerificationReviewer? waitingOn,
}) => VerificationItemDto(
  type: type,
  isRequired: isRequired,
  status: status,
  waitingOn: waitingOn,
  reason: reason,
  checks: checks,
  attemptsLeft: attemptsLeft,
  canRequestHumanReview: canRequestHumanReview,
);

VerificationSummaryDto fakeSummary(
  List<VerificationItemDto> items, {
  bool verified = false,
}) => VerificationSummaryDto(verified: verified, items: items);

/// A local student who has not started: the default of [FakeVerificationRepository].
VerificationSummaryDto notStartedStudent() => fakeSummary([
  fakeItem(VerificationType.studentId),
  fakeItem(VerificationType.identity),
]);

/// Stands in for the verification API. Each call answers with the matching `after…` summary.
class FakeVerificationRepository implements VerificationRepository {
  FakeVerificationRepository({VerificationSummaryDto? current})
    : current = current ?? notStartedStudent();

  VerificationSummaryDto current;
  VerificationSummaryDto? afterSubmit;
  VerificationSummaryDto? afterSsm;
  VerificationSummaryDto? afterHumanReview;
  ApiFailure? complianceFailure;

  final uploaded = <DocumentKind>[];
  ({String idDocumentId, String selfieDocumentId})? submitted;
  String? submittedSsmNumber;
  VerificationType? humanReviewFor;
  ComplianceDecision? complianceDecision;

  @override
  Future<VerificationSummaryDto> summary() async => current;

  @override
  Future<String> upload(DocumentKind kind, PickedPhoto photo) async {
    uploaded.add(kind);
    return 'doc-${kind.toJson()}';
  }

  @override
  Future<VerificationSummaryDto> submit({
    required String idDocumentId,
    required String selfieDocumentId,
  }) async {
    submitted = (
      idDocumentId: idDocumentId,
      selfieDocumentId: selfieDocumentId,
    );
    return current = afterSubmit ?? current;
  }

  @override
  Future<VerificationSummaryDto> submitSsm({
    required String ssmNumber,
    required String certificateDocumentId,
  }) async {
    submittedSsmNumber = ssmNumber;
    return current = afterSsm ?? current;
  }

  @override
  Future<VerificationSummaryDto> requestHumanReview(
    VerificationType type,
  ) async {
    humanReviewFor = type;
    return current = afterHumanReview ?? current;
  }

  @override
  Future<ComplianceRequestDto> lookUpCompliance(String token) async {
    if (complianceFailure != null) throw complianceFailure!;
    return ComplianceRequestDto(
      studentName: 'Wei Chen',
      studentEmail: 'wei@sd.taylors.edu.my',
      universityName: "Taylor's University",
      expiresAt: DateTime.utc(2026, 11, 30),
    );
  }

  @override
  Future<void> decideCompliance(
    String token,
    ComplianceDecision decision,
  ) async => complianceDecision = decision;
}

/// Returns a tiny JPEG without opening the camera or the library.
class FakePhotoPicker implements PhotoPicker {
  final sources = <PhotoSource>[];

  @override
  Future<PickedPhoto?> pick(PhotoSource source, {bool selfie = false}) async {
    sources.add(source);
    return PickedPhoto(
      bytes: Uint8List.fromList(const [0xFF, 0xD8, 0xFF, 0xE0, 0, 0x10]),
      name: selfie ? 'selfie.jpg' : 'card.jpg',
    );
  }
}
