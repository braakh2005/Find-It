
import { Request, Response } from 'express';
import pool from '../config/db';

// Shared query used to return reports in the Flutter model format.
const reportSelect = `
  SELECT
    r.id,
    r.title,
    r.type,
    r.category_id,
    c.name AS category,
    r.location,
    r.report_date,
    r.report_time,
    r.description,
    r.emoji,
    r.image_url,
    r.owner_id,
    u.name AS owner_name,
    u.email AS owner_email,
    r.status,
    r.handed_over_to,
    recipient.email AS handed_over_to_email
  FROM reports r
  INNER JOIN categories c ON c.id = r.category_id
  INNER JOIN users u ON u.id = r.owner_id
  LEFT JOIN users recipient ON recipient.id = r.handed_over_to
`;

// GET /api/reports
export const getAllReports = async (req: Request, res: Response) => {
  try {
    const [rows]: any = await pool.execute(`
      ${reportSelect}
      WHERE r.status NOT IN ('Hidden', 'Rejected')
      ORDER BY r.created_at DESC
    `);

    return res.status(200).json({
      success: true,
      reports: rows,
    });
  } catch (error) {
    console.error('Get All Reports Error:', error);
    return res.status(500).json({
      success: false,
      message: 'Failed to fetch reports',
    });
  }
};

// GET /api/reports/owner/:email
export const getReportsByOwner = async (
  req: Request,
  res: Response
) => {
  try {
    const email = String(req.params.email).trim().toLowerCase();

    const [rows]: any = await pool.execute(
      `
        ${reportSelect}
        WHERE LOWER(u.email) = ?
        ORDER BY r.created_at DESC
      `,
      [email]
    );

    return res.status(200).json({
      success: true,
      reports: rows,
    });
  } catch (error) {
    console.error('Get Reports By Owner Error:', error);
    return res.status(500).json({
      success: false,
      message: 'Failed to fetch user reports',
    });
  }
};

// GET /api/reports/:id
export const getReportById = async (
  req: Request,
  res: Response
) => {
  try {
    const id = Number(req.params.id);

    if (!Number.isInteger(id) || id <= 0) {
      return res.status(400).json({
        success: false,
        message: 'Invalid report ID',
      });
    }

    const [rows]: any = await pool.execute(
      `
        ${reportSelect}
        WHERE r.id = ?
        LIMIT 1
      `,
      [id]
    );

    if (rows.length === 0) {
      return res.status(404).json({
        success: false,
        message: 'Report not found',
      });
    }

    return res.status(200).json({
      success: true,
      report: rows[0],
    });
  } catch (error) {
    console.error('Get Report By ID Error:', error);
    return res.status(500).json({
      success: false,
      message: 'Failed to fetch report',
    });
  }
};

// GET /api/reports/:id/found-by
export const getFoundByEmails = async (
  req: Request,
  res: Response
) => {
  try {
    const id = Number(req.params.id);

    if (!Number.isInteger(id) || id <= 0) {
      return res.status(400).json({
        success: false,
        message: 'Invalid report ID',
      });
    }

    const [rows]: any = await pool.execute(
      `
        SELECT u.email
        FROM claims cl
        INNER JOIN users u ON u.id = cl.student_id
        WHERE cl.report_id = ?
          AND cl.claim_type = 'FOUND'
          AND cl.claim_status != 'Rejected'
        ORDER BY cl.created_at ASC
      `,
      [id]
    );

    return res.status(200).json({
      success: true,
      emails: rows.map((row: any) => row.email),
    });
  } catch (error) {
    console.error('Get Found By Error:', error);
    return res.status(500).json({
      success: false,
      message: 'Failed to fetch found-by users',
    });
  }
};

// GET /api/reports/:id/claimed-by
export const getClaimedEmails = async (
  req: Request,
  res: Response
) => {
  try {
    const id = Number(req.params.id);

    if (!Number.isInteger(id) || id <= 0) {
      return res.status(400).json({
        success: false,
        message: 'Invalid report ID',
      });
    }

    const [rows]: any = await pool.execute(
      `
        SELECT u.email
        FROM claims cl
        INNER JOIN users u ON u.id = cl.student_id
        WHERE cl.report_id = ?
          AND cl.claim_type = 'CLAIM'
          AND cl.claim_status IN ('Pending', 'Approved', 'Completed')
        ORDER BY cl.created_at ASC
      `,
      [id]
    );

    return res.status(200).json({
      success: true,
      emails: rows.map((row: any) => row.email),
    });
  } catch (error) {
    console.error('Get Claimed Emails Error:', error);
    return res.status(500).json({
      success: false,
      message: 'Failed to fetch claimed users',
    });
  }
};

