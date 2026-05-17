"use strict";
var __importDefault = (this && this.__importDefault) || function (mod) {
    return (mod && mod.__esModule) ? mod : { "default": mod };
};
Object.defineProperty(exports, "__esModule", { value: true });
const dotenv_1 = __importDefault(require("dotenv"));
const app_1 = __importDefault(require("./app"));
const queue_routes_1 = __importDefault(require("./routes/queue.routes"));
dotenv_1.default.config();
app_1.default.use("/api/queue", queue_routes_1.default);
const PORT = process.env.PORT || 3000;
app_1.default.listen(PORT, () => {
    console.log(`Server running on port ${PORT}`);
});
