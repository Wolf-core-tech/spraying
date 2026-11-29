const mongoose = require('mongoose');

const UserSchema = new mongoose.Schema(
  {
    name: { type: String, required: true },
    email: { type: String, required: true, unique: true },
    password: { type: String, default: 'password123' },
    role: {
      type: String,
      enum: ['pilot', 'field_officer', 'sales_officer', 'owner_admin', 'admin'],
      default: 'pilot',
    },
    phone: { type: String },
    licenseNumber: { type: String, default: 'DGCA-DP-2025' },
    company: { type: String, default: 'AgriSolutions' },
  },
  { timestamps: true }
);

module.exports = mongoose.model('User', UserSchema);
