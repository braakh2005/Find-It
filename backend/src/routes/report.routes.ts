
import { Router } from 'express';

import {
  getAllReports,
  getReportsByOwner,
  getReportById,
  getFoundByEmails,
  getClaimedEmails,
  getUserNameByEmail,
  createReport,
  markLostItemFound,
  claimFoundItem,
  markLostItemReturned,
  markFoundItemHandedOver,
  updateReportInDatabase,
  deleteReportFromDatabase,
  getAllClaimsFromDatabase,
  adminUpdateClaimStatus,
  getStudentsFromDatabase,
  adminSetStudentActiveInDatabase,
  getAdminReports,
  adminDeleteReport,
  adminChangeReportStatus,
} from '../controllers/report.controller';

const router = Router();

// ==========================================
// REPORT CREATION
// ==========================================

router.post('/', createReport);

// ==========================================
// ADMIN ROUTES
// Keep these BEFORE dynamic :id routes.
// ==========================================

router.get('/admin/claims', getAllClaimsFromDatabase);

router.patch(
  '/admin/claims/:claimId',
  adminUpdateClaimStatus
);

router.get('/admin/students', getStudentsFromDatabase);

router.patch(
  '/admin/students/:email/status',
  adminSetStudentActiveInDatabase
);

router.get('/admin/reports', getAdminReports);

router.delete('/admin/reports/:id', adminDeleteReport);

router.patch(
  '/admin/reports/:id/status',
  adminChangeReportStatus
);

// ==========================================
// REPORT LIST AND OWNER ROUTES
// ==========================================

router.get('/', getAllReports);

router.get('/owner/:email', getReportsByOwner);

router.get('/user-name', getUserNameByEmail);

// ==========================================
// CLAIM AND FIND ROUTES
// ==========================================

router.post('/:id/found-by', markLostItemFound);

router.post('/:id/claim', claimFoundItem);

router.get('/:id/found-by', getFoundByEmails);

router.get('/:id/claimed-by', getClaimedEmails);

// ==========================================
// REPORT UPDATE AND DELETE
// ==========================================

router.patch('/:id/returned', markLostItemReturned);

router.patch('/:id/handed-over', markFoundItemHandedOver);

router.patch('/:id', updateReportInDatabase);

router.delete('/:id', deleteReportFromDatabase);

// ==========================================
// GET REPORT DETAILS BY ID
// Keep this near the end.
// ==========================================

router.get('/:id', getReportById);

export default router;
