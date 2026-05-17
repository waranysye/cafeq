"use strict";
var __importDefault = (this && this.__importDefault) || function (mod) {
    return (mod && mod.__esModule) ? mod : { "default": mod };
};
Object.defineProperty(exports, "__esModule", { value: true });
exports.updateTableStatus = exports.getTables = void 0;
const prisma_1 = __importDefault(require("../lib/prisma"));
const getTables = async (req, res) => {
    try {
        // Heal table status inconsistencies for ready queues
        const readyQueues = await prisma_1.default.queue.findMany({
            where: {
                status: "ready",
                tableId: { not: null }
            }
        });
        for (const q of readyQueues) {
            if (q.tableId) {
                const table = await prisma_1.default.cafeTable.findUnique({
                    where: { id: q.tableId }
                });
                if (table && table.status !== "occupied") {
                    await prisma_1.default.cafeTable.update({
                        where: { id: q.tableId },
                        data: { status: "occupied" }
                    });
                }
            }
        }
        const tables = await prisma_1.default.cafeTable.findMany({
            orderBy: {
                number: 'asc',
            },
        });
        return res.status(200).json({
            success: true,
            data: tables,
        });
    }
    catch (error) {
        console.log(error);
        return res.status(500).json({
            success: false,
            message: 'Failed to fetch tables',
        });
    }
};
exports.getTables = getTables;
const updateTableStatus = async (req, res) => {
    try {
        const { id } = req.params;
        const { status } = req.body;
        const table = await prisma_1.default.cafeTable.update({
            where: {
                id: parseInt(id),
            },
            data: {
                status,
            },
        });
        return res.status(200).json({
            success: true,
            data: table,
        });
    }
    catch (error) {
        console.log(error);
        return res.status(500).json({
            success: false,
            message: 'Failed to update table status',
        });
    }
};
exports.updateTableStatus = updateTableStatus;
