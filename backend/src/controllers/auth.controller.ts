
import { Request, Response } from 'express';
import bcrypt from 'bcrypt';
import pool from '../config/db';
import crypto from 'crypto';

const ADMIN_EMAIL = 'admin@findit.test';
const STUDENT_EMAIL_SUFFIX = '@students.riphah.edu.pk';

// REGISTER
export const register = async (req: Request, res: Response) => {
  try {
    const { name, email, password } = req.body;

    if (!name || !email || !password) {
      return res.status(400).json({
        success: false,
        message: 'All fields are required',
      });
    }

    const cleanName = String(name).trim();
    const cleanEmail = String(email).trim().toLowerCase();
    const cleanPassword = String(password);

    if (!cleanName || !cleanEmail) {
      return res.status(400).json({
        success: false,
        message: 'Name and email cannot be empty',
      });
    }

    // Admin account cannot be created through registration
    if (cleanEmail === ADMIN_EMAIL) {
      return res.status(403).json({
        success: false,
        message: 'Admin account cannot be registered',
      });
    }

    // Only Riphah student emails are allowed
    if (!cleanEmail.endsWith(STUDENT_EMAIL_SUFFIX)) {
      return res.status(400).json({
        success: false,
        message: 'Please use your Riphah student email',
      });
    }

    if (cleanPassword.length < 6) {
      return res.status(400).json({
        success: false,
        message: 'Password must be at least 6 characters',
      });
    }

    const [existing]: any = await pool.execute(
      'SELECT id FROM users WHERE email = ? LIMIT 1',
      [cleanEmail]
    );

    if (existing.length > 0) {
      return res.status(409).json({
        success: false,
        message: 'Email already exists',
      });
    }

    const hashedPassword = await bcrypt.hash(cleanPassword, 10);

    // Registration always creates a student.
    // The role sent by the client is intentionally ignored.
    const [result]: any = await pool.execute(
      `INSERT INTO users
       (name, email, password, role, is_active)
       VALUES (?, ?, ?, 'student', 1)`,
      [cleanName, cleanEmail, hashedPassword]
    );

    return res.status(201).json({
      success: true,
      message: 'Registration successful',
      user: {
        id: result.insertId,
        name: cleanName,
        email: cleanEmail,
        role: 'student',
        is_active: 1,
      },
    });

  } catch (error) {
    console.error('Register Error:', error);

    return res.status(500).json({
      success: false,
      message: 'Registration failed',
    });
  }
};


// LOGIN
export const login = async (req: Request, res: Response) => {
  try {
    const { email, password } = req.body;

    if (!email || !password) {
      return res.status(400).json({
        success: false,
        message: 'Email and password are required',
      });
    }

    const cleanEmail = String(email).trim().toLowerCase();
    const cleanPassword = String(password);

    const [rows]: any = await pool.execute(
      `SELECT id, name, email, password, role, is_active
       FROM users
       WHERE email = ?
       LIMIT 1`,
      [cleanEmail]
    );

    if (rows.length === 0) {
      return res.status(401).json({
        success: false,
        message: 'Invalid email or password',
      });
    }

    const user = rows[0];

    if (Number(user.is_active) !== 1) {
      return res.status(403).json({
        success: false,
        message: 'Account is inactive',
      });
    }

    // Enforce the single allowed Admin account
    if (
      user.role === 'admin' &&
      cleanEmail !== ADMIN_EMAIL
    ) {
      return res.status(403).json({
        success: false,
        message: 'This admin account is not allowed',
      });
    }

    // The official Admin email must have the admin role
    if (
      cleanEmail === ADMIN_EMAIL &&
      user.role !== 'admin'
    ) {
      return res.status(403).json({
        success: false,
        message: 'Invalid admin account configuration',
      });
    }

    // All student accounts must use the university email
    if (
      user.role === 'student' &&
      !cleanEmail.endsWith(STUDENT_EMAIL_SUFFIX)
    ) {
      return res.status(403).json({
        success: false,
        message: 'Please use your Riphah student email',
      });
    }

    // Reject any unexpected role
    if (user.role !== 'admin' && user.role !== 'student') {
      return res.status(403).json({
        success: false,
        message: 'Invalid account role',
      });
    }

    // Support old plain-text passwords during migration
    const isHashed = /^\$2[aby]\$/.test(user.password);

    const passwordValid = isHashed
      ? await bcrypt.compare(cleanPassword, user.password)
      : cleanPassword === user.password;

    if (!passwordValid) {
      return res.status(401).json({
        success: false,
        message: 'Invalid email or password',
      });
    }

    // Upgrade old plain-text passwords to bcrypt
    if (!isHashed) {
      const newHash = await bcrypt.hash(cleanPassword, 10);

      await pool.execute(
        'UPDATE users SET password = ? WHERE id = ?',
        [newHash, user.id]
      );
    }

    return res.status(200).json({
      success: true,
      message: 'Login successful',
      user: {
        id: user.id,
        name: user.name,
        email: user.email,
        role: user.role,
        is_active: user.is_active,
      },
    });

  } catch (error) {
    console.error('Login Error:', error);

    return res.status(500).json({
      success: false,
      message: 'Login failed',
    });
  }
};

