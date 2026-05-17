import { Router } from 'express';
import prisma from '../lib/prisma';
import authRoutes from './auth.routes';

const router = Router();

router.use('/auth', authRoutes);

router.get('/current-activity', async (req, res) => {
  try {
    const { userId: reqUserId } = req.query;
    if (!reqUserId) {
      return res.status(400).json({ success: false, message: "userId is required" });
    }
    const userId = Number(reqUserId);

    // 1. Fetch latest active queue (status waiting or ready)
    const activeQueue = await prisma.queue.findFirst({
      where: {
        userId,
        status: { in: ["waiting", "ready"] }
      },
      orderBy: { id: "desc" },
      include: { branch: true, cafeTable: true }
    });

    // Rich queue formatting
    let queueData = null;
    if (activeQueue) {
      // Find ahead count
      const aheadCount = await prisma.queue.count({
        where: {
          branchId: activeQueue.branchId,
          area: activeQueue.area,
          status: "waiting",
          id: { lt: activeQueue.id }
        }
      });

      // Find current serving
      const currentServingQueue = await prisma.queue.findFirst({
        where: {
          branchId: activeQueue.branchId,
          area: activeQueue.area,
          status: "ready"
        },
        orderBy: { id: "desc" }
      }) || await prisma.queue.findFirst({
        where: {
          branchId: activeQueue.branchId,
          area: activeQueue.area,
          status: "waiting"
        },
        orderBy: { id: "asc" }
      });

      const currentServingNumber = currentServingQueue 
        ? `A-${String(currentServingQueue.number).padStart(3, '0')}`
        : "None";

      // Seating percentage
      const branchTables = await prisma.cafeTable.findMany({
        where: { branchId: activeQueue.branchId }
      });
      const occupiedTables = branchTables.filter(t => t.status === "occupied").length;
      const totalTables = branchTables.length || 18;
      const seatingPercent = Math.round((occupiedTables / totalTables) * 100);

      queueData = {
        id: activeQueue.id,
        queueNumber: `A-${String(activeQueue.number).padStart(3, '0')}`,
        people: activeQueue.status === "ready" ? 0 : aheadCount,
        area: activeQueue.area,
        estimatedWait: activeQueue.status === "ready" ? "Table Ready" : `${aheadCount * 5} Minutes`,
        currentServing: currentServingNumber,
        tableNumber: activeQueue.cafeTable ? `T-${((activeQueue.cafeTable.number - 1) % 18) + 1}` : null,
        status: activeQueue.status.toUpperCase(),
        hostName: activeQueue.hostName || null,
        branchName: activeQueue.branch?.name || "CafeQ",
        seating: `${seatingPercent}% Full`
      };
    }

    // 2. Fetch latest active reservation (pending, upcoming, confirmed)
    const activeReservation = await prisma.reservation.findFirst({
      where: {
        userId,
        status: { in: ["pending", "upcoming", "confirmed"] }
      },
      orderBy: { id: "desc" },
      include: { branch: true, cafeTable: true }
    });

    let bookingData = null;
    if (activeReservation) {
      bookingData = {
        id: activeReservation.id,
        people: activeReservation.people,
        date: activeReservation.date,
        area: activeReservation.cafeTable.area,
        status: activeReservation.status,
        tableNumber: `T-${((activeReservation.cafeTable.number - 1) % 18) + 1}`,
        branchName: activeReservation.branch?.name || "CafeQ"
      };
    }

    // 3. Fetch latest active order (pending, preparing, ready)
    const activeOrder = await prisma.order.findFirst({
      where: {
        userId,
        status: { in: ["pending", "preparing", "ready"] }
      },
      orderBy: { id: "desc" },
      include: { 
        branch: true, 
        cafeTable: true,
        items: {
          include: { menu: true }
        }
      }
    });

    let orderData = null;
    if (activeOrder) {
      orderData = {
        id: activeOrder.id,
        status: activeOrder.status,
        totalAmount: activeOrder.totalAmount,
        itemCount: activeOrder.items.length,
        items: activeOrder.items.map(item => ({
          name: item.menu?.name || item.id.toString(),
          qty: item.quantity,
          price: item.price
        })),
        tableNumber: activeOrder.cafeTable ? `T-${((activeOrder.cafeTable.number - 1) % 18) + 1}` : null,
        branchName: activeOrder.branch?.name || "CafeQ"
      };
    }

    // Compare and get newest active activity
    let latestActivity: any = null;
    let type: "QUEUE" | "BOOKING" | "ORDER" | "NONE" = "NONE";

    const itemsToCompare = [
      { type: "QUEUE", data: queueData, date: activeQueue?.createdAt },
      { type: "BOOKING", data: bookingData, date: activeReservation?.createdAt },
      { type: "ORDER", data: orderData, date: activeOrder?.createdAt }
    ];

    const activeItems = itemsToCompare.filter(item => item.data !== null);

    if (activeItems.length > 0) {
      activeItems.sort((a, b) => new Date(b.date!).getTime() - new Date(a.date!).getTime());
      latestActivity = activeItems[0].data;
      type = activeItems[0].type as any;
    }

    return res.json({
      success: true,
      data: {
        type,
        activity: latestActivity
      }
    });
  } catch (err: any) {
    console.error(err);
    return res.status(500).json({ success: false, message: err.message });
  }
});

export default router;