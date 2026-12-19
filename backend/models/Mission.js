const mongoose = require('mongoose');

const GeotagPhotoSchema = new mongoose.Schema({
  filename: { type: String, required: true },
  timestamp: { type: String, required: true },
  latitude: { type: Number, required: true },
  longitude: { type: Number, required: true },
  locationName: { type: String, default: 'Greenfields Farm' },
  photoUrl: { type: String },
});

const FarmerItemSchema = new mongoose.Schema({
  name: { type: String, required: true },
  location: { type: String, default: 'Village A' },
  plannedAcres: { type: Number, required: true },
  plannedTanks: { type: Number, required: true },
  completedAcres: { type: Number, default: 0 },
  completedTanks: { type: Number, default: 0 },
  isCompleted: { type: Boolean, default: false },
  pendingReason: { type: String, trim: true },
  completedAt: { type: Date },
  geotagPhoto: GeotagPhotoSchema,
});

const PendingTaskSchema = new mongoose.Schema({
  farmerName: { type: String, required: true },
  location: { type: String, required: true },
  reason: { type: String, required: true },
});

const CompletionReportSchema = new mongoose.Schema({
  pilotName: { type: String, required: true },
  status: { type: String, enum: ['completed', 'partial'], required: true },
  totalTasks: { type: Number, required: true },
  completedFarmers: { type: Number, required: true },
  pendingFarmers: { type: Number, required: true },
  totalAcres: { type: Number, required: true },
  totalTanks: { type: Number, required: true },
  plannedTanks: { type: Number, required: true },
  pendingTasks: [PendingTaskSchema],
  geotagPhoto: { type: GeotagPhotoSchema, required: true },
  recipientRoles: {
    type: [String],
    enum: ['sales_officer', 'field_officer', 'owner_admin', 'admin'],
    required: true,
  },
  submittedAt: { type: Date, default: Date.now },
});

const MissionSchema = new mongoose.Schema(
  {
    title: { type: String, default: 'Task 1: Morning Shift - 08:00 AM' },
    date: { type: String, required: true }, // e.g. "Oct 26, 2025"
    company: { type: String, default: 'AgriSolutions' },
    farmName: { type: String, default: 'Greenfields Farm' },
    pilotId: { type: mongoose.Schema.Types.ObjectId, ref: 'User' },
    pilotName: { type: String, default: 'Rajesh K.' },
    status: {
      type: String,
      enum: ['Active', 'In Progress', 'Completed'],
      default: 'In Progress',
    },
    farmers: [FarmerItemSchema],
    completionReports: [CompletionReportSchema],
  },
  { timestamps: true }
);

module.exports = mongoose.model('Mission', MissionSchema);
