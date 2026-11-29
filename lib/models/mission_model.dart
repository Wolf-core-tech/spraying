import 'farmer_model.dart';

class MissionModel {
  final String id;
  final String title; // e.g. "Task 1: Morning Shift - 08:00 AM"
  final String date; // e.g. "Oct 26, 2025"
  final String company; // e.g. "AgriSolutions"
  final String farmName; // e.g. "Greenfields Farm"
  final String pilotId;
  final String pilotName; // e.g. "Rajesh K."
  String status; // 'Active', 'In Progress', 'Completed'
  final List<FarmerModel> farmers;

  MissionModel({
    required this.id,
    required this.title,
    required this.date,
    required this.company,
    required this.farmName,
    required this.pilotId,
    required this.pilotName,
    this.status = 'In Progress',
    required this.farmers,
  });

  int get plannedFarmersCount => farmers.length;
  int get completedFarmersCount => farmers.where((f) => f.isCompleted).length;

  int get totalPlannedTanks =>
      farmers.fold(0, (sum, f) => sum + f.plannedTanks);

  int get totalCompletedTanks =>
      farmers.fold(0, (sum, f) => sum + f.completedTanks);

  double get progressPercentage =>
      farmers.isEmpty ? 0 : completedFarmersCount / plannedFarmersCount;

  factory MissionModel.fromJson(Map<String, dynamic> json) {
    return MissionModel(
      id: json['_id'] ?? json['id'] ?? '',
      title: json['title'] ?? 'Task 1: Morning Shift',
      date: json['date'] ?? 'Oct 26, 2025',
      company: json['company'] ?? 'AgriSolutions',
      farmName: json['farmName'] ?? 'Greenfields Farm',
      pilotId: json['pilotId'] ?? '',
      pilotName: json['pilotName'] ?? 'Rajesh K.',
      status: json['status'] ?? 'In Progress',
      farmers: (json['farmers'] as List<dynamic>? ?? [])
          .map((f) => FarmerModel.fromJson(f as Map<String, dynamic>))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'date': date,
      'company': company,
      'farmName': farmName,
      'pilotId': pilotId,
      'pilotName': pilotName,
      'status': status,
      'farmers': farmers.map((f) => f.toJson()).toList(),
    };
  }
}