// GET /api/reports/user-name?email=...
export const getUserNameByEmail = async (
  req: Request,
  res: Response
) => {
  try {
    const email = String(req.query.email ?? '').trim().toLowerCase();

    if (!email) {
      return res.status(400).json({
        success: false,
        message: 'Email is required',
      });
    }

    const [rows]: any = await pool.execute(
      'SELECT name FROM users WHERE LOWER(email) = ? LIMIT 1',
      [email]
    );

    return res.status(200).json({
      success: true,
      name: rows.length > 0 ? rows[0].name : email,
    });
  } catch (error) {
    console.error('Get User Name Error:', error);
    return res.status(500).json({
      success: false,
      message: 'Failed to fetch user name',
    });
  }
};

export const createReport = async (
  req: Request,
  res: Response
) => {
  try {
    const {
      title,
      type,
      category,
      location,
      date,
      time,
      description,
      ownerEmail,
      imagePath,
    } = req.body;

    if (
      !title?.trim() ||
      !category?.trim() ||
      !location?.trim() ||
      !date ||
      !description?.trim() ||
      !ownerEmail ||
      !['LOST', 'FOUND'].includes(
        String(type).toUpperCase()
      )
    ) {
      return res.status(400).json({
        success: false,
        message: 'Invalid or missing report fields',
      });
    }

    const cleanEmail = String(ownerEmail).trim().toLowerCase();

    const [users]: any = await pool.execute(
      `SELECT id FROM users
       WHERE LOWER(email) = ?
         AND role = 'student'
         AND is_active = 1
       LIMIT 1`,
      [cleanEmail]
    );

    if (users.length === 0) {
      return res.status(403).json({
        success: false,
        message: 'Active student account required',
      });
    }

    const [categories]: any = await pool.execute(
      `SELECT id, emoji FROM categories
       WHERE name = ? AND is_active = 1
       LIMIT 1`,
      [String(category).trim()]
    );

    if (categories.length === 0) {
      return res.status(400).json({
        success: false,
        message: 'Invalid category',
      });
    }

    const userId = users[0].id;
    const categoryId = categories[0].id;
    const emoji = categories[0].emoji || '📦';

    const [result]: any = await pool.execute(
      `INSERT INTO reports (
        title, type, category_id, location,
        report_date, report_time, description,
        emoji, image_url, owner_id, status
      )
      VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, 'Active')`,
      [
        String(title).trim(),
        String(type).toUpperCase(),
        categoryId,
        String(location).trim(),
        date,
        time || '',
        String(description).trim(),
        emoji,
        imagePath?.trim() || null,
        userId,
      ]
    );

    return res.status(201).json({
      success: true,
      message: 'Report created successfully',
      reportId: result.insertId,
    });

  } catch (error) {
    console.error('Create Report Error:', error);

    return res.status(500).json({
      success: false,
      message: 'Failed to create report',
    });
  }
};

// Helper: find an active student by email.
const findActiveStudent = async (email: string) => {
  const [rows]: any = await pool.execute(
    `SELECT id FROM users
     WHERE LOWER(email) = ?
       AND role = 'student'
       AND is_active = 1
     LIMIT 1`,
    [String(email).trim().toLowerCase()]
  );

  return rows.length ? rows[0].id : null;
};

