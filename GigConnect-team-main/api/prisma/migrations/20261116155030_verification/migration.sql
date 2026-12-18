-- CreateSchema
CREATE SCHEMA IF NOT EXISTS "platform";

-- CreateSchema
CREATE SCHEMA IF NOT EXISTS "verification";

-- CreateEnum
CREATE TYPE "platform"."AuditActor" AS ENUM ('USER', 'ADMIN', 'PROVIDER', 'UNIVERSITY', 'SYSTEM');

-- CreateEnum
CREATE TYPE "verification"."VerificationType" AS ENUM ('STUDENT_ID', 'IDENTITY', 'SSM', 'INTL_COMPLIANCE');

-- CreateEnum
CREATE TYPE "verification"."VerificationStatus" AS ENUM ('PENDING', 'IN_REVIEW', 'APPROVED', 'REJECTED', 'EXPIRED');

-- CreateEnum
CREATE TYPE "verification"."VerificationReviewer" AS ENUM ('PROVIDER', 'UNIVERSITY', 'ADMIN');

-- CreateEnum
CREATE TYPE "verification"."DocumentKind" AS ENUM ('STUDENT_ID_CARD', 'ID_CARD', 'SELFIE', 'SSM_CERTIFICATE');

-- AlterEnum
ALTER TYPE "identity"."ConsentPurpose" ADD VALUE 'BIOMETRIC_VERIFICATION';

-- AlterTable
ALTER TABLE "identity"."universities" ADD COLUMN     "international_office_email" TEXT;

-- CreateTable
CREATE TABLE "platform"."audit_logs" (
    "id" UUID NOT NULL,
    "actor_type" "platform"."AuditActor" NOT NULL,
    "actor_id" UUID,
    "action" TEXT NOT NULL,
    "target_type" TEXT NOT NULL,
    "target_id" UUID NOT NULL,
    "reason" TEXT,
    "data" JSONB,
    "created_at" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "audit_logs_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "verification"."verification_cases" (
    "id" UUID NOT NULL,
    "user_id" UUID NOT NULL,
    "type" "verification"."VerificationType" NOT NULL,
    "status" "verification"."VerificationStatus" NOT NULL DEFAULT 'PENDING',
    "attempt" INTEGER NOT NULL,
    "waiting_on" "verification"."VerificationReviewer",
    "provider" TEXT,
    "provider_reference" TEXT,
    "checks" JSONB,
    "reason" TEXT,
    "ssm_number" TEXT,
    "human_review_requested_at" TIMESTAMPTZ(6),
    "link_token_hash" TEXT,
    "link_expires_at" TIMESTAMPTZ(6),
    "decided_at" TIMESTAMPTZ(6),
    "valid_until" TIMESTAMPTZ(6),
    "created_at" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updated_at" TIMESTAMPTZ(6) NOT NULL,

    CONSTRAINT "verification_cases_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "verification"."documents" (
    "id" UUID NOT NULL,
    "user_id" UUID NOT NULL,
    "kind" "verification"."DocumentKind" NOT NULL,
    "storage_key" TEXT NOT NULL,
    "content_type" TEXT NOT NULL,
    "size_bytes" INTEGER NOT NULL,
    "original_name" TEXT,
    "sha256" TEXT,
    "delete_after" TIMESTAMPTZ(6),
    "deleted_at" TIMESTAMPTZ(6),
    "created_at" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "documents_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "verification"."verification_case_documents" (
    "case_id" UUID NOT NULL,
    "document_id" UUID NOT NULL,

    CONSTRAINT "verification_case_documents_pkey" PRIMARY KEY ("case_id","document_id")
);

-- CreateIndex
CREATE INDEX "audit_logs_target_type_target_id_idx" ON "platform"."audit_logs"("target_type", "target_id");

-- CreateIndex
CREATE UNIQUE INDEX "verification_cases_link_token_hash_key" ON "verification"."verification_cases"("link_token_hash");

-- CreateIndex
CREATE INDEX "verification_cases_status_waiting_on_idx" ON "verification"."verification_cases"("status", "waiting_on");

-- CreateIndex
CREATE UNIQUE INDEX "verification_cases_user_id_type_attempt_key" ON "verification"."verification_cases"("user_id", "type", "attempt");

-- CreateIndex
CREATE UNIQUE INDEX "documents_storage_key_key" ON "verification"."documents"("storage_key");

-- CreateIndex
CREATE INDEX "documents_user_id_idx" ON "verification"."documents"("user_id");

-- CreateIndex
CREATE INDEX "documents_delete_after_idx" ON "verification"."documents"("delete_after");

-- AddForeignKey
ALTER TABLE "verification"."verification_cases" ADD CONSTRAINT "verification_cases_user_id_fkey" FOREIGN KEY ("user_id") REFERENCES "identity"."users"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "verification"."documents" ADD CONSTRAINT "documents_user_id_fkey" FOREIGN KEY ("user_id") REFERENCES "identity"."users"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "verification"."verification_case_documents" ADD CONSTRAINT "verification_case_documents_case_id_fkey" FOREIGN KEY ("case_id") REFERENCES "verification"."verification_cases"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "verification"."verification_case_documents" ADD CONSTRAINT "verification_case_documents_document_id_fkey" FOREIGN KEY ("document_id") REFERENCES "verification"."documents"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- audit_logs is append-only (NFR-12): rows can be added, never changed or removed.
CREATE FUNCTION "platform"."audit_logs_append_only"() RETURNS trigger AS $$
BEGIN
  RAISE EXCEPTION 'audit_logs is append-only';
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER "audit_logs_no_update_or_delete"
  BEFORE UPDATE OR DELETE ON "platform"."audit_logs"
  FOR EACH ROW EXECUTE FUNCTION "platform"."audit_logs_append_only"();

CREATE TRIGGER "audit_logs_no_truncate"
  BEFORE TRUNCATE ON "platform"."audit_logs"
  FOR EACH STATEMENT EXECUTE FUNCTION "platform"."audit_logs_append_only"();
