"use strict";
var __importDefault = (this && this.__importDefault) || function (mod) {
    return (mod && mod.__esModule) ? mod : { "default": mod };
};
Object.defineProperty(exports, "__esModule", { value: true });
exports.getMenus = void 0;
const prisma_1 = __importDefault(require("../lib/prisma"));
const getMenus = async (req, res) => {
    try {
        const menus = await prisma_1.default.menu.findMany({
            orderBy: {
                id: 'asc',
            },
        });
        return res.status(200).json({
            success: true,
            data: menus,
        });
    }
    catch (error) {
        console.log(error);
        return res.status(500).json({
            success: false,
            message: 'Failed to fetch menus',
        });
    }
};
exports.getMenus = getMenus;
