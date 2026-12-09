
import 'dotenv/config';
import app from './app';
import { testConnection } from './config/db';

const PORT = Number(process.env.PORT) || 3000;

const startServer = async () => {
  try {
    console.log('Connecting to Aiven Database...');

    await testConnection();

    console.log('Database connection successful!');

    app.listen(PORT, () => {
      console.log(`Find It API is running on port ${PORT}`);
      console.log(`Local URL: http://localhost:${PORT}`);
    });
  } catch (error) {
    console.error('Server startup failed:', error);
    process.exit(1);
  }
};

startServer();
