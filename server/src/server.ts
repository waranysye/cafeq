import dotenv from 'dotenv';
import app from './app';
import queueRoutes from "./routes/queue.routes";

dotenv.config();

app.use("/api/queue", queueRoutes);

const PORT = process.env.PORT || 3000;

app.listen(PORT, () => {
  console.log(`Server running on port ${PORT}`);
});