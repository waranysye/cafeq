"use strict";
var __importDefault = (this && this.__importDefault) || function (mod) {
    return (mod && mod.__esModule) ? mod : { "default": mod };
};
Object.defineProperty(exports, "__esModule", { value: true });
const prisma_1 = __importDefault(require("./lib/prisma"));
async function main() {
    const tables = await prisma_1.default.cafeTable.findMany({
        where: { branchId: 12 },
        orderBy: { number: "asc" }
    });
    console.log("DAGO TABLES IN DB:", tables.map(t => ({
        id: t.id,
        number: t.number,
        status: t.status,
        area: t.area
    })));
    const queues = await prisma_1.default.queue.findMany({
        include: {
            user: true,
            branch: true,
            cafeTable: true
        }
    });
    console.log("QUEUES IN DB:", queues.map(q => ({
        id: q.id,
        number: q.number,
        status: q.status,
        branchId: q.branchId,
        tableId: q.tableId,
        tableName: q.cafeTable?.number
    })));
}
main().catch(console.error);
