import { Router } from "express";
import prisma from "../lib/prisma";
import { createNotificationInternal } from "../controllers/notification.controller";

const router = Router();

// 1. Get all vouchers
router.get("/", async (req, res) => {
  try {
    const vouchers = await prisma.voucher.findMany({
      orderBy: { createdAt: "desc" }
    });
    return res.json({ success: true, data: vouchers });
  } catch (err: any) {
    console.error(err);
    return res.status(500).json({ success: false, message: err.message });
  }
});

// 2. Create a voucher
router.post("/", async (req, res) => {
  try {
    const { code, discount, maxUsesPerUser, description } = req.body;

    if (!code || !discount) {
      return res.status(400).json({ success: false, message: "Code and discount are required" });
    }

    const uppercaseCode = String(code).toUpperCase().trim();

    // Check if code already exists
    const existing = await prisma.voucher.findUnique({
      where: { code: uppercaseCode }
    });

    if (existing) {
      return res.status(400).json({ success: false, message: "Voucher code already exists" });
    }

    const newVoucher = await prisma.voucher.create({
      data: {
        code: uppercaseCode,
        discount: Number(discount),
        maxUsesPerUser: maxUsesPerUser ? Number(maxUsesPerUser) : 1,
        description: description || null,
        active: true
      }
    });

    // Notify all registered customer users
    try {
      const customers = await prisma.user.findMany({ where: { role: 'customer' } });
      for (const customer of customers) {
        await createNotificationInternal(
          customer.id,
          "New Voucher Added!",
          `Admin just added a new voucher code ${newVoucher.code}! Discount value: Rp ${newVoucher.discount.toLocaleString('id-ID')}. Claim it now!`,
          "voucher"
        );
      }
    } catch (notifErr) {
      console.error("Failed to broadcast voucher notification", notifErr);
    }

    return res.status(201).json({ success: true, data: newVoucher });
  } catch (err: any) {
    console.error(err);
    return res.status(500).json({ success: false, message: err.message });
  }
});

// 3. Claim / validate a voucher for a user (by email)
router.post("/claim", async (req, res) => {
  try {
    const { email, code } = req.body;

    if (!email || !code) {
      return res.status(400).json({ success: false, message: "Email and voucher code are required" });
    }

    const uppercaseCode = String(code).toUpperCase().trim();

    // Find the user by email
    const user = await prisma.user.findUnique({
      where: { email: String(email).trim() }
    });

    if (!user) {
      return res.status(404).json({ success: false, message: "User email not found in CafeQ database" });
    }

    // Find the voucher
    const voucher = await prisma.voucher.findUnique({
      where: { code: uppercaseCode }
    });

    if (!voucher || !voucher.active) {
      return res.status(404).json({ success: false, message: "Invalid or inactive voucher code" });
    }

    // Count how many times this user has used this specific voucher
    const usageCount = await prisma.voucherUsage.count({
      where: {
        voucherId: voucher.id,
        userId: user.id
      }
    });

    if (usageCount >= voucher.maxUsesPerUser) {
      return res.status(400).json({
        success: false,
        message: `This voucher code has already been used ${usageCount} time(s) (Limit: ${voucher.maxUsesPerUser} use(s) per email).`
      });
    }

    return res.json({
      success: true,
      message: "Voucher successfully claimed!",
      data: {
        id: voucher.id,
        code: voucher.code,
        discount: voucher.discount,
        maxUsesPerUser: voucher.maxUsesPerUser,
        description: voucher.description,
        remainingUses: voucher.maxUsesPerUser - usageCount
      }
    });
  } catch (err: any) {
    console.error(err);
    return res.status(500).json({ success: false, message: err.message });
  }
});

// 4. Delete / disable a voucher
router.delete("/:id", async (req, res) => {
  try {
    const { id } = req.params;
    
    // Check if there are usages. If so, set active: false instead of deletion to prevent FK errors
    const usages = await prisma.voucherUsage.findFirst({
      where: { voucherId: Number(id) }
    });

    if (usages) {
      await prisma.voucher.update({
        where: { id: Number(id) },
        data: { active: false }
      });
      return res.json({ success: true, message: "Voucher deactivated (contains usage history)" });
    } else {
      await prisma.voucher.delete({
        where: { id: Number(id) }
      });
      return res.json({ success: true, message: "Voucher deleted successfully" });
    }
  } catch (err: any) {
    console.error(err);
    return res.status(500).json({ success: false, message: err.message });
  }
});

export default router;
