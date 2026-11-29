const Mission = require('../models/Mission');

// Get all missions (or filter by pilotId)
exports.getMissions = async (req, res) => {
  try {
    const query = {};
    if (req.query.pilotId) query.pilotId = req.query.pilotId;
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
    const { completedAcres, completedTanks, geotagPhoto } = req.body;

    const mission = await Mission.findById(missionId);
    if (!mission) return res.status(404).json({ error: 'Mission not found' });

    const farmer = mission.farmers.id(farmerId);
    if (!farmer) return res.status(404).json({ error: 'Farmer item not found' });

    farmer.completedAcres = completedAcres;
    farmer.completedTanks = completedTanks;
    farmer.isCompleted = true;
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
