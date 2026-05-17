import { Request, Response } from 'express';

import {
  loginService,
  meService,
  registerService,
  getUsersService,
} from '../services/auth.service';

export const register = async (
  req: Request,
  res: Response,
) => {
  try {
    const { name, email, password } = req.body;

    const user = await registerService(
      name,
      email,
      password,
    );

    return res.status(201).json({
      success: true,
      message: 'Register success',
      data: user,
    });
  } catch (error: any) {
    return res.status(400).json({
      success: false,
      message: error.message,
    });
  }
};

export const login = async (
  req: Request,
  res: Response,
) => {
  try {
    const { email, password } = req.body;

    const data = await loginService(
      email,
      password,
    );

    return res.status(200).json({
      success: true,
      message: 'Login success',
      data,
    });
  } catch (error: any) {
    return res.status(400).json({
      success: false,
      message: error.message,
    });
  }
};

export const me = async (
  req: any,
  res: Response,
) => {
  try {
    const user = await meService(req.user.id);

    return res.status(200).json({
      success: true,
      data: user,
    });
  } catch (error: any) {
    return res.status(400).json({
      success: false,
      message: error.message,
    });
  }
};

export const getUsers = async (req: Request, res: Response) => {
  try {
    const users = await getUsersService();
    return res.status(200).json({
      success: true,
      data: users,
    });
  } catch (error: any) {
    return res.status(500).json({
      success: false,
      message: error.message,
    });
  }
};