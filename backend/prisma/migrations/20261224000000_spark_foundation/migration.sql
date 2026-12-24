-- CreateSchema
CREATE SCHEMA IF NOT EXISTS "public";

-- CreateTable
CREATE TABLE "users" (
    "id" TEXT NOT NULL,
    "name" TEXT NOT NULL,
    "email" TEXT NOT NULL,
    "password_hash" TEXT NOT NULL,
    "created_at" TIMESTAMPTZ(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "users_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "vehicles" (
    "id" TEXT NOT NULL,
    "user_id" TEXT NOT NULL,
    "name" TEXT NOT NULL,
    "type" TEXT NOT NULL,
    "plate" TEXT NOT NULL,
    "color" TEXT NOT NULL,
    "is_primary" BOOLEAN NOT NULL DEFAULT false,
    "archived_at" TIMESTAMPTZ(3),

    CONSTRAINT "vehicles_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "cities" (
    "id" TEXT NOT NULL,
    "name" TEXT NOT NULL,
    "latitude" DOUBLE PRECISION NOT NULL,
    "longitude" DOUBLE PRECISION NOT NULL,

    CONSTRAINT "cities_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "parking_places" (
    "id" TEXT NOT NULL,
    "city_id" TEXT NOT NULL,
    "name" TEXT NOT NULL,
    "category" TEXT NOT NULL DEFAULT 'mall',
    "latitude" DOUBLE PRECISION NOT NULL,
    "longitude" DOUBLE PRECISION NOT NULL,

    CONSTRAINT "parking_places_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "parking_sessions" (
    "id" TEXT NOT NULL,
    "user_id" TEXT NOT NULL,
    "vehicle_id" TEXT NOT NULL,
    "city_id" TEXT NOT NULL,
    "place_id" TEXT,
    "mode" TEXT NOT NULL,
    "category" TEXT,
    "place_name" TEXT,
    "environment" TEXT NOT NULL,
    "floor" TEXT,
    "zone" TEXT,
    "pillar" TEXT,
    "notes" TEXT,
    "latitude" DOUBLE PRECISION NOT NULL,
    "longitude" DOUBLE PRECISION NOT NULL,
    "location_source" TEXT NOT NULL,
    "tariff_type" TEXT NOT NULL,
    "flat_fee" INTEGER,
    "first_hour" INTEGER,
    "next_hour" INTEGER,
    "max_per_session" INTEGER,
    "reminder_at" TIMESTAMPTZ(3),
    "status" TEXT NOT NULL DEFAULT 'active',
    "started_at" TIMESTAMPTZ(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "completed_at" TIMESTAMPTZ(3),
    "final_estimated_cost" INTEGER,

    CONSTRAINT "parking_sessions_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "parking_photos" (
    "id" TEXT NOT NULL,
    "session_id" TEXT NOT NULL,
    "kind" TEXT NOT NULL,
    "storage_key" TEXT NOT NULL,
    "mime_type" TEXT NOT NULL,

    CONSTRAINT "parking_photos_pkey" PRIMARY KEY ("id")
);

-- CreateIndex
CREATE UNIQUE INDEX "users_email_key" ON "users"("email");

-- CreateIndex
CREATE UNIQUE INDEX "vehicles_user_id_plate_key" ON "vehicles"("user_id", "plate");

-- CreateIndex
CREATE UNIQUE INDEX "vehicles_id_user_id_key" ON "vehicles"("id", "user_id");

-- CreateIndex
CREATE UNIQUE INDEX "cities_name_key" ON "cities"("name");

-- CreateIndex
CREATE UNIQUE INDEX "parking_places_city_id_category_name_key" ON "parking_places"("city_id", "category", "name");

-- CreateIndex
CREATE UNIQUE INDEX "parking_places_id_city_id_key" ON "parking_places"("id", "city_id");

-- CreateIndex
CREATE INDEX "parking_sessions_user_id_status_completed_at_idx" ON "parking_sessions"("user_id", "status", "completed_at");

-- CreateIndex
CREATE UNIQUE INDEX "parking_photos_storage_key_key" ON "parking_photos"("storage_key");

-- CreateIndex
CREATE UNIQUE INDEX "parking_photos_session_id_kind_key" ON "parking_photos"("session_id", "kind");

-- AddForeignKey
ALTER TABLE "vehicles" ADD CONSTRAINT "vehicles_user_id_fkey" FOREIGN KEY ("user_id") REFERENCES "users"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "parking_places" ADD CONSTRAINT "parking_places_city_id_fkey" FOREIGN KEY ("city_id") REFERENCES "cities"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "parking_sessions" ADD CONSTRAINT "parking_sessions_user_id_fkey" FOREIGN KEY ("user_id") REFERENCES "users"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "parking_sessions" ADD CONSTRAINT "parking_sessions_vehicle_id_user_id_fkey" FOREIGN KEY ("vehicle_id", "user_id") REFERENCES "vehicles"("id", "user_id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "parking_sessions" ADD CONSTRAINT "parking_sessions_city_id_fkey" FOREIGN KEY ("city_id") REFERENCES "cities"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "parking_sessions" ADD CONSTRAINT "parking_sessions_place_id_city_id_fkey" FOREIGN KEY ("place_id", "city_id") REFERENCES "parking_places"("id", "city_id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "parking_photos" ADD CONSTRAINT "parking_photos_session_id_fkey" FOREIGN KEY ("session_id") REFERENCES "parking_sessions"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- Rules that must survive concurrent requests.
CREATE UNIQUE INDEX vehicles_primary_per_user ON vehicles(user_id)
  WHERE is_primary AND archived_at IS NULL;
CREATE UNIQUE INDEX sessions_one_active_per_vehicle ON parking_sessions(vehicle_id)
  WHERE status = 'active';
ALTER TABLE vehicles ADD CHECK (type IN ('car','motorcycle')),
  ADD CHECK (NOT is_primary OR archived_at IS NULL);
ALTER TABLE parking_photos ADD CHECK (kind IN ('vehicle','landmark'));
ALTER TABLE parking_sessions
  ADD CHECK (environment IN ('indoor','outdoor')),
  ADD CHECK (location_source IN ('gps','manual')),
  ADD CHECK (latitude BETWEEN -90 AND 90 AND longitude BETWEEN -180 AND 180),
  ADD CHECK ((mode = 'free' AND category IS NULL AND place_id IS NULL)
    OR (mode = 'structured' AND category IS NOT NULL AND (
      (category = 'mall' AND place_id IS NOT NULL)
      OR (category IN ('other','event') AND place_id IS NULL AND COALESCE(trim(place_name),'') <> '')
    ))),
  ADD CHECK ((status = 'active' AND completed_at IS NULL AND final_estimated_cost IS NULL)
    OR (status = 'completed' AND completed_at IS NOT NULL AND completed_at >= started_at
      AND final_estimated_cost IS NOT NULL AND final_estimated_cost >= 0 AND reminder_at IS NULL)),
  ADD CHECK (max_per_session IS NULL OR max_per_session >= 0),
  ADD CHECK ((tariff_type = 'free' AND flat_fee IS NULL AND first_hour IS NULL AND next_hour IS NULL AND max_per_session IS NULL)
    OR (tariff_type = 'flat' AND COALESCE(flat_fee,-1) >= 0 AND first_hour IS NULL AND next_hour IS NULL AND max_per_session IS NULL)
    OR (tariff_type = 'hourly' AND flat_fee IS NULL AND COALESCE(first_hour,-1) >= 0 AND COALESCE(next_hour,-1) >= 0));