// POST /api/reports/:id/found-by
export const markLostItemFound = async (
  req: Request,
  res: Response
) => {
  try {
    const id = Number(req.params.id);
    const email = req.body.currentUserEmail;

    if (!Number.isInteger(id) || id <= 0 || !email) {
      return res.status(400).json({
        success: false,
        message: 'Invalid report ID or email',
      });
    }

    const userId = await findActiveStudent(email);

    if (!userId) {
      return res.status(403).json({
        success: false,
        message: 'Active student account required',
      });
    }

    const [reports]: any = await pool.execute(
      `SELECT owner_id, type, status
       FROM reports WHERE id = ? LIMIT 1`,
      [id]
    );

    if (
      !reports.length ||
      reports[0].type !== 'LOST' ||
      reports[0].status !== 'Active' ||
      String(reports[0].owner_id) === String(userId)
    ) {
      return res.status(400).json({
        success: false,
        message: 'This report cannot be marked as found',
      });
    }

    const [existing]: any = await pool.execute(
      `SELECT id FROM claims
       WHERE report_id = ? AND student_id = ?
         AND claim_type = 'FOUND'
         AND claim_status != 'Rejected'
       LIMIT 1`,
      [id, userId]
    );

    if (existing.length) {
      return res.status(409).json({
        success: false,
        message: 'You already submitted this request',
      });
    }

    await pool.execute(
      `INSERT INTO claims
       (report_id, student_id, claim_type, claim_status)
       VALUES (?, ?, 'FOUND', 'Pending')`,
      [id, userId]
    );

    return res.status(201).json({
      success: true,
      message: 'Found report submitted successfully',
    });
  } catch (error) {
    console.error('Mark Lost Item Found Error:', error);
    return res.status(500).json({
      success: false,
      message: 'Failed to submit found report',
    });
  }
};

// POST /api/reports/:id/claim
export const claimFoundItem = async (
  req: Request,
  res: Response
) => {
  try {
    const id = Number(req.params.id);
    const email = req.body.currentUserEmail;

    if (!Number.isInteger(id) || id <= 0 || !email) {
      return res.status(400).json({
        success: false,
        message: 'Invalid report ID or email',
      });
    }

    const userId = await findActiveStudent(email);

    if (!userId) {
      return res.status(403).json({
        success: false,
        message: 'Active student account required',
      });
    }

    const [reports]: any = await pool.execute(
      `SELECT owner_id, type, status
       FROM reports WHERE id = ? LIMIT 1`,
      [id]
    );

    if (
      !reports.length ||
      reports[0].type !== 'FOUND' ||
      reports[0].status !== 'Active' ||
      String(reports[0].owner_id) === String(userId)
    ) {
      return res.status(400).json({
        success: false,
        message: 'This item cannot be claimed',
      });
    }

    const [existing]: any = await pool.execute(
      `SELECT id FROM claims
       WHERE report_id = ? AND student_id = ?
         AND claim_type = 'CLAIM'
         AND claim_status != 'Rejected'
       LIMIT 1`,
      [id, userId]
    );

    if (existing.length) {
      return res.status(409).json({
        success: false,
        message: 'You already claimed this item',
      });
    }

    await pool.execute(
      `INSERT INTO claims
       (report_id, student_id, claim_type, claim_status)
       VALUES (?, ?, 'CLAIM', 'Pending')`,
      [id, userId]
    );

    return res.status(201).json({
      success: true,
      message: 'Claim submitted successfully',
    });
  } catch (error) {
    console.error('Claim Found Item Error:', error);
    return res.status(500).json({
      success: false,
      message: 'Failed to submit claim',
    });
  }
};

// PATCH /api/reports/:id/returned
export const markLostItemReturned = async (
  req: Request,
  res: Response
) => {
  try {
    const id = Number(req.params.id);
    const email = req.body.currentUserEmail;

    if (!Number.isInteger(id) || id <= 0 || !email) {
      return res.status(400).json({
        success: false,
        message: 'Invalid report ID or email',
      });
    }

    const userId = await findActiveStudent(email);

    if (!userId) {
      return res.status(403).json({
        success: false,
        message: 'Active student account required',
      });
    }

    const [result]: any = await pool.execute(
      `UPDATE reports
       SET status = 'Returned'
       WHERE id = ? AND owner_id = ?
         AND type = 'LOST' AND status = 'Active'`,
      [id, userId]
    );

    if (!result.affectedRows) {
      return res.status(400).json({
        success: false,
        message: 'Report cannot be marked as returned',
      });
    }

    return res.status(200).json({
      success: true,
      message: 'Item marked as returned',
    });
  } catch (error) {
    console.error('Mark Returned Error:', error);
    return res.status(500).json({
      success: false,
      message: 'Failed to update report',
    });
  }
};

