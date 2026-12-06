
import 'dotenv/config';
import express from 'express';
import cors from 'cors';
import { testConnection } from './config/db';
import authRoutes from './routes/auth.routes';
import categoryRoutes from './routes/category.routes';
import reportRoutes from './routes/report.routes';

const app = express();

app.use(cors());
app.use(express.json());

// Home
app.get('/', (req, res) => {
  res.json({
    success: true,
    message: 'Find It API is running',
  });
});

// Database Health
app.get('/api/health/db', async (req, res) => {
  try {
    await testConnection();

    res.status(200).json({
      success: true,
      message: 'Aiven Database Connected Successfully',
    });
  } catch (error) {
    console.error(error);

    res.status(500).json({
      success: false,
      message: 'Database Connection Failed',
    });
  }
});

// Authentication APIs
app.use('/api/auth', authRoutes);
app.use('/api/categories', categoryRoutes);
app.use('/api/reports', reportRoutes);
// Start Server
const PORT = Number(process.env.PORT) || 3000;

app.listen(PORT, '0.0.0.0', () => {
  console.log(`Find It API running on port ${PORT}`);
});
