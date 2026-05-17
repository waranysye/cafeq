import { Router } from "express";
import prisma from "../lib/prisma";
import { createNotificationInternal } from "../controllers/notification.controller";

const router = Router();

const getUserId = async (reqUserId?: any) => {
  if (reqUserId) {
    const parsedId = typeof reqUserId === 'string' ? parseInt(reqUserId) : Number(reqUserId);
    if (!isNaN(parsedId)) {
      const u = await prisma.user.findUnique({ where: { id: parsedId } });
      if (u) return u.id;
    }
  }
  let user = await prisma.user.findFirst({
    where: { role: "customer" }
  });
  if (!user) {
    user = await prisma.user.create({
      data: {
        name: "Test Customer",
        email: "customer@cafeq.com",
        password: "hashedpassword123",
        role: "customer"
      }
    });
  }
  return user.id;
};

// Create a booking
router.post("/", async (req, res) => {
  try {
    const { people, date, area, userId: reqUserId } = req.body;

    const bookingDate = new Date(date);
    const today = new Date();
    
    // Normalize times to midnight to do calendar day comparison
    const todayMidnight = new Date(today.getFullYear(), today.getMonth(), today.getDate());
    
    const minBookingDate = new Date(todayMidnight);
    minBookingDate.setDate(todayMidnight.getDate() + 1); // H-1 (Tomorrow)

    const maxBookingDate = new Date(todayMidnight);
    maxBookingDate.setDate(todayMidnight.getDate() + 7); // H-7

    const compareDate = new Date(bookingDate.getFullYear(), bookingDate.getMonth(), bookingDate.getDate());

    if (compareDate < minBookingDate || compareDate > maxBookingDate) {
      return res.status(400).json({
        success: false,
        message: "Reservasi hanya dapat dilakukan untuk H-1 hingga H-7 (besok sampai 7 hari ke depan). Untuk hari ini, silakan gunakan menu antrean (Queue)!"
      });
    }

    const userId = await getUserId(reqUserId);

    // Resolve branchId dynamically based on branch parameter
    let resolvedBranchId = null;
    const branchParam = req.body.branch || req.body.branchId;
    if (branchParam) {
      if (typeof branchParam === 'number' || !isNaN(Number(branchParam))) {
        resolvedBranchId = Number(branchParam);
      } else {
        const cleanedBranch = String(branchParam).replace(/cafeq/gi, "").trim();
        const searchWord = cleanedBranch.split(" ")[0]; // e.g. "Sudirman" or "Dago" or "Kemang"
        const bMatch = await prisma.branch.findFirst({
          where: {
            name: {
              contains: searchWord,
              mode: "insensitive"
            }
          }
        });
        if (bMatch) {
          resolvedBranchId = bMatch.id;
        }
      }
    }

    // Assign a table matching the area and branchId
    let table = await prisma.cafeTable.findFirst({
      where: {
        area: area || "Indoor",
        status: "available",
        capacity: { gte: people || 2 },
        branchId: resolvedBranchId || undefined
      }
    });

    if (!table) {
      table = await prisma.cafeTable.findFirst({
        where: {
          area: area || "Indoor",
          branchId: resolvedBranchId || undefined
        }
      });
    }

    if (!table) {
      // Seed table on the fly to prevent foreign key errors
      table = await prisma.cafeTable.create({
        data: {
          number: Math.floor(Math.random() * 900 + 100),
          capacity: people || 4,
          area: area || "Indoor",
          status: "available",
          branchId: resolvedBranchId
        }
      });
    }

    const booking = await prisma.reservation.create({
      data: {
        userId,
        tableId: table.id,
        people: people || 2,
        date: date ? new Date(date) : new Date(),
        status: "upcoming",
        branchId: resolvedBranchId
      },
      include: {
        cafeTable: true,
        user: true
      }
    });

    const userObj = await prisma.user.findUnique({ where: { id: userId } });
    const userName = userObj?.name || 'Customer';
    const bookingDateStr = new Date(booking.date).toLocaleDateString('en-US', { month: 'short', day: 'numeric', year: 'numeric' });
    const bookingTimeStr = new Date(booking.date).toLocaleTimeString('en-US', { hour: '2-digit', minute: '2-digit', hour12: false });

    await createNotificationInternal(
      userId,
      "Booking Confirmed",
      `Your reservation for ${bookingDateStr} at ${bookingTimeStr} is confirmed.`,
      "booking"
    );

    await createNotificationInternal(
      null, // Admin
      "New Table Reservation",
      `${userName} booked a table for ${bookingDateStr} at ${bookingTimeStr}.`,
      "booking"
    );

    return res.status(201).json({
      success: true,
      message: "Reservation created successfully",
      data: booking
    });
  } catch (err: any) {
    console.error(err);
    return res.status(500).json({ success: false, message: err.message });
  }
});

// Fetch all reservations
router.get("/", async (req, res) => {
  try {
    const { userId } = req.query;
    const filter: any = {};
    if (userId) {
      filter.userId = Number(userId);
    }

    const bookings = await prisma.reservation.findMany({
      where: filter,
      include: {
        user: true,
        cafeTable: true,
        orders: {
          include: {
            items: {
              include: {
                menu: true
              }
            }
          }
        }
      },
      orderBy: { id: "desc" }
    });
    return res.json({ success: true, data: bookings });
  } catch (err: any) {
    console.error(err);
    return res.status(500).json({ success: false, message: err.message });
  }
});

// Update status
router.put("/:id/status", async (req, res) => {
  try {
    const { id } = req.params;
    const { status, tableId } = req.body;

    const updateData: any = { status };
    if (tableId) {
      updateData.tableId = parseInt(tableId);
    }

    const updated = await prisma.reservation.update({
      where: { id: parseInt(id) },
      data: updateData
    });

    if (status === 'arrived') {
      const targetTableId = tableId ? parseInt(tableId) : updated.tableId;
      if (targetTableId) {
        await prisma.cafeTable.update({
          where: { id: targetTableId },
          data: { status: 'occupied' }
        });
      }

      await createNotificationInternal(
        updated.userId,
        "Welcome to CafeQ!",
        "You have successfully arrived at your reserved table. Enjoy your experience!",
        "booking"
      );
    }

    return res.json({ success: true, data: updated });
  } catch (err: any) {
    console.error(err);
    return res.status(500).json({ success: false, message: err.message });
  }
});

export default router;