// PATCH /api/reports/:id/handed-over
export const markFoundItemHandedOver = async (
  req: Request,
  res: Response
) => {
  const connection = await pool.getConnection();

  try {
    const id = Number(req.params.id);
    const currentUserEmail = String(req.body.currentUserEmail || '')
      .trim()
      .toLowerCase();
    const recipientEmail = String(req.body.recipientEmail || '')
      .trim()
      .toLowerCase();

    if (
      !Number.isInteger(id) ||
      id <= 0 ||
      !currentUserEmail ||
      !recipientEmail
    ) {
      return res.status(400).json({
        success: false,
        message: 'Invalid input',
      });
    }

    await connection.beginTransaction();

    const [owners]: any = await connection.execute(
      `SELECT id FROM users
       WHERE LOWER(email) = ?
       AND role = 'student'
       AND is_active = 1
       LIMIT 1`,
      [currentUserEmail]
    );

    const [recipients]: any = await connection.execute(
      `SELECT id FROM users
       WHERE LOWER(email) = ?
       AND role = 'student'
       AND is_active = 1
       LIMIT 1`,
      [recipientEmail]
    );

    if (!owners.length || !recipients.length) {
      await connection.rollback();
      return res.status(404).json({
        success: false,
        message: 'Student not found or inactive',
      });
    }

    const ownerId = owners[0].id;
    const recipientId = recipients[0].id;

    const [reports]: any = await connection.execute(
      `SELECT id FROM reports
       WHERE id = ?
       AND owner_id = ?
       AND type = 'FOUND'
       AND status = 'Active'
       LIMIT 1`,
      [id, ownerId]
    );

    if (!reports.length) {
      await connection.rollback();
      return res.status(400).json({
        success: false,
        message: 'Report not found or cannot be handed over',
      });
    }

    const [claims]: any = await connection.execute(
      `SELECT id FROM claims
       WHERE report_id = ?
       AND student_id = ?
       AND claim_type = 'CLAIM'
       AND claim_status IN ('Pending', 'Approved')
       LIMIT 1`,
      [id, recipientId]
    );

    if (!claims.length) {
      await connection.rollback();
      return res.status(400).json({
        success: false,
        message: 'No valid claim found for this student',
      });
    }

    await connection.execute(
      `UPDATE reports
       SET status = 'Handed Over',
           handed_over_to = ?
       WHERE id = ?`,
      [recipientId, id]
    );

    await connection.execute(
      `UPDATE claims
       SET claim_status = 'Completed'
       WHERE id = ?`,
      [claims[0].id]
    );

    await connection.execute(
      `UPDATE claims
       SET claim_status = 'Rejected'
       WHERE report_id = ?
       AND claim_type = 'CLAIM'
       AND id != ?
       AND claim_status IN ('Pending', 'Approved')`,
      [id, claims[0].id]
    );

    await connection.commit();

    return res.status(200).json({
      success: true,
      message: 'Item handed over successfully',
    });
  } catch (error) {
    await connection.rollback();
    console.error('markFoundItemHandedOver error:', error);

    return res.status(500).json({
      success: false,
      message: 'Server error',
    });
  } finally {
    connection.release();
  }
};

// PATCH /api/reports/:id
export const updateReportInDatabase = async (
  req: Request,
  res: Response
) => {
  try {
    const id = Number(req.params.id);
    const currentUserEmail = String(req.body.currentUserEmail || '')
      .trim()
      .toLowerCase();

    const { title, description, location, category } = req.body;

    if (
      !Number.isInteger(id) ||
      id <= 0 ||
      !currentUserEmail ||
      !title?.trim() ||
      !description?.trim() ||
      !location?.trim() ||
      !category?.trim()
    ) {
      return res.status(400).json({
        success: false,
        message: 'Invalid input',
      });
    }

    const [users]: any = await pool.execute(
      `SELECT id FROM users
       WHERE LOWER(email) = ?
       AND role = 'student'
       AND is_active = 1
       LIMIT 1`,
      [currentUserEmail]
    );

    if (!users.length) {
      return res.status(403).json({
        success: false,
        message: 'Active student account required',
      });
    }

    const [categories]: any = await pool.execute(
      `SELECT id FROM categories
       WHERE LOWER(name) = LOWER(?)
       AND is_active = 1
       LIMIT 1`,
      [category.trim()]
    );

    if (!categories.length) {
      return res.status(400).json({
        success: false,
        message: 'Invalid category',
      });
    }

    const [result]: any = await pool.execute(
      `UPDATE reports
       SET title = ?,
           description = ?,
           location = ?,
           category_id = ?
       WHERE id = ?
       AND owner_id = ?
       AND status = 'Active'`,
      [
        title.trim(),
        description.trim(),
        location.trim(),
        categories[0].id,
        id,
        users[0].id,
      ]
    );

    if (result.affectedRows === 0) {
      return res.status(404).json({
        success: false,
        message: 'Report not found or cannot be edited',
      });
    }

    return res.status(200).json({
      success: true,
      message: 'Report updated successfully',
    });
  } catch (error) {
    console.error('updateReportInDatabase error:', error);
    return res.status(500).json({
      success: false,
      message: 'Server error',
    });
  }
};

