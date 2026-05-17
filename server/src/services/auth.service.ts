import bcrypt from 'bcrypt';
import jwt from 'jsonwebtoken';

import {
  createUser,
  findUserByEmail,
  findUserById,
  findAllUsers,
} from '../repositories/auth.repository';

export const registerService = async (
  name: string,
  email: string,
  password: string,
) => {
  const existingUser = await findUserByEmail(email);

  if (existingUser) {
    throw new Error('Email already exists');
  }

  const hashedPassword = await bcrypt.hash(password, 10);

  const user = await createUser(
    name,
    email,
    hashedPassword,
  );

  return user;
};

export const loginService = async (
  email: string,
  password: string,
) => {
  const user = await findUserByEmail(email);

  if (!user) {
    throw new Error('Invalid credentials');
  }

  const isMatch = await bcrypt.compare(
    password,
    user.password,
  );

  if (!isMatch) {
    throw new Error('Invalid credentials');
  }

  const token = jwt.sign(
    {
      id: user.id,
      email: user.email,
      role: user.role,
    },
    process.env.JWT_SECRET as string,
    {
      expiresIn: '7d',
    },
  );

  return {
    token,
    user,
  };
};

export const meService = async (userId: number) => {
  return findUserById(userId);
};

export const getUsersService = async () => {
  return findAllUsers();
};