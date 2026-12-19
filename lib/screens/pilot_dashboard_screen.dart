import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import '../models/mission_model.dart';
import '../services/mock_data_service.dart';
import '../services/api_service.dart';
import '../widgets/custom_app_bar.dart';
import '../widgets/bottom_nav_bar.dart';
import 'pilot_daily_log_screen.dart';
import 'pilot_logs_screen.dart';
import 'profile_settings_screen.dart';

class PilotDashboardScreen extends StatefulWidget {
  final String pilotEmail;

  const PilotDashboardScreen({
    super.key,
    this.pilotEmail = 'pilot.rajesh@agrisolutions.com',
  });

  @override
  State<PilotDashboardScreen> createState() => _PilotDashboardScreenState();
}

class _PilotDashboardScreenState extends State<PilotDashboardScreen> {
  int _navIndex = 0;
  late MissionModel _mission;
  List<MissionModel> _missions = [];
  bool _isLoadingLiveMission = false;
  String? _missionLoadError;

  @override
  void initState() {
    super.initState();
    _mission = ApiService.useLiveBackend
        ? _emptyMission()
        : MockDataService.getActiveMission();
    _missions = _mission.farmers.isEmpty ? [] : [_mission];
    _loadLiveMission();
  }

  MissionModel _emptyMission() {
    return MissionModel(
      id: '',
      title: 'No assigned mission',
      date: DateTime.now().toIso8601String(),
      company: 'AgriSolutions',
      farmName: 'No farm assigned',
      pilotId: '',
      pilotName: 'Pilot',
      farmers: [],
    );
  }

  Future<void> _loadLiveMission() async {
    if (!ApiService.useLiveBackend) {
      if (mounted) {
        setState(() {
          _mission = MockDataService.getActiveMission();
          _missions = [_mission];
          _missionLoadError = null;
          _isLoadingLiveMission = false;
        });
      }
      return;
    }

    setState(() {
      _mission = _emptyMission();
      _missions = [];
      _isLoadingLiveMission = true;
      _missionLoadError = null;
    });
    final missions = await ApiService.getMissions(
      pilotEmail: widget.pilotEmail,
    );
    if (!mounted) return;
    setState(() {
      if (missions == null || missions.isEmpty) {
        _mission = _emptyMission();
        _missions = [];
        _missionLoadError = 'No live mission was loaded. Check the backend connection in Profile / Settings.';
      } else {
        _missions = missions;
        _mission = missions.first;
      }
      _isLoadingLiveMission = false;
    });
  }

