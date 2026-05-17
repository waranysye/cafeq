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
// Create a booking
router.post("/", async (req, res) => {
    try {
        const { people, date, area, userId: reqUserId } = req.body;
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
        // Assign a table matching the area and branchId
        let table = await prisma_1.default.cafeTable.findFirst({
            where: {
                area: area || "Indoor",
                status: "available",
                capacity: { gte: people || 2 },
                branchId: resolvedBranchId || undefined
            }
        });
        if (!table) {
            table = await prisma_1.default.cafeTable.findFirst({
                where: {
                    area: area || "Indoor",
                    branchId: resolvedBranchId || undefined
                }
            });
        }
        if (!table) {
            // Seed table on the fly to prevent foreign key errors
            table = await prisma_1.default.cafeTable.create({
                data: {
                    number: Math.floor(Math.random() * 900 + 100),
                    capacity: people || 4,
                    area: area || "Indoor",
                    status: "available",
                    branchId: resolvedBranchId
                }
            });
        }
        const booking = await prisma_1.default.reservation.create({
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
        return res.status(201).json({
            success: true,
            message: "Reservation created successfully",
            data: booking
        });
    }
    catch (err) {
        console.error(err);
        return res.status(500).json({ success: false, message: err.message });
    }
});
// Fetch all reservations
router.get("/", async (req, res) => {
    try {
        const { userId } = req.query;
        const filter = {};
        if (userId) {
            filter.userId = Number(userId);
        }
        const bookings = await prisma_1.default.reservation.findMany({
            where: filter,
            include: {
                user: true,
                cafeTable: true
            },
            orderBy: { id: "desc" }
        });
        return res.json({ success: true, data: bookings });
    }
    catch (err) {
        console.error(err);
        return res.status(500).json({ success: false, message: err.message });
    }
});
// Update status
router.put("/:id/status", async (req, res) => {
    try {
        const { id } = req.params;
        const { status } = req.body;
        const updated = await prisma_1.default.reservation.update({
            where: { id: parseInt(id) },
            data: { status }
        });
        return res.json({ success: true, data: updated });
    }
    catch (err) {
        console.error(err);
        return res.status(500).json({ success: false, message: err.message });
    }
});
exports.default = router;
