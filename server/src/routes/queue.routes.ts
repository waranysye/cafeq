import { Router } from "express";
import prisma from "../lib/prisma";
import { createNotificationInternal } from "../controllers/notification.controller";

const router = Router();

// Helper to get a valid user ID for test connectivity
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

router.get("/current", async (req, res) => {
  try {
    const userId = await getUserId(req.query.userId);
    const currentQueue = await prisma.queue.findFirst({
      where: {
        userId,
        status: { in: ["waiting", "ready"] }
      },
      orderBy: { id: "desc" },
      include: { user: true, cafeTable: true }
    });

    if (!currentQueue) {
      return res.json({
        success: true,
        data: {
          queueNumber: "",
          people: 0,
          area: "Indoor",
          estimatedWait: "",
          currentServing: "A-00",
          tableNumber: null,
          status: "NONE",
        }
      });
    }

    // Dynamic table display number
    const displayTableNum = currentQueue.cafeTable?.number
      ? "T-" + String(((currentQueue.cafeTable.number - 1) % 18) + 1)
      : null;

    const branchId = currentQueue.branchId;

    // Calculate how many waiting queues are ahead of this user's queue in the same branch
    const aheadCount = await prisma.queue.count({
      where: {
        branchId,
        status: "waiting",
        id: { lt: currentQueue.id }
      }
    });

    // Find the latest ticket that is ready or being served in the same branch
    const servingQueue = await prisma.queue.findFirst({
      where: {
        branchId,
        status: "ready"
      },
      orderBy: { id: "desc" }
    });

    let currentServingStr = "A-000";
    if (servingQueue) {
      currentServingStr = "A-" + String(servingQueue.number).padStart(3, "0");
    } else {
      // Find the oldest waiting ticket to display as next up, or a default
      const oldestWaiting = await prisma.queue.findFirst({
        where: {
          branchId,
          status: "waiting"
        },
        orderBy: { id: "asc" }
      });
      if (oldestWaiting) {
        currentServingStr = "A-" + String(oldestWaiting.number).padStart(3, "0");
      }
    }

    const estimatedWaitVal = currentQueue.status === "ready" ? "0 Minutes" : `${Math.max(5, aheadCount * 5)} Minutes`;

    // Map to frontend structure dynamically based on actual PostgreSQL table details
    return res.json({
      success: true,
      data: {
        queueNumber: "A-" + String(currentQueue.number).padStart(3, "0"),
        people: aheadCount,
        area: currentQueue.area || "Indoor",
        estimatedWait: estimatedWaitVal,
        currentServing: currentServingStr,
        tableNumber: currentQueue.status === "ready" ? displayTableNum : null,
        status: currentQueue.status.toUpperCase(), // WAITING or READY
        hostName: currentQueue.hostName || "Prema Admin",
      }
    });
  } catch (err: any) {
    console.error(err);
    return res.status(500).json({ success: false, message: err.message });
  }
});

router.post("/join", async (req, res) => {
  try {
    const { branch, area, people, userId: reqUserId } = req.body;
    const userId = await getUserId(reqUserId);
    
    // Resolve branchId dynamically based on branch parameter
    let resolvedBranchId = null;
    if (branch) {
      const cleanedBranch = String(branch).replace(/cafeq/gi, "").trim();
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

    // Create new queue entry in DB
    const randNum = Math.floor(Math.random() * 90 + 10);
    const newQueue = await prisma.queue.create({
      data: {
        userId,
        number: randNum,
        area: area || "Indoor",
        status: "waiting",
        branchId: resolvedBranchId
      }
    });

    const userObj = await prisma.user.findUnique({ where: { id: userId } });
    const userName = userObj?.name || 'Customer';
    const queueNo = "A-" + String(newQueue.number).padStart(3, "0");

    await createNotificationInternal(
      userId,
      "Queue Joined",
      `You joined the queue. Your queue number is ${queueNo}.`,
      "queue"
    );
    await createNotificationInternal(
      null, // Admin
      "New Queue Guest",
      `${userName} joined the queue with ticket ${queueNo}.`,
      "queue"
    );

    return res.json({
      success: true,
      message: "Joined queue",
      data: {
        queueNumber: queueNo,
        people: people || 2,
        area: area || "Indoor",
        estimatedWait: "15 Minutes",
        currentServing: "A-020",
        tableNumber: null,
        status: "WAITING",
      }
    });
  } catch (err: any) {
    console.error(err);
    return res.status(500).json({ success: false, message: err.message });
  }
});

router.post("/cancel", async (req, res) => {
  try {
    const { userId: reqUserId } = req.body;
    const userId = await getUserId(reqUserId);
    await prisma.queue.updateMany({
      where: {
        userId,
        status: "waiting"
      },
      data: {
        status: "cancelled"
      }
    });

    return res.json({
      success: true,
      message: "Queue cancelled",
    });
  } catch (err: any) {
    console.error(err);
    return res.status(500).json({ success: false, message: err.message });
  }
});

router.post("/ready", async (req, res) => {
  try {
    const { queueId, tableId, userId: reqUserId, hostName } = req.body;
    let active;
    
    if (queueId) {
      active = await prisma.queue.findUnique({
        where: { id: Number(queueId) }
      });
    } else {
      const userId = await getUserId(reqUserId);
      active = await prisma.queue.findFirst({
        where: { userId, status: "waiting" },
        orderBy: { id: "desc" }
      });
    }

    if (active) {
      const updated = await prisma.queue.update({
        where: { id: active.id },
        data: { 
          status: "ready",
          tableId: tableId ? Number(tableId) : null,
          hostName: hostName || "Prema Admin"
        },
        include: { cafeTable: true }
      });

      if (tableId) {
        await prisma.cafeTable.update({
          where: { id: Number(tableId) },
          data: { status: "occupied" }
        });
      }

      // Dynamic table display number
      const displayTableNum = updated.cafeTable?.number
        ? "T-" + String(((updated.cafeTable.number - 1) % 18) + 1)
        : "Auto";

      // Send User notification
      let tableMsg = "";
      if (updated.cafeTable) {
        tableMsg = ` Table: ${displayTableNum} (${updated.cafeTable.area})`;
      }
      const queueNo = "A-" + String(updated.number).padStart(3, "0");

      await createNotificationInternal(
        updated.userId,
        "Table is Ready!",
        `Your table is ready! Please head to the host stand.${tableMsg}`,
        "queue"
      );

      return res.json({
        success: true,
        data: {
          queueNumber: queueNo,
          people: 2,
          area: updated.cafeTable?.area || "Indoor",
          estimatedWait: "0 Minutes",
          currentServing: "A-020",
          tableNumber: displayTableNum,
          status: "READY",
        }
      });
    }

    return res.status(404).json({ success: false, message: "No active queue to mark ready" });
  } catch (err: any) {
    console.error(err);
    return res.status(500).json({ success: false, message: err.message });
  }
});

// Admin endpoint to get all active queues
router.get("/all", async (req, res) => {
  try {
    const { userId: reqUserId } = req.query;
    const filter: any = {};
    if (reqUserId) {
      filter.userId = await getUserId(reqUserId);
    }

    const queues = await prisma.queue.findMany({
      where: filter,
      include: { 
        user: true,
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
    return res.json({ success: true, data: queues });
  } catch (err: any) {
    return res.status(500).json({ success: false, message: err.message });
  }
});

export default router;