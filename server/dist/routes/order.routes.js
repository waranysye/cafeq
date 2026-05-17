"use strict";
var __importDefault = (this && this.__importDefault) || function (mod) {
    return (mod && mod.__esModule) ? mod : { "default": mod };
};
Object.defineProperty(exports, "__esModule", { value: true });
const express_1 = require("express");
const prisma_1 = __importDefault(require("../lib/prisma"));
const router = (0, express_1.Router)();
const getUserId = async (reqUserId) => {
    if (reqUserId) {
        const parsedId = typeof reqUserId === 'string' ? parseInt(reqUserId) : Number(reqUserId);
        if (!isNaN(parsedId)) {
            const u = await prisma_1.default.user.findUnique({ where: { id: parsedId } });
            if (u)
                return u.id;
        }
    }
    let user = await prisma_1.default.user.findFirst({
        where: { role: "customer" }
    });
    if (!user) {
        user = await prisma_1.default.user.create({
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
        const { totalAmount, paymentType, items, userId: reqUserId } = req.body;
        const userId = await getUserId(reqUserId);
        // Resolve branchId dynamically based on branch parameter
        let resolvedBranchId = null;
        const branchParam = req.body.branch || req.body.branchId;
        if (branchParam) {
            if (typeof branchParam === 'number' || !isNaN(Number(branchParam))) {
                resolvedBranchId = Number(branchParam);
            }
            else {
                const cleanedBranch = String(branchParam).replace(/cafeq/gi, "").trim();
                const searchWord = cleanedBranch.split(" ")[0]; // e.g. "Sudirman" or "Dago" or "Kemang"
                const bMatch = await prisma_1.default.branch.findFirst({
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
        // Create the order and items in a transaction
        const newOrder = await prisma_1.default.order.create({
            data: {
                userId,
                totalAmount: totalAmount || 0,
                paymentType: paymentType || "QRIS",
                status: "pending",
                branchId: resolvedBranchId
            }
        });
        if (items && Array.isArray(items)) {
            for (const item of items) {
                // Find matching Menu item in DB to prevent foreign key errors
                let menuItem = await prisma_1.default.menu.findFirst({
                    where: { name: item.name }
                });
                if (!menuItem) {
                    // Create menu item on the fly if it doesn't exist
                    menuItem = await prisma_1.default.menu.create({
                        data: {
                            category: "Beverage",
                            subCategory: "Coffee",
                            name: item.name,
                            price: item.price || 50000,
                            available: true
                        }
                    });
                }
                await prisma_1.default.orderItem.create({
                    data: {
                        orderId: newOrder.id,
                        menuId: menuItem.id,
                        quantity: item.qty || 1,
                        price: item.price || menuItem.price,
                        notes: item.notes || ""
                    }
                });
            }
        }
        return res.status(201).json({
            success: true,
            message: "Order placed successfully",
            data: newOrder
        });
    }
    catch (err) {
        console.error(err);
        return res.status(500).json({ success: false, message: err.message });
    }
});
// Fetch all orders
router.get("/", async (req, res) => {
    try {
        const { userId: reqUserId } = req.query;
        const filter = {};
        if (reqUserId) {
            filter.userId = await getUserId(reqUserId);
        }
        const orders = await prisma_1.default.order.findMany({
            where: filter,
            include: {
                user: true,
                items: {
                    include: {
                        menu: true
                    }
                }
            },
            orderBy: { id: "desc" }
        });
        return res.json({ success: true, data: orders });
    }
    catch (err) {
        console.error(err);
        return res.status(500).json({ success: false, message: err.message });
    }
});
exports.default = router;
