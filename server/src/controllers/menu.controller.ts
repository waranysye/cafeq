import { Request, Response } from 'express';
import prisma from '../lib/prisma';

export const getMenus = async (req: Request, res: Response) => {
  try {
    const menus = await prisma.menu.findMany({
      orderBy: {
        id: 'asc',
      },
    });

    return res.status(200).json({
      success: true,
      data: menus,
    });
  } catch (error) {
    console.log(error);

    return res.status(500).json({
      success: false,
      message: 'Failed to fetch menus',
    });
  }
};