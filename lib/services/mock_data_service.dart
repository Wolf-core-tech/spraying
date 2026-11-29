import '../models/user_model.dart';
import '../models/farmer_model.dart';
import '../models/mission_model.dart';
import '../models/billing_model.dart';

class MockDataService {
  static const double defaultRatePerTank = 500.0;

  static final List<UserModel> sampleUsers = [
    const UserModel(
      id: 'pilot-1',
      name: 'Rajesh K.',
      email: 'rajesh.pilot@agrisolutions.com',
      role: 'pilot',
      phone: '+91 98765 43210',
    ),
    const UserModel(
      id: 'officer-1',
      name: 'Amit Verma',
      email: 'amit.field@agrisolutions.com',
      role: 'field_officer',
      phone: '+91 98765 43211',
    ),
    const UserModel(
      id: 'sales-1',
      name: 'Priya Sharma',
      email: 'priya.sales@agrisolutions.com',
      role: 'sales_officer',
      phone: '+91 98765 43212',
    ),
    const UserModel(
      id: 'owner-1',
      name: 'V. Ramanathan',
      email: 'owner@agrisolutions.com',
      role: 'owner_admin',
      phone: '+91 98765 43213',
    ),
  ];

  static MissionModel getActiveMission() {
    return MissionModel(
      id: 'task-101',
      title: 'Task 1: Morning Shift - 08:00 AM',
      date: 'Oct 26, 2025',
      company: 'AgriSolutions',
      farmName: 'Greenfields Farm',
      pilotId: 'pilot-1',
      pilotName: 'Rajesh K.',
      status: 'In Progress',
      farmers: [
        FarmerModel(
          id: 'farmer-1',
          name: 'Ramesh Patel',
          location: 'Village A',
          plannedAcres: 12.0,
          plannedTanks: 4,
          completedAcres: 12.0,
          completedTanks: 4,
          isCompleted: true,
          geotagPhoto: const GeotagPhoto(
            filename: 'GEO_TAG_10:32.JPG',
            timestamp: '10:32 AM, 26 Oct 2025',
            latitude: 20.5937,
            longitude: 78.9629,
            locationName: 'Greenfields Farm (Sector 4)',
          ),
        ),
        FarmerModel(
          id: 'farmer-2',
          name: 'Suresh Kumar',
          location: 'Village A',
          plannedAcres: 10.0,
          plannedTanks: 3,
          completedAcres: 10.0,
          completedTanks: 3,
          isCompleted: true,
          geotagPhoto: const GeotagPhoto(
            filename: 'GEO_TAG_11:15.JPG',
            timestamp: '11:15 AM, 26 Oct 2025',
            latitude: 20.5942,
            longitude: 78.9635,
            locationName: 'Greenfields Farm (Sector 2)',
          ),
        ),
        FarmerModel(
          id: 'farmer-3',
          name: 'Mahesh Deshmukh',
          location: 'Village B',
          plannedAcres: 15.0,
          plannedTanks: 5,
          completedAcres: 15.0,
          completedTanks: 5,
          isCompleted: true,
          geotagPhoto: const GeotagPhoto(
            filename: 'GEO_TAG_12:05.JPG',
            timestamp: '12:05 PM, 26 Oct 2025',
            latitude: 20.5955,
            longitude: 78.9650,
            locationName: 'Greenfields Farm (Sector 5)',
          ),
        ),
        FarmerModel(
          id: 'farmer-4',
          name: 'Vikram Joshi',
          location: 'Village B',
          plannedAcres: 8.0,
          plannedTanks: 3,
          isCompleted: false,
        ),
        FarmerModel(
          id: 'farmer-5',
          name: 'Dinesh Yadav',
          location: 'Village C',
          plannedAcres: 14.0,
          plannedTanks: 5,
          isCompleted: false,
        ),
        FarmerModel(
          id: 'farmer-6',
          name: 'Kailash Choudhary',
          location: 'Village C',
          plannedAcres: 18.0,
          plannedTanks: 6,
          isCompleted: false,
        ),
        FarmerModel(
          id: 'farmer-7',
          name: 'Gopal Reddy',
          location: 'Village D',
          plannedAcres: 20.0,
          plannedTanks: 8,
          isCompleted: false,
        ),
      ],
    );
  }

  static MonthOverviewModel getOctoberOverview() {
    return const MonthOverviewModel(
      month: 'October 2025',
      company: 'AgriSolutions',
      totalRevenue: 627500.0,
      activePilots: 5,
      farmersServed: 248,
      totalTanksCovered: 1255,
      ratePerTank: 500.0,
      dailyChartStats: [
        DailyTankStat('Jan', 120),
        DailyTankStat('Feb', 180),
        DailyTankStat('Mar', 250),
        DailyTankStat('Apr', 210),
        DailyTankStat('May', 310),
        DailyTankStat('Jun', 290),
        DailyTankStat('Jul', 420),
        DailyTankStat('Aug', 380),
        DailyTankStat('Sep', 260),
        DailyTankStat('Oct', 340),
        DailyTankStat('Nov', 190),
        DailyTankStat('Dec', 140),
      ],
      dailyRows: [
        BillingRowModel(
          date: '01/10',
          farmers: 8,
          tanks: 36,
          amount: 18000.0,
          status: 'Paid',
        ),
        BillingRowModel(
          date: '02/10',
          farmers: 10,
          tanks: 45,
          amount: 22500.0,
          status: 'Paid',
        ),
        BillingRowModel(
          date: '03/10',
          farmers: 9,
          tanks: 40,
          amount: 20000.0,
          status: 'Paid',
        ),
        BillingRowModel(
          date: '04/10',
          farmers: 11,
          tanks: 52,
          amount: 26000.0,
          status: 'Paid',
        ),
        BillingRowModel(
          date: '05/10',
          farmers: 7,
          tanks: 35,
          amount: 17500.0,
          status: 'Paid',
        ),
        BillingRowModel(
          date: '06/10',
          farmers: 12,
          tanks: 58,
          amount: 29000.0,
          status: 'Paid',
        ),
        BillingRowModel(
          date: '07/10',
          farmers: 8,
          tanks: 38,
          amount: 19000.0,
          status: 'Paid',
        ),
        BillingRowModel(
          date: '25/10',
          farmers: 7,
          tanks: 32,
          amount: 16000.0,
          status: 'Pending',
        ),
        BillingRowModel(
          date: '26/10',
          farmers: 7,
          tanks: 34,
          amount: 17000.0,
          status: 'Pending',
        ),
      ],
    );
  }
}