// DELETE /api/reports/:id
export const deleteReportFromDatabase = async (
  req: Request,
  res: Response
) => {
  const connection = await pool.getConnection();

  try {
    const id = Number(req.params.id);
    const email = String(req.body.currentUserEmail || '')
      .trim()
      .toLowerCase();

    if (!Number.isInteger(id) || id <= 0 || !email) {
      return res.status(400).json({
        success: false,
        message: 'Invalid input',
      });
    }

    const [users]: any = await connection.execute(
      `SELECT id FROM users
       WHERE LOWER(email) = ?
       AND role = 'student'
       AND is_active = 1
       LIMIT 1`,
      [email]
    );

    if (!users.length) {
      return res.status(403).json({
        success: false,
        message: 'Active student account required',
      });
    }

    await connection.beginTransaction();

    const [reports]: any = await connection.execute(
      `SELECT id FROM reports
       WHERE id = ?
       AND owner_id = ?
       LIMIT 1`,
      [id, users[0].id]
    );

    if (!reports.length) {
      await connection.rollback();
      return res.status(404).json({
        success: false,
        message: 'Report not found or you do not own it',
      });
    }

    await connection.execute(
      `DELETE FROM claims WHERE report_id = ?`,
      [id]
    );

    await connection.execute(
      `DELETE FROM reports WHERE id = ? AND owner_id = ?`,
      [id, users[0].id]
    );

    await connection.commit();

    return res.status(200).json({
      success: true,
      message: 'Report deleted successfully',
    });
  } catch (error) {
    await connection.rollback();
    console.error('deleteReportFromDatabase error:', error);

    return res.status(500).json({
      success: false,
      message: 'Server error',
    });
  } finally {
    connection.release();
  }
};

// GET /api/reports/admin/claims?adminEmail=...
export const getAllClaimsFromDatabase = async (
  req: Request,
  res: Response
) => {
  try {
    const adminEmail = String(req.query.adminEmail || '')
      .trim()
      .toLowerCase();

    if (!adminEmail) {
      return res.status(400).json({
        success: false,
        message: 'Admin email is required',
      });
    }

    const [admins]: any = await pool.execute(
      `SELECT id FROM users
       WHERE LOWER(email) = ?
       AND role = 'admin'
       AND is_active = 1
       LIMIT 1`,
      [adminEmail]
    );

    if (!admins.length) {
      return res.status(403).json({
        success: false,
        message: 'Admin access required',
      });
    }

    const [claims]: any = await pool.execute(
      `SELECT
        cl.id AS claim_id,
        cl.report_id,
        cl.student_id,
        cl.claim_type,
        cl.claim_status,
        cl.created_at,
        r.title AS report_title,
        r.type AS report_type,
        r.location,
        r.status AS report_status,
        u.name AS student_name,
        u.email AS student_email
       FROM claims cl
       JOIN reports r ON r.id = cl.report_id
       JOIN users u ON u.id = cl.student_id
       ORDER BY cl.created_at DESC`
    );

    return res.status(200).json({
      success: true,
      data: claims,
    });
  } catch (error) {
    console.error('getAllClaimsFromDatabase error:', error);
    return res.status(500).json({
      success: false,
      message: 'Server error',
    });
  }
};

