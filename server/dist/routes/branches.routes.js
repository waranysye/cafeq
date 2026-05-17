"use strict";
var __importDefault = (this && this.__importDefault) || function (mod) {
    return (mod && mod.__esModule) ? mod : { "default": mod };
};
Object.defineProperty(exports, "__esModule", { value: true });
const express_1 = require("express");
const prisma_1 = __importDefault(require("../lib/prisma"));
const router = (0, express_1.Router)();
router.get("/", async (req, res) => {
    try {
        const dbBranches = await prisma_1.default.branch.findMany({
            orderBy: { id: "asc" }
        });
        const tables = await prisma_1.default.cafeTable.findMany();
        const queues = await prisma_1.default.queue.findMany({
            where: { status: "waiting" }
        });
        const branches = dbBranches.map(b => {
            const branchTables = tables.filter(t => t.branchId === b.id);
            const occupiedTables = branchTables.filter(t => t.status === "occupied").length;
            const totalTables = branchTables.length || 18;
            const seatingPercent = Math.round((occupiedTables / totalTables) * 100);
            const branchQueues = queues.filter(q => q.branchId === b.id).length;
            const wait_time = branchQueues === 0 ? "No Wait" : `~${branchQueues * 5} mins`;
            let distance = "1.2 km away";
            if (b.name.includes("Kemang")) {
                distance = "145 km away";
            }
            else if (b.name.includes("Sudirman")) {
                distance = "150 km away";
            }
            return {
                id: String(b.id),
                name: b.name,
                distance,
                wait_time,
                seating: `${seatingPercent}% Full`,
                status: "OPEN",
                image: b.name.includes("Kemang")
                    ? "kemang.jpg"
                    : b.name.includes("Sudirman")
                        ? "sudirman.jpg"
                        : "dago.jpg"
            };
        });
        return res.json({
            success: true,
            data: branches,
        });
    }
    catch (err) {
        console.error(err);
        return res.status(500).json({ success: false, message: err.message });
    }
});
exports.default = router;
