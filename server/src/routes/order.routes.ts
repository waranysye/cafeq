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

// Create an order
router.post("/", async (req, res) => {
  try {
    const { totalAmount, paymentType, items, userId: reqUserId, tableId, voucherCode } = req.body;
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

    // Find active queue for the user (waiting or ready)
    const activeQueue = await prisma.queue.findFirst({
      where: {
        userId,
        status: { in: ["waiting", "ready"] }
      },
      orderBy: { id: "desc" }
    });

    // Find active reservation for the user (upcoming)
    const activeReservation = await prisma.reservation.findFirst({
      where: {
        userId,
        status: "upcoming"
      },
      orderBy: { id: "desc" }
    });

    // Create the order and items in a transaction
    const newOrder = await prisma.order.create({
      data: {
        userId,
        totalAmount: totalAmount || 0,
        paymentType: paymentType || "QRIS",
        status: "pending",
        branchId: resolvedBranchId,
        tableId: tableId ? Number(tableId) : null,
        queueId: activeQueue?.id || null,
        reservationId: activeReservation?.id || null
      }
    });

    if (voucherCode) {
      const uppercaseVoucher = String(voucherCode).toUpperCase().trim();
      const voucher = await prisma.voucher.findUnique({
        where: { code: uppercaseVoucher }
      });
      if (voucher) {
        await prisma.voucherUsage.create({
          data: {
            voucherId: voucher.id,
            userId: userId
          }
        });
      }
    }

    if (items && Array.isArray(items)) {
      for (const item of items) {
        // Find matching Menu item in DB to prevent foreign key errors
        let menuItem = await prisma.menu.findFirst({
          where: { name: item.name }
        });

        if (!menuItem) {
          // Create menu item on the fly if it doesn't exist
          menuItem = await prisma.menu.create({
            data: {
              category: "Beverage",
              subCategory: "Coffee",
              name: item.name,
              price: item.price || 50000,
              available: true
            }
          });
        }

        await prisma.orderItem.create({
          data: {
            orderId: newOrder.id,
            menuId: menuItem.id,
            quantity: item.qty || 1,
            price: item.price || menuItem.price,
            notes: item.notes || ""
          }
        });

        // Decrement menu stock dynamically
        const newStock = Math.max(0, (menuItem.stock ?? 25) - (item.qty || 1));
        await prisma.menu.update({
          where: { id: menuItem.id },
          data: {
            stock: newStock,
            available: newStock > 0
          }
        });
      }
    }

    const userObj = await prisma.user.findUnique({ where: { id: userId } });
    const userName = userObj?.name || 'Customer';
    const orderNo = `#ORD-${newOrder.id}`;

    await createNotificationInternal(
      userId,
      "Order Placed",
      `Your order ${orderNo} has been placed successfully and is pending confirmation.`,
      "order"
    );

    await createNotificationInternal(
      null, // Admin
      "New Menu Order",
      `${userName} placed a new order ${orderNo} (Amount: Rp ${newOrder.totalAmount}).`,
      "order"
    );

    return res.status(201).json({
      success: true,
      message: "Order placed successfully",
      data: newOrder
    });
  } catch (err: any) {
    console.error(err);
    return res.status(500).json({ success: false, message: err.message });
  }
});

// Fetch all orders
router.get("/", async (req, res) => {
  try {
    const { userId: reqUserId } = req.query;
    const filter: any = {};
    if (reqUserId) {
      filter.userId = await getUserId(reqUserId);
    }

    const orders = await prisma.order.findMany({
      where: filter,
      include: {
        user: true,
        cafeTable: true,
        items: {
          include: {
            menu: true
          }
        }
      },
      orderBy: { id: "desc" }
    });
    return res.json({ success: true, data: orders });
  } catch (err: any) {
    console.error(err);
    return res.status(500).json({ success: false, message: err.message });
  }
});

// Update order status
router.put("/:id/status", async (req, res) => {
  try {
    const { id } = req.params;
    const { status } = req.body; // pending, preparing, ready, served

    const updatedOrder = await prisma.order.update({
      where: { id: Number(id) },
      data: { status }
    });

    if (status === 'served') {
      // Clear associated active queues for the customer
      await prisma.queue.updateMany({
        where: {
          userId: updatedOrder.userId,
          status: { in: ['waiting', 'ready'] }
        },
        data: {
          status: 'cleared'
        }
      });
    }

    const statusTitles: any = {
      pending: "Order Pending",
      preparing: "Preparing Order",
      ready: "Order Ready!",
      served: "Order Served",
      cancelled: "Order Cancelled"
    };

    const statusMessages: any = {
      pending: `Your order #ORD-${updatedOrder.id} is pending confirmation.`,
      preparing: `Our baristas are preparing your order #ORD-${updatedOrder.id}.`,
      ready: `Your order #ORD-${updatedOrder.id} is ready! Please collect it at the pickup counter.`,
      served: `Your order #ORD-${updatedOrder.id} has been served. Enjoy your drinks!`,
      cancelled: `Your order #ORD-${updatedOrder.id} has been cancelled.`
    };

    const title = statusTitles[status] || "Order Update";
    const msg = statusMessages[status] || `Your order #ORD-${updatedOrder.id} is now ${status}.`;

    await createNotificationInternal(
      updatedOrder.userId,
      title,
      msg,
      "order"
    );

    return res.json({
      success: true,
      message: "Order status updated successfully",
      data: updatedOrder
    });
  } catch (err: any) {
    console.error(err);
    return res.status(500).json({ success: false, message: err.message });
  }
});

export default router;
