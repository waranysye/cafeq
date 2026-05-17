"use strict";
Object.defineProperty(exports, "__esModule", { value: true });
exports.getUsers = exports.me = exports.login = exports.register = void 0;
const auth_service_1 = require("../services/auth.service");
const register = async (req, res) => {
    try {
        const { name, email, password } = req.body;
        const user = await (0, auth_service_1.registerService)(name, email, password);
        return res.status(201).json({
            success: true,
            message: 'Register success',
            data: user,
        });
    }
    catch (error) {
        return res.status(400).json({
            success: false,
            message: error.message,
        });
    }
};
exports.register = register;
const login = async (req, res) => {
    try {
        const { email, password } = req.body;
        const data = await (0, auth_service_1.loginService)(email, password);
        return res.status(200).json({
            success: true,
            message: 'Login success',
            data,
        });
    }
    catch (error) {
        return res.status(400).json({
            success: false,
            message: error.message,
        });
    }
};
exports.login = login;
const me = async (req, res) => {
    try {
        const user = await (0, auth_service_1.meService)(req.user.id);
        return res.status(200).json({
            success: true,
            data: user,
        });
    }
    catch (error) {
        return res.status(400).json({
            success: false,
            message: error.message,
        });
    }
};
exports.me = me;
const getUsers = async (req, res) => {
    try {
        const users = await (0, auth_service_1.getUsersService)();
        return res.status(200).json({
            success: true,
            data: users,
        });
    }
    catch (error) {
        return res.status(500).json({
            success: false,
            message: error.message,
        });
    }
};
exports.getUsers = getUsers;
