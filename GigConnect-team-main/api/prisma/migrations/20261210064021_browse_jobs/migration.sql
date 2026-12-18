-- Browse jobs (FR-08, FR-09; browse-jobs minutes D2 of 20 Nov 2026).

-- The district of the poster's saved address, copied to a job posted from it.
ALTER TABLE "identity"."poster_profiles" ADD COLUMN "address_area" TEXT;

-- The district a student sees before acceptance.
ALTER TABLE "jobs"."jobs" ADD COLUMN "area" TEXT;

-- The approximate point. New jobs get it from the API (job-location.ts). Jobs that exist
-- already get one here, 200 to 500 m from the exact place in a random direction, so no job
-- is ever shown at its exact place.
ALTER TABLE "jobs"."jobs"
  ADD COLUMN "approx_latitude" DOUBLE PRECISION,
  ADD COLUMN "approx_longitude" DOUBLE PRECISION;

WITH offset_m AS (
  SELECT id, 200 + random() * 300 AS d, random() * 2 * pi() AS b FROM "jobs"."jobs"
)
UPDATE "jobs"."jobs" j
SET "approx_latitude" = j."latitude" + (o.d * cos(o.b)) / 111320.0,
    "approx_longitude" = j."longitude" + (o.d * sin(o.b)) / (111320.0 * cos(radians(j."latitude")))
FROM offset_m o
WHERE o.id = j.id;

ALTER TABLE "jobs"."jobs"
  ALTER COLUMN "approx_latitude" SET NOT NULL,
  ALTER COLUMN "approx_longitude" SET NOT NULL;

-- The PostGIS point the radius search uses (ADR-04, ADR-15). PostgreSQL keeps it in step
-- with the two columns above, so no code path can forget it.
ALTER TABLE "jobs"."jobs" ADD COLUMN "approx_location" geography(Point, 4326)
  GENERATED ALWAYS AS (ST_SetSRID(ST_MakePoint("approx_longitude", "approx_latitude"), 4326)::geography) STORED;

CREATE INDEX "jobs_open_approx_location_idx" ON "jobs"."jobs" USING GIST ("approx_location");
