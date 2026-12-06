
import { Request, Response } from 'express';
import pool from '../config/db';

// GET ACTIVE CATEGORIES
export const getActiveCategories = async (
  req: Request,
  res: Response
) => {
  try {
    const [rows]: any = await pool.execute(
      `SELECT id, name, emoji, is_active
       FROM categories
       WHERE is_active = 1
       ORDER BY id ASC`
    );

    return res.status(200).json({
      success: true,
      categories: rows,
    });

  } catch (error) {
    console.error('Get Categories Error:', error);

    return res.status(500).json({
      success: false,
      message: 'Failed to fetch categories',
    });
  }
};
