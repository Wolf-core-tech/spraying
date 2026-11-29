const express = require('express');
const router = express.Router();
const billingController = require('../controllers/billingController');

router.get('/overview', billingController.getMonthOverview);
router.post('/rate', billingController.updateRate);

module.exports = router;
