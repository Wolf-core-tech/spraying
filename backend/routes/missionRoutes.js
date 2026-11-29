const express = require('express');
const router = express.Router();
const missionController = require('../controllers/missionController');

router.get('/', missionController.getMissions);
router.post('/', missionController.createMission);
router.post('/:missionId/farmers/:farmerId/log', missionController.submitFarmerLog);

module.exports = router;
