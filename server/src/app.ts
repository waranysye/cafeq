import express from 'express';
// @ts-ignore
import cors from 'cors';

import authRoutes from './routes/auth.routes';
import homeRoutes from './routes/home.routes';
import menuRoutes from './routes/menu.routes';
import queueRoutes from './routes/queue.routes';
import branchesRoutes from './routes/branches.routes';
import tableRoutes from './routes/table.routes';
import reservationRoutes from './routes/reservation.routes';
import orderRoutes from './routes/order.routes';
import voucherRoutes from './routes/voucher.routes';
import notificationRoutes from './routes/notification.routes';

const app = express();

app.use(cors());
app.use(express.json());

app.use('/api/auth', authRoutes);
app.use('/api/home', homeRoutes);
app.use('/api/menu', menuRoutes);
app.use('/api/queue', queueRoutes);
app.use('/api/branches', branchesRoutes);
app.use('/api/tables', tableRoutes);
app.use('/api/reservations', reservationRoutes);
app.use('/api/orders', orderRoutes);
app.use('/api/vouchers', voucherRoutes);
app.use('/api/notifications', notificationRoutes);

export default app;