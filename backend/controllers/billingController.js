const BillingRate = require('../models/BillingRate');

// Get Monthly Financial Overview & Summary Table
exports.getMonthOverview = async (req, res) => {
  try {
    const month = req.query.month || 'October 2025';
    let record = await BillingRate.findOne({ month });

    if (!record) {
      // Default fallback matching screenshot
      return res.json({
        month: 'October 2025',
        company: 'AgriSolutions',
        totalRevenue: 627500,
        activePilots: 5,
        farmersServed: 248,
        totalTanksCovered: 1255,
        ratePerTank: 500,
        dailyChartStats: [
          { label: 'Jan', tanks: 120 },
          { label: 'Feb', tanks: 180 },
          { label: 'Mar', tanks: 250 },
          { label: 'Apr', tanks: 210 },
          { label: 'May', tanks: 310 },
          { label: 'Jun', tanks: 290 },
          { label: 'Jul', tanks: 420 },
          { label: 'Aug', tanks: 380 },
          { label: 'Sep', tanks: 260 },
          { label: 'Oct', tanks: 340 },
          { label: 'Nov', tanks: 190 },
          { label: 'Dec', tanks: 140 },
        ],
        dailyRows: [
          { date: '01/10', farmers: 8, tanks: 36, amount: 18000, status: 'Paid' },
          { date: '02/10', farmers: 10, tanks: 45, amount: 22500, status: 'Paid' },
          { date: '03/10', farmers: 9, tanks: 40, amount: 20000, status: 'Paid' },
          { date: '04/10', farmers: 11, tanks: 52, amount: 26000, status: 'Paid' },
          { date: '05/10', farmers: 7, tanks: 35, amount: 17500, status: 'Paid' },
          { date: '06/10', farmers: 12, tanks: 58, amount: 29000, status: 'Paid' },
          { date: '07/10', farmers: 8, tanks: 38, amount: 19000, status: 'Paid' },
          { date: '25/10', farmers: 7, tanks: 32, amount: 16000, status: 'Pending' },
          { date: '26/10', farmers: 7, tanks: 34, amount: 17000, status: 'Pending' },
        ],
      });
    }

    res.json(record);
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
};

// Update standard rate per tank
exports.updateRate = async (req, res) => {
  try {
    const { ratePerTank, month } = req.body;
    let record = await BillingRate.findOne({ month: month || 'October 2025' });
    if (record) {
      record.ratePerTank = ratePerTank;
      record.totalRevenue = record.totalTanksCovered * ratePerTank;
      await record.save();
    }
    res.json({ success: true, ratePerTank });
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
};
