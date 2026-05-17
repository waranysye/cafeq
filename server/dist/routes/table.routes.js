"use strict";
Object.defineProperty(exports, "__esModule", { value: true });
const express_1 = require("express");
const table_controller_1 = require("../controllers/table.controller");
const router = (0, express_1.Router)();
router.get('/', table_controller_1.getTables);
router.put('/:id/status', table_controller_1.updateTableStatus);
exports.default = router;
