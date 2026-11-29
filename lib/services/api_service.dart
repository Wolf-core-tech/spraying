import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/mission_model.dart';
import '../models/billing_model.dart';
import '../models/farmer_model.dart';

class ApiService {
  // Default to localhost:5000. When testing on Android Emulator use 10.0.2.2:5000
  static String baseUrl = 'http://10.0.2.2:5000/api';
  static bool useLiveBackend = false;

  static void setBaseUrl(String url) {
    baseUrl = url;
  }

  static void toggleLiveBackend(bool enabled) {
    useLiveBackend = enabled;
  }

  // Health check to verify connection to MongoDB backend
  static Future<bool> testBackendConnection() async {
    try {
      final response = await http
          .get(Uri.parse('$baseUrl/health'))
          .timeout(const Duration(seconds: 4));
      return response.statusCode == 200;
    } catch (_) {
      return false;
    }
  }

  // Fetch active missions for pilot
  static Future<List<MissionModel>?> getMissions({String? pilotId}) async {
    if (!useLiveBackend) return null;
    try {
      final uri = pilotId != null
          ? Uri.parse('$baseUrl/missions?pilotId=$pilotId')
          : Uri.parse('$baseUrl/missions');
      final response = await http.get(uri).timeout(const Duration(seconds: 4));
      if (response.statusCode == 200) {
        final List data = jsonDecode(response.body);
        return data.map((item) => MissionModel.fromJson(item)).toList();
      }
    } catch (_) {}
    return null;
  }

  // Submit farmer log & geotag to MongoDB
  static Future<bool> submitFarmerLog({
    required String missionId,
    required String farmerId,
    required double acres,
    required int tanks,
    required GeotagPhoto geotagPhoto,
  }) async {
    if (!useLiveBackend) return true;
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/missions/$missionId/farmers/$farmerId/log'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'completedAcres': acres,
          'completedTanks': tanks,
          'geotagPhoto': geotagPhoto.toJson(),
        }),
      );
      return response.statusCode == 200;
    } catch (_) {
      return false;
    }
  }

  // Create new mission ticket (Field Officer / Sales Officer)
  static Future<bool> createMission(MissionModel mission) async {
    if (!useLiveBackend) return true;
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/missions'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(mission.toJson()),
      );
      return response.statusCode == 201 || response.statusCode == 200;
    } catch (_) {
      return false;
    }
  }

  // Fetch Monthly Overview & Billing stats
  static Future<MonthOverviewModel?> getBillingOverview(String month) async {
    if (!useLiveBackend) return null;
    try {
      final response = await http
          .get(Uri.parse('$baseUrl/billing/overview?month=$month'))
          .timeout(const Duration(seconds: 4));
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return MonthOverviewModel(
          month: data['month'] ?? month,
          company: data['company'] ?? 'AgriSolutions',
          totalRevenue: (data['totalRevenue'] as num).toDouble(),
          activePilots: (data['activePilots'] as num).toInt(),
          farmersServed: (data['farmersServed'] as num).toInt(),
          totalTanksCovered: (data['totalTanksCovered'] as num).toInt(),
          ratePerTank: (data['ratePerTank'] as num).toDouble(),
          dailyChartStats: (data['dailyChartStats'] as List? ?? [])
              .map((s) => DailyTankStat(s['label'], (s['tanks'] as num).toInt()))
              .toList(),
          dailyRows: (data['dailyRows'] as List? ?? [])
              .map((r) => BillingRowModel.fromJson(r))
              .toList(),
        );
      }
    } catch (_) {}
    return null;
  }
}
