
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

// Create a new report
router.post('/', createReport);
router.post('/:id/found-by', markLostItemFound);
router.post('/:id/claim', claimFoundItem);
router.patch('/:id/returned', markLostItemReturned);
// Get all reports
router.get('/', getAllReports);

// Get reports by owner email
router.get('/owner/:email', getReportsByOwner);

// Get user name by email
router.get('/user-name', getUserNameByEmail);

// Get users who found the item
router.get('/:id/found-by', getFoundByEmails);

// Get users who claimed the item
router.get('/:id/claimed-by', getClaimedEmails);

// Get report details by ID
router.patch('/:id', updateReportInDatabase);
router.delete('/:id', deleteReportFromDatabase);
router.get('/admin/claims', getAllClaimsFromDatabase);
router.patch('/admin/claims/:claimId', adminUpdateClaimStatus);
router.get('/admin/students', getStudentsFromDatabase);
router.patch('/admin/students/:email/status', adminSetStudentActiveInDatabase);
router.get('/admin/reports', getAdminReports);
router.delete('/admin/reports/:id', adminDeleteReport);
router.patch('/admin/reports/:id/status', adminChangeReportStatus);
router.get('/:id', getReportById);
router.patch('/:id/handed-over', markFoundItemHandedOver);


export default router;
