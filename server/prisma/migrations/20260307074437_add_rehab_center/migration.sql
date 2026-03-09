-- CreateTable
CREATE TABLE "RehabCenter" (
    "id" TEXT NOT NULL,
    "name" TEXT NOT NULL,
    "type" TEXT NOT NULL,
    "address" TEXT NOT NULL,
    "phone" TEXT,
    "latitude" DOUBLE PRECISION NOT NULL,
    "longitude" DOUBLE PRECISION NOT NULL,
    "region" TEXT NOT NULL,
    "specialties" TEXT[],
    "isActive" BOOLEAN NOT NULL DEFAULT true,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "RehabCenter_pkey" PRIMARY KEY ("id")
);

-- CreateIndex
CREATE INDEX "RehabCenter_region_idx" ON "RehabCenter"("region");

-- CreateIndex
CREATE INDEX "RehabCenter_type_idx" ON "RehabCenter"("type");
