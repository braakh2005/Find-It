
import mysql from 'mysql2/promise';
import { readFileSync } from 'fs';
import path from 'path';

const caCertificate = readFileSync(
  path.resolve(process.cwd(), 'certs', 'ca.pem'),
  'utf8'
);

const pool = mysql.createPool({
  host: process.env.DB_HOST,
  port: Number(process.env.DB_PORT),
  user: process.env.DB_USER,
  password: process.env.DB_PASSWORD,
  database: process.env.DB_NAME,

  ssl: {
    ca: caCertificate,
    rejectUnauthorized: true,
  },

  waitForConnections: true,
  connectionLimit: 10,
  queueLimit: 0,
});

export const testConnection = async (): Promise<void> => {
  const connection = await pool.getConnection();

  try {
    console.log('Aiven Database Connected Successfully');
  } finally {
    connection.release();
  }
};

export default pool;
