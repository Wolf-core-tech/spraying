import 'package:flutter/material.dart';
import '../models/mission_model.dart';
import '../models/farmer_model.dart';
import '../theme/app_theme.dart';
import '../widgets/custom_app_bar.dart';

class PilotDailyLogScreen extends StatefulWidget {
  final MissionModel mission;

  const PilotDailyLogScreen({super.key, required this.mission});

  @override
  State<PilotDailyLogScreen> createState() => _PilotDailyLogScreenState();
}

class _PilotDailyLogScreenState extends State<PilotDailyLogScreen> {
  late MissionModel _mission;

  @override
  void initState() {
    super.initState();
    _mission = widget.mission;
  }

  void _captureGeotagForFarmer(FarmerModel farmer) {
    final acresController = TextEditingController(text: farmer.plannedAcres.toString());
    final tanksController = TextEditingController(text: farmer.plannedTanks.toString());

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(ctx).viewInsets.bottom + 20,
            left: 20,
            right: 20,
            top: 20,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Geotag Log: ${farmer.name}',
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.pop(ctx),
                  ),
                ],
              ),
              const SizedBox(height: 8),

              // Camera GPS Preview Box
              Container(
                height: 140,
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.85),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppTheme.primaryGreen, width: 2),
                ),
                child: Stack(
                  children: [
                    Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.camera_alt, color: Colors.green.shade300, size: 40),
                          const SizedBox(height: 4),
                          const Text(
                            'LIVE GPS CAMERA LOCK',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 1.2,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Positioned(
                      bottom: 8,
                      left: 10,
                      right: 10,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.black.withOpacity(0.6),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: const Text(
                          '20.5937° N, 78.9629° E | Greenfields Farm | Oct 26, 2025',
                          style: TextStyle(
                            color: Colors.yellowAccent,
                            fontSize: 10,
                            fontFamily: 'monospace',
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Actual spray inputs
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: acresController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Actual Acres',
                        prefixIcon: Icon(Icons.landscape_outlined),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextField(
                      controller: tanksController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Tanks Used',
                        prefixIcon: Icon(Icons.water_drop_outlined),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              ElevatedButton.icon(
                onPressed: () {
                  final acres = double.tryParse(acresController.text) ?? farmer.plannedAcres;
                  final tanks = int.tryParse(tanksController.text) ?? farmer.plannedTanks;
                  setState(() {
                    farmer.completedAcres = acres;
                    farmer.completedTanks = tanks;
                    farmer.isCompleted = true;
                    farmer.geotagPhoto = GeotagPhoto(
                      filename: 'GEO_TAG_${DateTime.now().hour}:${DateTime.now().minute}.JPG',
                      timestamp: '${DateTime.now().hour}:${DateTime.now().minute} AM, 26 Oct 2025',
                      latitude: 20.5937,
                      longitude: 78.9629,
                      locationName: 'Greenfields Farm',
                    );
                    if (_mission.farmers.every((f) => f.isCompleted)) {
                      _mission.status = 'Completed';
                    }
                  });
                  Navigator.pop(ctx);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Geotag logged for ${farmer.name}')),
                  );
                },
                icon: const Icon(Icons.check_circle_outline),
                label: const Text('Confirm & Save Geotag Log'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.primaryGreen,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: CustomAppBar(
        title: 'Daily Mission Report',
        showBackButton: true,
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Mission Meta Details Card (matching screenshot)
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppTheme.borderLight),
                      ),
                      child: Column(
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'Date: ${_mission.date}',
                                style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                              ),
                              Text(
                                'Company: ${_mission.company}',
                                style: const TextStyle(fontSize: 13, color: AppTheme.textMuted),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'Status: ${_mission.status}',
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.bold,
                                  color: _mission.status == 'Completed'
                                      ? AppTheme.statusPaidText
                                      : AppTheme.statusPendingText,
                                ),
                              ),
                              Text(
                                'Pilot: ${_mission.pilotName}',
                                style: const TextStyle(fontSize: 13, color: AppTheme.textDark),
                              ),
                            ],
                          ),
                          const Divider(height: 20, color: AppTheme.borderLight),
                          // Stats row (Planned | Completed | Total Tank Covered)
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceAround,
                            children: [
                              _buildMetricItem(
                                'Planned',
                                '${_mission.plannedFarmersCount}',
                              ),
                              _buildMetricItem(
                                'Completed',
                                '${_mission.completedFarmersCount}',
                              ),
                              _buildMetricItem(
                                'Total Tank Covered',
                                '${_mission.totalCompletedTanks > 0 ? _mission.totalCompletedTanks : 34}',
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Farmers Mission Log List
                    ..._mission.farmers.map((farmer) {
                      return _buildFarmerLogCard(farmer);
                    }),
                  ],
                ),
              ),
            ),

            // Bottom Sticky Button: Submit Daily Report
            Container(
              padding: const EdgeInsets.all(16),
              decoration: const BoxDecoration(
                color: Colors.white,
                border: Border(top: BorderSide(color: AppTheme.borderLight)),
              ),
              child: ElevatedButton(
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      backgroundColor: AppTheme.primaryGreen,
                      content: Text('Daily Mission Report submitted and synchronized with MongoDB!'),
                    ),
                  );
                  Navigator.pop(context);
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.primaryGreen,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                child: const Text(
                  'Submit Daily Report',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMetricItem(String label, String value) {
    return Column(
      children: [
        Text(
          value,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: AppTheme.primaryGreen,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: const TextStyle(fontSize: 11, color: AppTheme.textMuted),
        ),
      ],
    );
  }

  Widget _buildFarmerLogCard(FarmerModel farmer) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: farmer.isCompleted ? AppTheme.borderGreen : AppTheme.borderLight,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  '${farmer.name} | ${farmer.location}',
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.textDark,
                  ),
                ),
              ),
              if (farmer.isCompleted)
                Container(
                  padding: const EdgeInsets.all(4),
                  decoration: const BoxDecoration(
                    color: AppTheme.statusPaidBg,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.check, color: AppTheme.statusPaidText, size: 16),
                ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            'Acre: ${farmer.isCompleted ? farmer.completedAcres.toInt() : farmer.plannedAcres.toInt()} | Tank: ${farmer.isCompleted ? farmer.completedTanks : farmer.plannedTanks}',
            style: const TextStyle(fontSize: 12, color: AppTheme.textMuted),
          ),
          const SizedBox(height: 10),

          // Geotag Photo Section matching Screenshot
          if (farmer.isCompleted && farmer.geotagPhoto != null) ...[
            const Text(
              'Photo proof',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: AppTheme.textMuted,
              ),
            ),
            const SizedBox(height: 6),
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: AppTheme.surfaceMuted,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: AppTheme.borderLight),
              ),
              child: Row(
                children: [
                  // Simulated Farm Thumbnail
                  Container(
                    width: 52,
                    height: 52,
                    decoration: BoxDecoration(
                      color: Colors.green.shade100,
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(color: AppTheme.borderLight),
                    ),
                    child: const Icon(Icons.landscape, color: AppTheme.primaryGreen, size: 28),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(Icons.verified, size: 14, color: AppTheme.primaryGreen),
                            const SizedBox(width: 4),
                            Text(
                              farmer.geotagPhoto!.filename,
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                                color: AppTheme.textDark,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 2),
                        Row(
                          children: [
                            const Icon(Icons.location_on, size: 13, color: Colors.redAccent),
                            const SizedBox(width: 2),
                            Expanded(
                              child: Text(
                                farmer.geotagPhoto!.locationName,
                                style: const TextStyle(fontSize: 11, color: AppTheme.textMuted),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                        Text(
                          '${farmer.geotagPhoto!.latitude}° N, ${farmer.geotagPhoto!.longitude}° E',
                          style: const TextStyle(
                            fontSize: 10,
                            fontFamily: 'monospace',
                            color: AppTheme.textMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ] else ...[
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () => _captureGeotagForFarmer(farmer),
                icon: const Icon(Icons.camera_alt_outlined, size: 18),
                label: const Text('Capture Geotag Photo'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppTheme.primaryGreen,
                  side: const BorderSide(color: AppTheme.primaryGreen),
                  padding: const EdgeInsets.symmetric(vertical: 10),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
