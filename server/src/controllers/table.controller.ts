import { Request, Response } from 'express';
import prisma from '../lib/prisma';

export const getTables = async (req: Request, res: Response) => {
  try {
    // Heal table status inconsistencies for ready queues
    const readyQueues = await prisma.queue.findMany({
      where: {
        status: "ready",
        tableId: { not: null }
      }
    });

    for (const q of readyQueues) {
      if (q.tableId) {
        const table = await prisma.cafeTable.findUnique({
          where: { id: q.tableId }
        });
        if (table && table.status !== "occupied") {
          await prisma.cafeTable.update({
            where: { id: q.tableId },
            data: { status: "occupied" }
          });
        }
      }
    }

    const tables = await prisma.cafeTable.findMany({
      orderBy: {
        number: 'asc',
      },
    });

    return res.status(200).json({
      success: true,
      data: tables,
    });
  } catch (error) {
    console.log(error);
    return res.status(500).json({
      success: false,
      message: 'Failed to fetch tables',
    });
  }
};

export const updateTableStatus = async (req: Request, res: Response) => {
  try {
    const { id } = req.params;
    const { status } = req.body;

    const tableIdNum = parseInt(id as string);

    const table = await prisma.cafeTable.update({
      where: {
        id: tableIdNum,
      },
      data: {
        status,
      },
    });

    if (status === 'available') {
      // 1. Clear associated active queues
      await prisma.queue.updateMany({
        where: {
          tableId: tableIdNum,
          status: { in: ['waiting', 'ready'] }
        },
        data: {
          status: 'cleared'
        }
      });

      // 2. Clear/complete associated active reservations
      await prisma.reservation.updateMany({
        where: {
          tableId: tableIdNum,
          status: { in: ['pending', 'approved'] }
        },
        data: {
          status: 'completed'
        }
      });
    }

    return res.status(200).json({
      success: true,
      data: table,
    });
  } catch (error) {
    console.log(error);
    return res.status(500).json({
      success: false,
      message: 'Failed to update table status',
    });
  }
};
