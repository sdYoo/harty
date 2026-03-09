-- CreateTable
CREATE TABLE "WelfareBenefit" (
    "id" TEXT NOT NULL,
    "serviceId" TEXT NOT NULL,
    "serviceName" TEXT NOT NULL,
    "servicePurpose" TEXT NOT NULL,
    "supportType" TEXT NOT NULL,
    "targetGroup" TEXT NOT NULL,
    "selectionCriteria" TEXT NOT NULL,
    "supportContent" TEXT NOT NULL,
    "applyMethod" TEXT NOT NULL,
    "applyDeadline" TEXT,
    "applyUrl" TEXT,
    "contactInfo" TEXT NOT NULL,
    "governingOrg" TEXT NOT NULL,
    "departmentName" TEXT NOT NULL,
    "region" TEXT NOT NULL,
    "category" TEXT NOT NULL DEFAULT 'DISABILITY',
    "isActive" BOOLEAN NOT NULL DEFAULT true,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "WelfareBenefit_pkey" PRIMARY KEY ("id")
);

-- CreateIndex
CREATE UNIQUE INDEX "WelfareBenefit_serviceId_key" ON "WelfareBenefit"("serviceId");

-- CreateIndex
CREATE INDEX "WelfareBenefit_region_idx" ON "WelfareBenefit"("region");

-- CreateIndex
CREATE INDEX "WelfareBenefit_category_idx" ON "WelfareBenefit"("category");

-- CreateIndex
CREATE INDEX "WelfareBenefit_isActive_idx" ON "WelfareBenefit"("isActive");
