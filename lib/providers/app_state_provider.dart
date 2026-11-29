import 'package:flutter/material.dart';
import '../models/user_model.dart';
import '../models/mission_model.dart';
import '../models/farmer_model.dart';
import '../models/billing_model.dart';
import '../services/mock_data_service.dart';
import '../services/api_service.dart';

class AppStateProvider extends ChangeNotifier {
  UserModel _currentUser = MockDataService.sampleUsers[0]; // Default Pilot Rajesh K.
  late MissionModel _activeMission;
  late MonthOverviewModel _monthlyOverview;
  double _ratePerTank = MockDataService.defaultRatePerTank;
  bool _isConnectedToBackend = false;

  AppStateProvider() {
    _activeMission = MockDataService.getActiveMission();
    _monthlyOverview = MockDataService.getOctoberOverview();
    checkBackendConnection();
  }

  // Getters
  UserModel get currentUser => _currentUser;
  MissionModel get activeMission => _activeMission;
  MonthOverviewModel get monthlyOverview => _monthlyOverview;
  double get ratePerTank => _ratePerTank;
  bool get isConnectedToBackend => _isConnectedToBackend;

  // Actions
  void switchUserRole(String roleKey) {
    final matched = MockDataService.sampleUsers.firstWhere(
      (u) => u.role == roleKey,
      orElse: () => MockDataService.sampleUsers[0],
    );
    _currentUser = matched;
    notifyListeners();
  }

  void setCurrentUser(UserModel user) {
    _currentUser = user;
    notifyListeners();
  }

  void setRatePerTank(double newRate) {
    _ratePerTank = newRate;
    recalculateBilling();
    notifyListeners();
  }

  Future<void> checkBackendConnection() async {
    _isConnectedToBackend = await ApiService.testBackendConnection();
    notifyListeners();
  }

  // Mark farmer completed with geotag simulation
  Future<void> completeFarmerSpray({
    required String farmerId,
    required double acres,
    required int tanks,
    required String locationName,
  }) async {
    final now = DateTime.now();
    final timeStr = '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}';
    final photo = GeotagPhoto(
      filename: 'GEO_TAG_$timeStr.JPG',
      timestamp: '$timeStr, 26 Oct 2025',
      latitude: 20.5937 + (0.001 * _activeMission.completedFarmersCount),
      longitude: 78.9629 + (0.001 * _activeMission.completedFarmersCount),
      locationName: locationName,
    );

    final farmerIndex =
        _activeMission.farmers.indexWhere((f) => f.id == farmerId);
    if (farmerIndex != -1) {
      final farmer = _activeMission.farmers[farmerIndex];
      farmer.completedAcres = acres;
      farmer.completedTanks = tanks;
      farmer.isCompleted = true;
      farmer.geotagPhoto = photo;

      if (_activeMission.farmers.every((f) => f.isCompleted)) {
        _activeMission.status = 'Completed';
      }

      // Try sync with live backend if enabled
      ApiService.submitFarmerLog(
        missionId: _activeMission.id,
        farmerId: farmerId,
        acres: acres,
        tanks: tanks,
        geotagPhoto: photo,
      );

      recalculateBilling();
      notifyListeners();
    }
  }

  void addNewMission(MissionModel newMission) {
    _activeMission = newMission;
    ApiService.createMission(newMission);
    notifyListeners();
  }

  void recalculateBilling() {
    double totalRev = _monthlyOverview.totalTanksCovered * _ratePerTank;
    _monthlyOverview = MonthOverviewModel(
      month: _monthlyOverview.month,
      company: _monthlyOverview.company,
      totalRevenue: totalRev,
      activePilots: _monthlyOverview.activePilots,
      farmersServed: _monthlyOverview.farmersServed,
      totalTanksCovered: _monthlyOverview.totalTanksCovered,
      ratePerTank: _ratePerTank,
      dailyChartStats: _monthlyOverview.dailyChartStats,
      dailyRows: _monthlyOverview.dailyRows,
    );
  }
}
