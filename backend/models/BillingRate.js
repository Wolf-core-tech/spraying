const mongoose = require('mongoose');

const DailyBillingItemSchema = new mongoose.Schema({
  date: { type: String, required: true }, // e.g. "01/10"
  farmers: { type: Number, default: 0 },
  tanks: { type: Number, default: 0 },
  amount: { type: Number, default: 0 },
  status: { type: String, enum: ['Paid', 'Pending'], default: 'Paid' },
});

const BillingRateSchema = new mongoose.Schema(
  {
    ratePerTank: { type: Number, default: 500 },
    month: { type: String, default: 'October 2025' },
    company: { type: String, default: 'AgriSolutions' },
    totalRevenue: { type: Number, default: 627500 },
    activePilots: { type: Number, default: 5 },
    farmersServed: { type: Number, default: 248 },
    totalTanksCovered: { type: Number, default: 1255 },
    dailyRows: [DailyBillingItemSchema],
  },
  { timestamps: true }
);

module.exports = mongoose.model('BillingRate', BillingRateSchema);
