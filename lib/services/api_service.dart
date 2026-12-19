import 'dart:convert';
import 'dart:typed_data';

import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';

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
  static Future<List<MissionModel>?> getMissions({
    String? pilotId,
    String? pilotEmail,
  }) async {
    if (!useLiveBackend) return null;
    try {
      final queryParameters = <String, String>{
        if (pilotId != null) 'pilotId': pilotId,
        if (pilotEmail != null) 'pilotEmail': pilotEmail,
      };
      final uri = _apiUri('/missions').replace(
        queryParameters: queryParameters.isEmpty ? null : queryParameters,
      );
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
    String status = 'completed',
    double? acres,
    int? tanks,
    String? pendingReason,
    GeotagPhoto? geotagPhoto,
  }) async {
    if (!useLiveBackend) return false;
    try {
      final response = await http
          .post(
            _apiUri('/missions/$missionId/farmers/$farmerId/log'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({
              'status': status,
              if (acres != null) 'completedAcres': acres,
              if (tanks != null) 'completedTanks': tanks,
              if (pendingReason != null) 'pendingReason': pendingReason,
              if (geotagPhoto != null) 'geotagPhoto': geotagPhoto.toJson(),
            }),
          )
          .timeout(const Duration(seconds: 15));
      return response.statusCode == 200;
    } catch (_) {
      return false;
    }
  }

  static Future<String> uploadGeotagPhoto({
    required Uint8List imageBytes,
    required String filename,
  }) async {
    if (!useLiveBackend) {
      throw StateError('Enable the live backend to upload geotag photos.');
    }

    final request = http.MultipartRequest('POST', _apiUri('/uploads/geotag'))
      ..files.add(
        http.MultipartFile.fromBytes(
          'photo',
          imageBytes,
          filename: filename,
          contentType: MediaType('image', 'png'),
        ),
      );
    final streamedResponse = await request.send().timeout(
      const Duration(seconds: 30),
    );
    final response = await http.Response.fromStream(streamedResponse)
        .timeout(const Duration(seconds: 30));
    if (response.statusCode != 201) {
      throw Exception(
        'Photo upload failed (${response.statusCode}): ${_responseMessage(response.body)}',
      );
    }

    final payload = jsonDecode(response.body) as Map<String, dynamic>;
    final photoUrl = payload['photoUrl'];
    if (photoUrl is! String || photoUrl.isEmpty) {
      throw const FormatException(
        'Photo upload response did not include a URL.',
      );
    }
    return photoUrl;
  }

  static Future<void> submitMissionReport({
    required String missionId,
    required String pilotName,
    required int completedFarmers,
    required double totalAcres,
    required int totalTanks,
    required GeotagPhoto geotagPhoto,
  }) async {
    if (!useLiveBackend) {
      throw StateError('Enable the live backend to submit mission reports.');
    }

    final response = await http
        .post(
          _apiUri('/missions/$missionId/report'),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({
            'pilotName': pilotName,
            'completedFarmers': completedFarmers,
            'totalAcres': totalAcres,
            'totalTanks': totalTanks,
            'geotagPhoto': geotagPhoto.toJson(),
          }),
        )
        .timeout(const Duration(seconds: 15));
    if (response.statusCode != 201) {
      throw Exception(
        'Mission report failed (${response.statusCode}): ${_responseMessage(response.body)}',
      );
    }
  }

  static Uri _apiUri(String path) {
    return Uri.parse('${baseUrl.replaceAll(RegExp(r'/+$'), '')}$path');
  }

  static String _responseMessage(String body) {
    try {
      final payload = jsonDecode(body) as Map<String, dynamic>;
      return payload['error']?.toString() ??
          payload['message']?.toString() ??
          body;
    } on FormatException {
      return body;
    } on TypeError {
      return body;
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
              .map(
                (s) => DailyTankStat(s['label'], (s['tanks'] as num).toInt()),
              )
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
