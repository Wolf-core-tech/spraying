class GeotagPhoto {
  final String filename;
  final String timestamp;
  final double latitude;
  final double longitude;
  final String locationName;
  final String? photoUrl;

  const GeotagPhoto({
    required this.filename,
    required this.timestamp,
    required this.latitude,
    required this.longitude,
    required this.locationName,
    this.photoUrl,
  });

  factory GeotagPhoto.fromJson(Map<String, dynamic> json) {
    return GeotagPhoto(
      filename: json['filename'] ?? 'GEO_TAG.JPG',
      timestamp: json['timestamp'] ?? '',
      latitude: (json['latitude'] as num?)?.toDouble() ?? 20.5937,
      longitude: (json['longitude'] as num?)?.toDouble() ?? 78.9629,
      locationName: json['locationName'] ?? 'Greenfields Farm',
      photoUrl: json['photoUrl'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'filename': filename,
      'timestamp': timestamp,
      'latitude': latitude,
      'longitude': longitude,
      'locationName': locationName,
      'photoUrl': photoUrl,
    };
  }
}

class FarmerModel {
  final String id;
  final String name;
  final String location;
  final double plannedAcres;
  final int plannedTanks;
  double completedAcres;
  int completedTanks;
  bool isCompleted;
  String? pendingReason;
  DateTime? completedAt;
  GeotagPhoto? geotagPhoto;

  FarmerModel({
    required this.id,
    required this.name,
    required this.location,
    required this.plannedAcres,
    required this.plannedTanks,
    this.completedAcres = 0,
    this.completedTanks = 0,
    this.isCompleted = false,
    this.pendingReason,
    this.completedAt,
    this.geotagPhoto,
  });

  factory FarmerModel.fromJson(Map<String, dynamic> json) {
    return FarmerModel(
      id: json['_id'] ?? json['id'] ?? '',
      name: json['name'] ?? '',
      location: json['location'] ?? 'Village A',
      plannedAcres: (json['plannedAcres'] as num?)?.toDouble() ?? 0.0,
      plannedTanks: (json['plannedTanks'] as num?)?.toInt() ?? 0,
      completedAcres: (json['completedAcres'] as num?)?.toDouble() ?? 0.0,
      completedTanks: (json['completedTanks'] as num?)?.toInt() ?? 0,
      isCompleted: json['isCompleted'] ?? false,
      pendingReason: json['pendingReason'],
      completedAt: json['completedAt'] is String
          ? DateTime.tryParse(json['completedAt'] as String)
          : null,
      geotagPhoto: json['geotagPhoto'] != null
          ? GeotagPhoto.fromJson(json['geotagPhoto'])
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'location': location,
      'plannedAcres': plannedAcres,
      'plannedTanks': plannedTanks,
      'completedAcres': completedAcres,
      'completedTanks': completedTanks,
      'isCompleted': isCompleted,
      'pendingReason': pendingReason,
      'completedAt': completedAt?.toIso8601String(),
      'geotagPhoto': geotagPhoto?.toJson(),
    };
  }
}