// PATCH /api/reports/admin/claims/:claimId
export const adminUpdateClaimStatus = async (
  req: Request,
  res: Response
) => {
  try {
    const claimId = Number(req.params.claimId);
    const adminEmail = String(req.body.adminEmail || '')
      .trim()
      .toLowerCase();
    const newStatus = String(req.body.newStatus || '');

    if (
      !Number.isInteger(claimId) ||
      claimId <= 0 ||
      !adminEmail ||
      !['Approved', 'Rejected'].includes(newStatus)
    ) {
      return res.status(400).json({
        success: false,
        message: 'Invalid input',
      });
    }

    const [admins]: any = await pool.execute(
      `SELECT id FROM users
       WHERE LOWER(email) = ?
       AND role = 'admin'
       AND is_active = 1
       LIMIT 1`,
      [adminEmail]
    );

    if (!admins.length) {
      return res.status(403).json({
        success: false,
        message: 'Admin access required',
      });
    }

    const [result]: any = await pool.execute(
      `UPDATE claims
       SET claim_status = ?
       WHERE id = ?
       AND claim_status = 'Pending'`,
      [newStatus, claimId]
    );

    if (result.affectedRows === 0) {
      return res.status(404).json({
        success: false,
        message: 'Pending claim not found',
      });
    }

    return res.status(200).json({
      success: true,
      message: `Claim ${newStatus.toLowerCase()} successfully`,
    });
  } catch (error) {
    console.error('adminUpdateClaimStatus error:', error);
    return res.status(500).json({
      success: false,
      message: 'Server error',
    });
  }
};

// GET /api/reports/admin/students?adminEmail=...
export const getStudentsFromDatabase = async (
  req: Request,
  res: Response
) => {
  try {
    const adminEmail = String(req.query.adminEmail || '')
      .trim()
      .toLowerCase();

    if (!adminEmail) {
      return res.status(400).json({
        success: false,
        message: 'Admin email is required',
      });
    }

    const [admins]: any = await pool.execute(
      `SELECT id FROM users
       WHERE LOWER(email) = ?
       AND role = 'admin'
       AND is_active = 1
       LIMIT 1`,
      [adminEmail]
    );

    if (!admins.length) {
      return res.status(403).json({
        success: false,
        message: 'Admin access required',
      });
    }

    const [students]: any = await pool.execute(
      `SELECT id, name, email, is_active, created_at
       FROM users
       WHERE role = 'student'
       ORDER BY created_at DESC`
    );

    return res.status(200).json({
      success: true,
      data: students,
    });
  } catch (error) {
    console.error('getStudentsFromDatabase error:', error);
    return res.status(500).json({
      success: false,
      message: 'Server error',
    });
  }
};

// PATCH /api/reports/admin/students/:email/status
export const adminSetStudentActiveInDatabase = async (
  req: Request,
  res: Response
) => {
  try {
    const adminEmail = String(req.body.adminEmail || '')
      .trim()
      .toLowerCase();

    const studentEmail = String(req.params.email || '')
      .trim()
      .toLowerCase();

    const isActive = req.body.isActive;

    if (
      !adminEmail ||
      !studentEmail ||
      typeof isActive !== 'boolean'
    ) {
      return res.status(400).json({
        success: false,
        message: 'Invalid input',
      });
    }

    const [admins]: any = await pool.execute(
      `SELECT id FROM users
       WHERE LOWER(email) = ?
       AND role = 'admin'
       AND is_active = 1
       LIMIT 1`,
      [adminEmail]
    );

    if (!admins.length) {
      return res.status(403).json({
        success: false,
        message: 'Admin access required',
      });
    }

    const [result]: any = await pool.execute(
      `UPDATE users
       SET is_active = ?
       WHERE LOWER(email) = ?
       AND role = 'student'`,
      [isActive ? 1 : 0, studentEmail]
    );

    if (result.affectedRows === 0) {
      return res.status(404).json({
        success: false,
        message: 'Student not found',
      });
    }

    return res.status(200).json({
      success: true,
      message: isActive
        ? 'Student activated successfully'
        : 'Student deactivated successfully',
    });
  } catch (error) {
    console.error('adminSetStudentActiveInDatabase error:', error);
    return res.status(500).json({
      success: false,
      message: 'Server error',
    });
  }
};
// Helper: verify active admin account.
const findActiveAdmin = async (email: string) => {
  const [rows]: any = await pool.execute(
    `SELECT id FROM users
     WHERE LOWER(email) = ?
       AND role = 'admin'
       AND is_active = 1
     LIMIT 1`,
    [String(email).trim().toLowerCase()]
  );

  return rows.length > 0;
};