// FORGOT PASSWORD - DEMO API
export const forgotPassword = async (
  req: Request,
  res: Response
) => {
  try {
    const cleanEmail = String(req.body.email || '')
      .trim()
      .toLowerCase();

    if (!cleanEmail) {
      return res.status(400).json({
        success: false,
        message: 'Email is required',
      });
    }

    const [users]: any = await pool.execute(
      'SELECT id, email FROM users WHERE email = ? LIMIT 1',
      [cleanEmail]
    );

    if (users.length === 0) {
      return res.status(404).json({
        success: false,
        message: 'Account not found',
      });
    }

    // Generate a secure 6-digit demo code
    const code = crypto.randomInt(100000, 1000000).toString();

    const codeHash = crypto
      .createHash('sha256')
      .update(code)
      .digest('hex');

    // Remove previous reset codes for this email
    await pool.execute(
      'DELETE FROM password_reset_tokens WHERE email = ?',
      [cleanEmail]
    );

    // Code expires after 10 minutes
    await pool.execute(
      `INSERT INTO password_reset_tokens
       (email, code_hash, expires_at)
       VALUES (?, ?, DATE_ADD(NOW(), INTERVAL 10 MINUTE))`,
      [cleanEmail, codeHash]
    );

    return res.status(200).json({
      success: true,
      message: 'Demo reset code generated successfully',
      demoCode: code,
      expiresInMinutes: 10,
    });

  } catch (error) {
    console.error('Forgot Password Error:', error);

    return res.status(500).json({
      success: false,
      message: 'Could not generate reset code',
    });
  }
};


// RESET PASSWORD - DEMO API
export const resetPassword = async (
  req: Request,
  res: Response
) => {
  try {
    const cleanEmail = String(req.body.email || '')
      .trim()
      .toLowerCase();

    const code = String(req.body.code || '').trim();
    const newPassword = String(req.body.newPassword || '');

    if (!cleanEmail || !code || !newPassword) {
      return res.status(400).json({
        success: false,
        message: 'Email, code and new password are required',
      });
    }

    if (!/^\d{6}$/.test(code)) {
      return res.status(400).json({
        success: false,
        message: 'Invalid verification code',
      });
    }

    if (newPassword.length < 6) {
      return res.status(400).json({
        success: false,
        message: 'Password must be at least 6 characters',
      });
    }

    const [tokens]: any = await pool.execute(
      `SELECT id, code_hash
       FROM password_reset_tokens
       WHERE email = ?
         AND expires_at > NOW()
       ORDER BY created_at DESC
       LIMIT 1`,
      [cleanEmail]
    );

    if (tokens.length === 0) {
      return res.status(400).json({
        success: false,
        message: 'Code is invalid or expired',
      });
    }

    const submittedHash = crypto
      .createHash('sha256')
      .update(code)
      .digest('hex');

    const storedHash = String(tokens[0].code_hash);

    const submittedBuffer = Buffer.from(submittedHash, 'hex');
    const storedBuffer = Buffer.from(storedHash, 'hex');

    if (
      submittedBuffer.length !== storedBuffer.length ||
      !crypto.timingSafeEqual(submittedBuffer, storedBuffer)
    ) {
      return res.status(400).json({
        success: false,
        message: 'Incorrect verification code',
      });
    }

    const hashedPassword = await bcrypt.hash(newPassword, 10);

    await pool.execute(
      'UPDATE users SET password = ? WHERE email = ?',
      [hashedPassword, cleanEmail]
    );

    // Code can only be used once
    await pool.execute(
      'DELETE FROM password_reset_tokens WHERE email = ?',
      [cleanEmail]
    );

    return res.status(200).json({
      success: true,
      message: 'Password reset successfully',
    });

  } catch (error) {
    console.error('Reset Password Error:', error);

    return res.status(500).json({
      success: false,
      message: 'Could not reset password',
    });
  }
};

