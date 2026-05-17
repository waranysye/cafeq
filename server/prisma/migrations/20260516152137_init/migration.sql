/*
  Warnings:

  - A unique constraint covering the columns `[number]` on the table `CafeTable` will be added. If there are existing duplicate values, this will fail.
  - Added the required column `area` to the `CafeTable` table without a default value. This is not possible if the table is not empty.
  - Added the required column `subCategory` to the `Menu` table without a default value. This is not possible if the table is not empty.

*/
-- AlterTable
ALTER TABLE "CafeTable" ADD COLUMN     "area" TEXT NOT NULL;

-- AlterTable
ALTER TABLE "Menu" ADD COLUMN     "subCategory" TEXT NOT NULL;

-- CreateIndex
CREATE UNIQUE INDEX "CafeTable_number_key" ON "CafeTable"("number");