// GET /api/reports/admin/reports?adminEmail=...
export const getAdminReports = async (
  req: Request,
  res: Response
) => {
  try {
    const adminEmail = String(req.query.adminEmail || '')
      .trim()
      .toLowerCase();

    if (!adminEmail || !(await findActiveAdmin(adminEmail))) {
      return res.status(403).json({
        success: false,
        message: 'Admin access required',
      });
    }

    // Include ALL statuses for the admin, including Hidden and Rejected.
    const [rows]: any = await pool.execute(`
      SELECT
        r.id,
        r.title,
        r.type,
        r.category_id,
        c.name AS category,
        r.location,
        r.description,
        r.emoji,
        r.status AS reportStatus,
        u.name AS reportedBy,
        u.email AS ownerEmail
      FROM reports r
      LEFT JOIN categories c ON c.id = r.category_id
      LEFT JOIN users u ON u.id = r.owner_id
      ORDER BY r.created_at DESC
    `);

    return res.status(200).json({
      success: true,
      reports: rows,
    });
  } catch (error) {
    console.error('Get Admin Reports Error:', error);
    return res.status(500).json({
      success: false,
      message: 'Failed to fetch admin reports',
    });
  }
};

// DELETE /api/reports/admin/reports/:id
export const adminDeleteReport = async (
  req: Request,
  res: Response
) => {
  const connection = await pool.getConnection();

  try {
    const id = Number(req.params.id);
    const adminEmail = String(req.body.adminEmail || '')
      .trim()
      .toLowerCase();

    if (!Number.isInteger(id) || id <= 0 || !adminEmail) {
      return res.status(400).json({
        success: false,
        message: 'Invalid report ID or admin email',
      });
    }

    const [admins]: any = await connection.execute(
      `SELECT id FROM users
       WHERE LOWER(email) = ?
         AND role = 'admin'
         AND is_active = 1
       LIMIT 1`,
      [adminEmail]
    );

    if (!admins.length) {
      return res.status(403).json({
        success: false,
        message: 'Admin access required',
      });
    }

    await connection.beginTransaction();

    const [reports]: any = await connection.execute(
      'SELECT id FROM reports WHERE id = ? LIMIT 1',
      [id]
    );

    if (!reports.length) {
      await connection.rollback();
      return res.status(404).json({
        success: false,
        message: 'Report not found',
      });
    }

    await connection.execute(
      'DELETE FROM claims WHERE report_id = ?',
      [id]
    );

    await connection.execute(
      'DELETE FROM reports WHERE id = ?',
      [id]
    );

    await connection.commit();

    return res.status(200).json({
      success: true,
      message: 'Report deleted successfully',
    });
  } catch (error) {
    await connection.rollback();
    console.error('Admin Delete Report Error:', error);
    return res.status(500).json({
      success: false,
      message: 'Failed to delete report',
    });
  } finally {
    connection.release();
  }
};

// PATCH /api/reports/admin/reports/:id/status
export const adminChangeReportStatus = async (
  req: Request,
  res: Response
) => {
  try {
    const id = Number(req.params.id);
    const adminEmail = String(req.body.adminEmail || '')
      .trim()
      .toLowerCase();
    const status = String(req.body.status || '');

    const allowedStatuses = [
      'Active',
      'Hidden',
      'Rejected',
      'Returned',
      'Handed Over',
    ];

    if (
      !Number.isInteger(id) ||
      id <= 0 ||
      !adminEmail ||
      !allowedStatuses.includes(status)
    ) {
      return res.status(400).json({
        success: false,
        message: 'Invalid input',
      });
    }

    const isAdmin = await findActiveAdmin(adminEmail);

    if (!isAdmin) {
      return res.status(403).json({
        success: false,
        message: 'Admin access required',
      });
    }

    const [result]: any = await pool.execute(
      'UPDATE reports SET status = ? WHERE id = ?',
      [status, id]
    );

    if (result.affectedRows === 0) {
      return res.status(404).json({
        success: false,
        message: 'Report not found',
      });
    }

    return res.status(200).json({
      success: true,
      message: `Report status updated to ${status}`,
    });
  } catch (error) {
    console.error('Admin Change Report Status Error:', error);
    return res.status(500).json({
      success: false,
      message: 'Failed to update report status',
    });
  }
};

