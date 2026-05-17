"use strict";
var __importDefault = (this && this.__importDefault) || function (mod) {
    return (mod && mod.__esModule) ? mod : { "default": mod };
};
Object.defineProperty(exports, "__esModule", { value: true });
exports.getUsersService = exports.meService = exports.loginService = exports.registerService = void 0;
const bcrypt_1 = __importDefault(require("bcrypt"));
const jsonwebtoken_1 = __importDefault(require("jsonwebtoken"));
const auth_repository_1 = require("../repositories/auth.repository");
const registerService = async (name, email, password) => {
    const existingUser = await (0, auth_repository_1.findUserByEmail)(email);
    if (existingUser) {
        throw new Error('Email already exists');
    }
    const hashedPassword = await bcrypt_1.default.hash(password, 10);
    const user = await (0, auth_repository_1.createUser)(name, email, hashedPassword);
    return user;
};
exports.registerService = registerService;
const loginService = async (email, password) => {
    const user = await (0, auth_repository_1.findUserByEmail)(email);
    if (!user) {
        throw new Error('Invalid credentials');
    }
    const isMatch = await bcrypt_1.default.compare(password, user.password);
    if (!isMatch) {
        throw new Error('Invalid credentials');
    }
    const token = jsonwebtoken_1.default.sign({
        id: user.id,
        email: user.email,
        role: user.role,
    }, process.env.JWT_SECRET, {
        expiresIn: '7d',
    });
    return {
        token,
        user,
    };
};
exports.loginService = loginService;
const meService = async (userId) => {
    return (0, auth_repository_1.findUserById)(userId);
};
exports.meService = meService;
const getUsersService = async () => {
    return (0, auth_repository_1.findAllUsers)();
};
exports.getUsersService = getUsersService;
