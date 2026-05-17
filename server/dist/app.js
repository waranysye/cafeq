"use strict";
var __importDefault = (this && this.__importDefault) || function (mod) {
    return (mod && mod.__esModule) ? mod : { "default": mod };
};
Object.defineProperty(exports, "__esModule", { value: true });
const express_1 = __importDefault(require("express"));
// @ts-ignore
const cors_1 = __importDefault(require("cors"));
const auth_routes_1 = __importDefault(require("./routes/auth.routes"));
const home_routes_1 = __importDefault(require("./routes/home.routes"));
const menu_routes_1 = __importDefault(require("./routes/menu.routes"));
const queue_routes_1 = __importDefault(require("./routes/queue.routes"));
const branches_routes_1 = __importDefault(require("./routes/branches.routes"));
const table_routes_1 = __importDefault(require("./routes/table.routes"));
const reservation_routes_1 = __importDefault(require("./routes/reservation.routes"));
const order_routes_1 = __importDefault(require("./routes/order.routes"));
const app = (0, express_1.default)();
app.use((0, cors_1.default)());
app.use(express_1.default.json());
app.use('/api/auth', auth_routes_1.default);
app.use('/api/home', home_routes_1.default);
app.use('/api/menu', menu_routes_1.default);
app.use('/api/queue', queue_routes_1.default);
app.use('/api/branches', branches_routes_1.default);
app.use('/api/tables', table_routes_1.default);
app.use('/api/reservations', reservation_routes_1.default);
app.use('/api/orders', order_routes_1.default);
exports.default = app;
