const Mission = require('../models/Mission');
const User = require('../models/User');

// Get missions (optionally scoped to a pilot)
exports.getMissions = async (req, res) => {
  try {
    const query = {};
    if (req.query.pilotId) query.pilotId = req.query.pilotId;
    if (req.query.pilotEmail) {
      const pilot = await User.findOne({
        email: String(req.query.pilotEmail).trim().toLowerCase(),
        role: 'pilot',
      }).select('_id');
      if (!pilot) return res.json([]);
      query.pilotId = pilot._id;
    }
    if (req.query.status) query.status = req.query.status;

    const missions = await Mission.find(query).sort({ createdAt: -1 });
    res.json(missions);
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
};

// Create a new mission ticket
exports.createMission = async (req, res) => {
  try {
    const mission = await Mission.create(req.body);
    res.status(201).json(mission);
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
};

// Submit farmer spray log & geotag
exports.submitFarmerLog = async (req, res) => {
  try {
    const { missionId, farmerId } = req.params;
    const {
      completedAcres,
      completedTanks,
      geotagPhoto,
      status = 'completed',
      pendingReason,
    } = req.body;

    const mission = await Mission.findById(missionId);
    if (!mission) return res.status(404).json({ error: 'Mission not found' });

    const farmer = mission.farmers.id(farmerId);
    if (!farmer) return res.status(404).json({ error: 'Farmer item not found' });

    if (status === 'pending') {
      const reason = typeof pendingReason === 'string' ? pendingReason.trim() : '';
      if (!reason) {
        return res.status(400).json({ error: 'A reason is required for pending tasks' });
      }
      if (reason.length > 500) {
        return res.status(400).json({ error: 'Pending reason must be 500 characters or fewer' });
      }
      if (farmer.isCompleted) {
        return res.status(409).json({ error: 'A completed task cannot be marked pending' });
      }
      farmer.pendingReason = reason;
      farmer.completedAt = undefined;
      farmer.completedAcres = 0;
      farmer.completedTanks = 0;
    } else if (status === 'completed') {
      if (
        !Number.isFinite(completedAcres) ||
        completedAcres <= 0 ||
        !Number.isInteger(completedTanks) ||
        completedTanks <= 0
      ) {
        return res.status(400).json({ error: 'Valid acres and tanks are required to complete a task' });
      }
      farmer.completedAcres = completedAcres;
      farmer.completedTanks = completedTanks;
      farmer.isCompleted = true;
      farmer.pendingReason = undefined;
      farmer.completedAt = new Date();
    } else {
      return res.status(400).json({ error: 'Status must be completed or pending' });
    }
    if (geotagPhoto) farmer.geotagPhoto = geotagPhoto;

    // Check if all farmers completed
    const allCompleted = mission.farmers.every((f) => f.isCompleted);
    if (allCompleted) {
      mission.status = 'Completed';
    }

    await mission.save();
    res.json({ success: true, mission });
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
};

exports.submitMissionReport = async (req, res) => {
  try {
    const mission = await Mission.findById(req.params.missionId);
    if (!mission) return res.status(404).json({ error: 'Mission not found' });
    if (
      mission.farmers.length === 0 ||
      mission.farmers.some((farmer) => !farmer.isCompleted && !farmer.pendingReason?.trim())
    ) {
      return res.status(409).json({
        error: 'Complete each task or mark it pending with a reason before submitting the report',
      });
    }

    const { geotagPhoto } = req.body;
    if (!geotagPhoto || !geotagPhoto.photoUrl) {
      return res.status(400).json({ error: 'An uploaded arrival geotag photo is required' });
    }

    const completedFarmers = mission.farmers.filter((farmer) => farmer.isCompleted);
    const pendingTasks = mission.farmers
      .filter((farmer) => !farmer.isCompleted)
      .map((farmer) => ({
        farmerName: farmer.name,
        location: farmer.location,
        reason: farmer.pendingReason,
      }));
    const report = {
      pilotName: mission.pilotName,
      status: pendingTasks.length === 0 ? 'completed' : 'partial',
      totalTasks: mission.farmers.length,
      completedFarmers: completedFarmers.length,
      pendingFarmers: pendingTasks.length,
      totalAcres: completedFarmers.reduce((sum, farmer) => sum + farmer.completedAcres, 0),
      totalTanks: completedFarmers.reduce((sum, farmer) => sum + farmer.completedTanks, 0),
      plannedTanks: mission.farmers.reduce((sum, farmer) => sum + farmer.plannedTanks, 0),
      pendingTasks,
      geotagPhoto,
      recipientRoles: ['sales_officer', 'field_officer', 'owner_admin', 'admin'],
    };
    mission.completionReports.push(report);
    await mission.save();

    res.status(201).json({
      success: true,
      report: mission.completionReports[mission.completionReports.length - 1],
    });
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
};