  Future<void> _onBottomNavTapped(int index) async {
    setState(() => _navIndex = index);
    if (index == 1) {
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => PilotLogsScreen(
            pilotName: _mission.pilotName,
            missions: _missions,
            ratePerTank: MockDataService.defaultRatePerTank,
          ),
        ),
      );
    } else if (index == 2 || index == 3) {
      await Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => const ProfileSettingsScreen(isPilot: true),
        ),
      );
      if (!mounted) return;
      await _loadLiveMission();
    }
  }

  @override
  Widget build(BuildContext context) {
    final pendingFarmers = _mission.farmers
        .where((f) => !f.isCompleted)
        .toList();
    final nextPending = pendingFarmers.isNotEmpty ? pendingFarmers.first : null;
    final canOpenMission =
        !ApiService.useLiveBackend ||
        (!_isLoadingLiveMission && _missionLoadError == null);

    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: CustomAppBar(
        title: 'Pilot: ${_mission.pilotName}',
        pilotName: _mission.pilotName,
        showBackButton: false,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (_isLoadingLiveMission)
                const LinearProgressIndicator(
                  color: AppTheme.primaryGreen,
                  backgroundColor: AppTheme.borderLight,
                ),
              if (_missionLoadError != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Text(
                    _missionLoadError!,
                    style: const TextStyle(
                      color: Colors.redAccent,
                      fontSize: 12,
                    ),
                  ),
                ),
              // Date Header
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'My Tasks - ${_mission.date}',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.textDark,
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: AppTheme.statusActiveBg,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      _mission.status,
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.statusActiveText,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),

              // Main Task Card matching Screenshot
              Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppTheme.borderLight),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.04),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                _mission.title,
                                style: const TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.bold,
                                  color: AppTheme.textDark,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                _mission.farmName,
                                style: const TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w600,
                                  color: AppTheme.primaryGreen,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const Icon(
                          Icons.star,
                          color: Color(0xFFFBBF24),
                          size: 22,
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Text(
                      'Company: ${_mission.company}',
                      style: const TextStyle(
                        fontSize: 13,
                        color: AppTheme.textMuted,
                      ),
                    ),
                    const SizedBox(height: 14),

                    // Progress Section
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Progress: ${_mission.completedFarmersCount}/${_mission.plannedFarmersCount} Farmers',
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: AppTheme.textDark,
                          ),
                        ),
                        Text(
                          '${(_mission.progressPercentage * 100).toInt()}%',
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                            color: AppTheme.primaryGreen,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(6),
                      child: LinearProgressIndicator(
                        value: _mission.progressPercentage,
                        minHeight: 8,
                        backgroundColor: const Color(0xFFE2E8F0),
                        valueColor: const AlwaysStoppedAnimation<Color>(
                          AppTheme.primaryGreen,
                        ),
                      ),
                    ),
                    const SizedBox(height: 18),

                    // Pending Banner inside Card (matching image)
                    if (nextPending != null) ...[
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 12,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFFBEB),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: const Color(0xFFFDE68A)),
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.pending_actions,
                              color: Color(0xFFD97706),
                              size: 20,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                'Pending: ${nextPending.name} (Acre: ${nextPending.plannedAcres.toInt()}, Tank: ${nextPending.plannedTanks})',
                                style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: Color(0xFF92400E),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      // Arrived & Capture Geotag Photo Button
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          onPressed: canOpenMission
                              ? () async {
                                  await Navigator.of(context).push(
                                    MaterialPageRoute(
                                      builder: (_) => PilotDailyLogScreen(
                                        mission: _mission,
                                      ),
                                    ),
                                  );
                                  if (mounted) {
                                    setState(() {});
                                    await _loadLiveMission();
                                  }
                                }
                              : null,
                          icon: const Icon(Icons.camera_alt_outlined, size: 20),
                          label: const Text(
                            'Arrived & Capture Geotag Photo',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppTheme.primaryGreen,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                        ),
                      ),
                    ] else if (_mission.farmers.isEmpty) ...[
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AppTheme.surfaceMuted,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Text(
                          'No tasks are assigned to this pilot.',
                          style: TextStyle(color: AppTheme.textMuted),
                        ),
                      ),
                    ] else ...[
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AppTheme.statusPaidBg,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Row(
                          children: [
                            Icon(
                              Icons.check_circle,
                              color: AppTheme.statusPaidText,
                              size: 20,
                            ),
                            SizedBox(width: 8),
                            Text(
                              'All farmers completed for this mission!',
                              style: TextStyle(
                                color: AppTheme.statusPaidText,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // Quick Actions
              const Text(
                'Quick Navigation',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.textDark,
                ),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: canOpenMission
                          ? () {
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) =>
                                      PilotDailyLogScreen(mission: _mission),
                                ),
                              );
                            }
                          : null,
                      icon: const Icon(
                        Icons.assignment,
                        color: AppTheme.primaryGreen,
                      ),
                      label: const Text(
                        'Full Log',
                        style: TextStyle(
                          color: AppTheme.primaryGreen,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: AppTheme.borderGreen),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => PilotLogsScreen(
                              pilotName: _mission.pilotName,
                              missions: _missions,
                              ratePerTank: MockDataService.defaultRatePerTank,
                            ),
                          ),
                        );
                      },
                      icon: const Icon(
                        Icons.insights,
                        color: AppTheme.primaryGreen,
                      ),
                      label: const Text(
                        'My Logs',
                        style: TextStyle(
                          color: AppTheme.primaryGreen,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: AppTheme.borderGreen),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: CustomBottomNavBar(
        currentIndex: _navIndex,
        onTap: _onBottomNavTapped,
        isOwner: false,
      ),
    );
  }
}
