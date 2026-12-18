import 'package:dio/dio.dart';

import '../../api/generated/gig_connect_api.dart';
import '../api/api_failure.dart';
import '../media/photo_picker.dart';

/// Identity checks (FR-03, FR-04, FR-05). Every method throws [ApiFailure].
abstract interface class VerificationRepository {
  Future<VerificationSummaryDto> summary();

  /// Sends the photo to the private bucket and returns its document id.
  Future<String> upload(DocumentKind kind, PickedPhoto photo);

  Future<VerificationSummaryDto> submit({
    required String idDocumentId,
    required String selfieDocumentId,
  });

  Future<VerificationSummaryDto> submitSsm({
    required String ssmNumber,
    required String certificateDocumentId,
  });

  Future<VerificationSummaryDto> requestHumanReview(VerificationType type);

  /// What the University International Office sees behind its one-time link.
  Future<ComplianceRequestDto> lookUpCompliance(String token);

  Future<void> decideCompliance(String token, ComplianceDecision decision);
}

class ApiVerificationRepository implements VerificationRepository {
  ApiVerificationRepository(this._api, {Dio? bucket})
    : _bucket = bucket ?? Dio();

  final GigConnectApi _api;

  /// A plain client for the bucket: the pre-signed URL is the only credential, and the
  /// API's access token must not travel to another host.
  final Dio _bucket;

  @override
  Future<VerificationSummaryDto> summary() =>
      _call(() => _api.verification.getVerification());

  @override
  Future<String> upload(DocumentKind kind, PickedPhoto photo) =>
      _call(() async {
        final contentType = photo.contentType;
        if (contentType == null || !photo.isAccepted) {
          throw const ApiFailure(
            code: 'UNSUPPORTED_FILE_TYPE',
            message: 'Use a JPEG or PNG photo up to 10 MB.',
          );
        }
        final target = await _api.verification.createDocumentUpload(
          body: CreateDocumentUploadDto(
            kind: kind,
            contentType: DocumentContentType.fromJson(contentType),
            sizeBytes: photo.bytes.length,
            fileName: photo.name,
          ),
        );
        await _bucket.put<void>(
          target.uploadUrl,
          data: photo.bytes,
          options: Options(headers: target.headers),
        );
        return target.documentId;
      });

  @override
  Future<VerificationSummaryDto> submit({
    required String idDocumentId,
    required String selfieDocumentId,
  }) => _call(
    () => _api.verification.submitVerification(
      body: SubmitVerificationDto(
        idDocumentId: idDocumentId,
        selfieDocumentId: selfieDocumentId,
        biometricConsent: true,
      ),
    ),
  );

  @override
  Future<VerificationSummaryDto> submitSsm({
    required String ssmNumber,
    required String certificateDocumentId,
  }) => _call(
    () => _api.verification.submitSsm(
      body: SubmitSsmDto(
        ssmNumber: ssmNumber,
        certificateDocumentId: certificateDocumentId,
      ),
    ),
  );

  @override
  Future<VerificationSummaryDto> requestHumanReview(VerificationType type) =>
      _call(
        () => _api.verification.requestHumanReview(
          body: RequestHumanReviewDto(type: type),
        ),
      );

  @override
  Future<ComplianceRequestDto> lookUpCompliance(String token) => _call(
    () => _api.verification.lookUpCompliance(
      body: ComplianceTokenDto(token: token),
    ),
  );

  @override
  Future<void> decideCompliance(String token, ComplianceDecision decision) =>
      _call(
        () => _api.verification.decideCompliance(
          body: DecideComplianceDto(token: token, decision: decision),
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
