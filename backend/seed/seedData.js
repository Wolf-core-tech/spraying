const mongoose = require('mongoose');
const dotenv = require('dotenv');
const User = require('../models/User');
const Mission = require('../models/Mission');
const BillingRate = require('../models/BillingRate');

dotenv.config({ path: __dirname + '/../.env' });

const seedMongoDB = async () => {
  try {
    const mongoUri = process.env.MONGO_URI || 'mongodb://127.0.0.1:27017/agridrone_db';
    console.log(`Connecting to MongoDB at: ${mongoUri}`);
    await mongoose.connect(mongoUri);

    console.log('Clearing existing demo collections...');
    await User.deleteMany({});
    await Mission.deleteMany({});
    await BillingRate.deleteMany({});

    console.log('Seeding Demo Users...');
    const pilotRajesh = await User.create({
      name: 'Rajesh K.',
      email: 'pilot.rajesh@agrisolutions.com',
      role: 'pilot',
      phone: '+91 98765 43210',
      licenseNumber: 'DGCA-DP-8921',
      company: 'AgriSolutions',
    });

    const officerAmit = await User.create({
      name: 'Amit Verma',
      email: 'amit.field@agrisolutions.com',
      role: 'field_officer',
      phone: '+91 98765 43211',
      company: 'AgriSolutions',
    });

    await User.create({
      name: 'Priya Sharma',
      email: 'priya.sales@agrisolutions.com',
      role: 'sales_officer',
      phone: '+91 98765 43212',
      company: 'AgriSolutions',
    });

    const ownerRamanathan = await User.create({
      name: 'V. Ramanathan',
      email: 'owner@agrisolutions.com',
      role: 'owner_admin',
      phone: '+91 98765 43213',
      company: 'AgriSolutions',
    });

    console.log('Seeding Active Mission (Oct 26, 2025)...');
    await Mission.create({
      title: 'Task 1: Morning Shift - 08:00 AM',
      date: 'Oct 26, 2025',
      company: 'AgriSolutions',
      farmName: 'Greenfields Farm',
      pilotId: pilotRajesh._id,
      pilotName: 'Rajesh K.',
      status: 'In Progress',
      farmers: [
        {
          name: 'Ramesh Patel',
          location: 'Village A',
          plannedAcres: 12.0,
          plannedTanks: 4,
          completedAcres: 12.0,
          completedTanks: 4,
          isCompleted: true,
          geotagPhoto: {
            filename: 'GEO_TAG_10:32.JPG',
            timestamp: '10:32 AM, 26 Oct 2025',
            latitude: 20.5937,
            longitude: 78.9629,
            locationName: 'Greenfields Farm (Sector 4)',
          },
        },
        {
          name: 'Suresh Kumar',
          location: 'Village A',
          plannedAcres: 10.0,
          plannedTanks: 3,
          completedAcres: 10.0,
          completedTanks: 3,
          isCompleted: true,
          geotagPhoto: {
            filename: 'GEO_TAG_11:15.JPG',
            timestamp: '11:15 AM, 26 Oct 2025',
            latitude: 20.5942,
            longitude: 78.9635,
            locationName: 'Greenfields Farm (Sector 2)',
          },
        },
        {
          name: 'Mahesh Deshmukh',
          location: 'Village B',
          plannedAcres: 15.0,
          plannedTanks: 5,
          completedAcres: 15.0,
          completedTanks: 5,
          isCompleted: true,
          geotagPhoto: {
            filename: 'GEO_TAG_12:05.JPG',
            timestamp: '12:05 PM, 26 Oct 2025',
            latitude: 20.5955,
            longitude: 78.9650,
            locationName: 'Greenfields Farm (Sector 5)',
          },
        },
        {
          name: 'Vikram Joshi',
          location: 'Village B',
          plannedAcres: 8.0,
          plannedTanks: 3,
          isCompleted: false,
        },
        {
          name: 'Dinesh Yadav',
          location: 'Village C',
          plannedAcres: 14.0,
          plannedTanks: 5,
          isCompleted: false,
        },
        {
          name: 'Kailash Choudhary',
          location: 'Village C',
          plannedAcres: 18.0,
          plannedTanks: 6,
          isCompleted: false,
        },
        {
          name: 'Gopal Reddy',
          location: 'Village D',
          plannedAcres: 20.0,
          plannedTanks: 8,
          isCompleted: false,
        },
      ],
    });

    console.log('Seeding October 2025 Financial Billing Summary...');
    await BillingRate.create({
      month: 'October 2025',
      company: 'AgriSolutions',
      totalRevenue: 627500,
      activePilots: 5,
      farmersServed: 248,
      totalTanksCovered: 1255,
      ratePerTank: 500,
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

    console.log('====================================================');
    console.log(' Seed Completed Successfully!');
    console.log(' Open MongoDB Compass and explore database: agridrone_db');
    console.log(' Collections: users, missions, billingrates');
    console.log('====================================================');
    process.exit(0);
  } catch (error) {
    console.error('Seed Error:', error);
    process.exit(1);
  }
};

seedMongoDB();
