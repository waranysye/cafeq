import { Request, Response } from 'express';
import prisma from '../lib/prisma';

export const createNotificationInternal = async (
  userId: number | null,
  title: string,
  message: string,
  type: string
) => {
  try {
    return await prisma.notification.create({
      data: {
        userId,
        title,
        message,
        type,
      },
    });
  } catch (error) {
    console.error('Failed to create notification internally', error);
  }
};

export const getNotifications = async (req: Request, res: Response) => {
  try {
    const userIdQuery = req.query.userId;
    const userId = userIdQuery ? Number(userIdQuery) : null;

    const notifications = await prisma.notification.findMany({
      where: {
        userId: userId,
      },
      orderBy: {
        createdAt: 'desc',
      },
    });

    return res.status(200).json({
      success: true,
      data: notifications,
    });
  } catch (error) {
    console.error('Failed to fetch notifications', error);
    return res.status(500).json({
      success: false,
      message: 'Failed to fetch notifications',
    });
  }
};

export const readNotification = async (req: Request, res: Response) => {
  try {
    const { id } = req.params;

    const updated = await prisma.notification.update({
      where: { id: Number(id) },
      data: { isRead: true },
    });

    return res.status(200).json({
      success: true,
      data: updated,
    });
  } catch (error) {
    console.error('Failed to read notification', error);
    return res.status(500).json({
      success: false,
      message: 'Failed to mark notification as read',
    });
  }
};

export const readAllNotifications = async (req: Request, res: Response) => {
  try {
    const userIdQuery = req.body.userId;
    const userId = userIdQuery ? Number(userIdQuery) : null;

    await prisma.notification.updateMany({
      where: {
        userId: userId,
        isRead: false,
      },
      data: {
        isRead: true,
      },
    });

    return res.status(200).json({
      success: true,
      message: 'All notifications marked as read',
    });
  } catch (error) {
    console.error('Failed to mark all as read', error);
    return res.status(500).json({
      success: false,
      message: 'Failed to mark all as read',
    });
  }
};
