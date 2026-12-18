-- CreateSchema
CREATE SCHEMA IF NOT EXISTS "jobs";

-- CreateEnum
CREATE TYPE "jobs"."JobType" AS ENUM ('SHORT_TERM', 'LONG_TERM');

-- CreateEnum
CREATE TYPE "jobs"."JobCategory" AS ENUM ('FOOD_AND_RETAIL', 'EVENTS', 'TUTORING', 'OTHER');

-- CreateEnum
CREATE TYPE "jobs"."JobStatus" AS ENUM ('DRAFT', 'OPEN', 'FILLED', 'IN_PROGRESS', 'COMPLETED', 'CANCELLED', 'EXPIRED', 'SUSPENDED');

-- AlterTable
ALTER TABLE "identity"."poster_profiles" ADD COLUMN     "address_name" TEXT,
ADD COLUMN     "latitude" DOUBLE PRECISION,
ADD COLUMN     "longitude" DOUBLE PRECISION;

-- CreateTable
CREATE TABLE "jobs"."jobs" (
    "id" UUID NOT NULL,
    "poster_id" UUID NOT NULL,
    "status" "jobs"."JobStatus" NOT NULL DEFAULT 'DRAFT',
    "type" "jobs"."JobType" NOT NULL DEFAULT 'SHORT_TERM',
    "title" TEXT NOT NULL,
    "category" "jobs"."JobCategory" NOT NULL,
    "description" TEXT NOT NULL,
    "starts_at" TIMESTAMPTZ(6) NOT NULL,
    "ends_at" TIMESTAMPTZ(6) NOT NULL,
    "location_name" TEXT NOT NULL,
    "latitude" DOUBLE PRECISION NOT NULL,
    "longitude" DOUBLE PRECISION NOT NULL,
    "spots_total" INTEGER NOT NULL,
    "pay_rate_sen" INTEGER NOT NULL,
    "paid_minutes" INTEGER NOT NULL,
    "requirements" TEXT[],
    "published_at" TIMESTAMPTZ(6),
    "cancelled_at" TIMESTAMPTZ(6),
    "created_at" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updated_at" TIMESTAMPTZ(6) NOT NULL,

    CONSTRAINT "jobs_pkey" PRIMARY KEY ("id")
);

-- CreateIndex
CREATE INDEX "jobs_poster_id_created_at_idx" ON "jobs"."jobs"("poster_id", "created_at");

-- CreateIndex
CREATE INDEX "jobs_status_starts_at_idx" ON "jobs"."jobs"("status", "starts_at");

-- AddForeignKey
ALTER TABLE "jobs"."jobs" ADD CONSTRAINT "jobs_poster_id_fkey" FOREIGN KEY ("poster_id") REFERENCES "identity"."users"("id") ON DELETE CASCADE ON UPDATE CASCADE;
