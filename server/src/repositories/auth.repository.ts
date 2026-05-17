import prisma from '../config/prisma';

export const findUserByEmail = async (email: string) => {
  return prisma.user.findUnique({
    where: { email },
  });
};

export const findUserById = async (id: number) => {
  return prisma.user.findUnique({
    where: { id },
  });
};

export const createUser = async (
  name: string,
  email: string,
  password: string,
) => {
  return prisma.user.create({
    data: {
      name,
      email,
      password,
    },
  });
};

export const findAllUsers = async () => {
  return prisma.user.findMany({
    where: {
      role: 'customer'
    },
    include: {
      orders: true,
      reservations: true
    },
    orderBy: {
      id: 'desc',
    },
  });
};