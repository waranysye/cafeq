"use strict";
var __importDefault = (this && this.__importDefault) || function (mod) {
    return (mod && mod.__esModule) ? mod : { "default": mod };
};
Object.defineProperty(exports, "__esModule", { value: true });
const express_1 = require("express");
const prisma_1 = __importDefault(require("../lib/prisma"));
const router = (0, express_1.Router)();
// Helper to get a valid user ID for test connectivity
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
router.get("/current", async (req, res) => {
    try {
        const userId = await getUserId(req.query.userId);
        const currentQueue = await prisma_1.default.queue.findFirst({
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
        const aheadCount = await prisma_1.default.queue.count({
            where: {
                branchId,
                status: "waiting",
                id: { lt: currentQueue.id }
            }
        });
        // Find the latest ticket that is ready or being served in the same branch
        const servingQueue = await prisma_1.default.queue.findFirst({
            where: {
                branchId,
                status: "ready"
            },
            orderBy: { id: "desc" }
        });
        let currentServingStr = "A-000";
        if (servingQueue) {
            currentServingStr = "A-" + String(servingQueue.number).padStart(3, "0");
        }
        else {
            // Find the oldest waiting ticket to display as next up, or a default
            const oldestWaiting = await prisma_1.default.queue.findFirst({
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
    }
    catch (err) {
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
        // Create new queue entry in DB
        const randNum = Math.floor(Math.random() * 90 + 10);
        const newQueue = await prisma_1.default.queue.create({
            data: {
                userId,
                number: randNum,
                area: area || "Indoor",
                status: "waiting",
                branchId: resolvedBranchId
            }
        });
        return res.json({
            success: true,
            message: "Joined queue",
            data: {
                queueNumber: "A-" + String(newQueue.number).padStart(3, "0"),
                people: people || 2,
                area: area || "Indoor",
                estimatedWait: "15 Minutes",
                currentServing: "A-020",
                tableNumber: null,
                status: "WAITING",
            }
        });
    }
    catch (err) {
        console.error(err);
        return res.status(500).json({ success: false, message: err.message });
    }
});
router.post("/cancel", async (req, res) => {
    try {
        const { userId: reqUserId } = req.body;
        const userId = await getUserId(reqUserId);
        await prisma_1.default.queue.updateMany({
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
    }
    catch (err) {
        console.error(err);
        return res.status(500).json({ success: false, message: err.message });
    }
});
router.post("/ready", async (req, res) => {
    try {
        const { queueId, tableId, userId: reqUserId, hostName } = req.body;
        let active;
        if (queueId) {
            active = await prisma_1.default.queue.findUnique({
                where: { id: Number(queueId) }
            });
        }
        else {
            const userId = await getUserId(reqUserId);
            active = await prisma_1.default.queue.findFirst({
                where: { userId, status: "waiting" },
                orderBy: { id: "desc" }
            });
        }
        if (active) {
            const updated = await prisma_1.default.queue.update({
                where: { id: active.id },
                data: {
                    status: "ready",
                    tableId: tableId ? Number(tableId) : null,
                    hostName: hostName || "Prema Admin"
                },
                include: { cafeTable: true }
            });
            if (tableId) {
                await prisma_1.default.cafeTable.update({
                    where: { id: Number(tableId) },
                    data: { status: "occupied" }
                });
            }
            // Dynamic table display number
            const displayTableNum = updated.cafeTable?.number
                ? "T-" + String(((updated.cafeTable.number - 1) % 18) + 1)
                : "Auto";
            return res.json({
                success: true,
                data: {
                    queueNumber: "A-" + String(updated.number).padStart(3, "0"),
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
    }
    catch (err) {
        console.error(err);
        return res.status(500).json({ success: false, message: err.message });
    }
});
// Admin endpoint to get all active queues
router.get("/all", async (req, res) => {
    try {
        const { userId: reqUserId } = req.query;
        const filter = {};
        if (reqUserId) {
            filter.userId = await getUserId(reqUserId);
        }
        const queues = await prisma_1.default.queue.findMany({
            where: filter,
            include: { user: true },
            orderBy: { id: "asc" }
        });
        return res.json({ success: true, data: queues });
    }
    catch (err) {
        return res.status(500).json({ success: false, message: err.message });
    }
});
exports.default = router;
