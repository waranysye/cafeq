"use strict";
var __importDefault = (this && this.__importDefault) || function (mod) {
    return (mod && mod.__esModule) ? mod : { "default": mod };
};
Object.defineProperty(exports, "__esModule", { value: true });
exports.findAllUsers = exports.createUser = exports.findUserById = exports.findUserByEmail = void 0;
const prisma_1 = __importDefault(require("../config/prisma"));
const findUserByEmail = async (email) => {
    return prisma_1.default.user.findUnique({
        where: { email },
    });
};
exports.findUserByEmail = findUserByEmail;
const findUserById = async (id) => {
    return prisma_1.default.user.findUnique({
        where: { id },
    });
};
exports.findUserById = findUserById;
const createUser = async (name, email, password) => {
    return prisma_1.default.user.create({
        data: {
            name,
            email,
            password,
        },
    });
};
exports.createUser = createUser;
const findAllUsers = async () => {
    return prisma_1.default.user.findMany({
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
exports.findAllUsers = findAllUsers;
