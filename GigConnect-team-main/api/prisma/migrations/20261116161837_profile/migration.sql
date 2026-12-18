-- AlterTable
ALTER TABLE "identity"."poster_profiles" ADD COLUMN     "about" TEXT;

-- AlterTable
ALTER TABLE "identity"."student_profiles" ADD COLUMN     "about" TEXT;

-- AlterTable
ALTER TABLE "identity"."users" ADD COLUMN     "full_name_locked_at" TIMESTAMPTZ(6),
ADD COLUMN     "photo_key" TEXT;

-- CreateTable
CREATE TABLE "identity"."skills" (
    "id" UUID NOT NULL,
    "name" TEXT NOT NULL,
    "sort_order" INTEGER NOT NULL,

    CONSTRAINT "skills_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "identity"."student_skills" (
    "student_id" UUID NOT NULL,
    "skill_id" UUID NOT NULL,

    CONSTRAINT "student_skills_pkey" PRIMARY KEY ("student_id","skill_id")
);

-- CreateIndex
CREATE UNIQUE INDEX "skills_name_key" ON "identity"."skills"("name");

-- AddForeignKey
ALTER TABLE "identity"."student_skills" ADD CONSTRAINT "student_skills_student_id_fkey" FOREIGN KEY ("student_id") REFERENCES "identity"."student_profiles"("user_id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "identity"."student_skills" ADD CONSTRAINT "student_skills_skill_id_fkey" FOREIGN KEY ("skill_id") REFERENCES "identity"."skills"("id") ON DELETE CASCADE ON UPDATE CASCADE;
