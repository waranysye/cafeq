import prisma from "./lib/prisma";

async function main() {
  const tables = await prisma.cafeTable.findMany({
    where: { branchId: 12 },
    orderBy: { number: "asc" }
  });
  console.log("DAGO TABLES IN DB:", tables.map(t => ({
    id: t.id,
    number: t.number,
    status: t.status,
    area: t.area
  })));
  
  const queues = await prisma.queue.findMany({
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
