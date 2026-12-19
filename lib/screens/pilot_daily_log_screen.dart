import 'package:flutter/material.dart';

import '../models/farmer_model.dart';
import '../models/mission_model.dart';
import '../services/api_service.dart';
import '../theme/app_theme.dart';
import '../widgets/custom_app_bar.dart';
import 'geotag_camera_screen.dart';

class PilotDailyLogScreen extends StatefulWidget {
  final MissionModel mission;

  const PilotDailyLogScreen({super.key, required this.mission});

  @override
  State<PilotDailyLogScreen> createState() => _PilotDailyLogScreenState();
}

class _PilotDailyLogScreenState extends State<PilotDailyLogScreen> {
  late final MissionModel _mission;
  FarmerModel? _arrivalFarmer;
  GeotagPhoto? _arrivalPhoto;
  bool _isUploadingArrival = false;
  bool _isSubmittingReport = false;
  String? _savingFarmerId;

  @override
  void initState() {
    super.initState();
    _mission = widget.mission;
    _arrivalFarmer = _firstPendingFarmer();
    _arrivalFarmer ??= _mission.farmers.isEmpty ? null : _mission.farmers.first;
    _arrivalPhoto = _arrivalFarmer?.geotagPhoto;
    if (_arrivalPhoto?.photoUrl == null) {
      _arrivalPhoto = null;
    }
  }

  FarmerModel? _firstPendingFarmer() {
    for (final farmer in _mission.farmers) {
      if (!farmer.isCompleted) return farmer;
    }
    return null;
  }

  Future<void> _captureArrivalPhoto() async {
    final arrivalFarmer = _arrivalFarmer;
    if (arrivalFarmer == null || _isUploadingArrival) return;

    final capture = await Navigator.of(context).push<GeotagCapture>(
      MaterialPageRoute(
        builder: (_) => GeotagCameraScreen(
          pilotName: _mission.pilotName,
          locationName: '${_mission.farmName} - ${arrivalFarmer.location}',
        ),
      ),
    );
    if (capture == null || !mounted) return;

    setState(() => _isUploadingArrival = true);
    try {
      final photoUrl = await ApiService.uploadGeotagPhoto(
        imageBytes: capture.imageBytes,
        filename: capture.photo.filename,
      );
      if (!mounted) return;
      final uploadedPhoto = GeotagPhoto(
        filename: capture.photo.filename,
        timestamp: capture.photo.timestamp,
        latitude: capture.photo.latitude,
        longitude: capture.photo.longitude,
        locationName: capture.photo.locationName,
        photoUrl: photoUrl,
      );
      setState(() {
        _arrivalPhoto = uploadedPhoto;
        arrivalFarmer.geotagPhoto = uploadedPhoto;
        _isUploadingArrival = false;
      });
    } catch (error) {
      if (mounted) {
        setState(() => _isUploadingArrival = false);
        _showError('Arrival photo was not uploaded: $error');
      }
    }
  }

  Future<void> _completeTask(FarmerModel farmer) async {
    final formKey = GlobalKey<FormState>();
    final acresController = TextEditingController(
      text: farmer.completedAcres > 0
          ? farmer.completedAcres.toString()
          : farmer.plannedAcres.toString(),
    );
    final tanksController = TextEditingController(
      text: farmer.completedTanks > 0
          ? farmer.completedTanks.toString()
          : farmer.plannedTanks.toString(),
    );

    final result = await showModalBottomSheet<(double, int)>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetContext) => Padding(
        padding: EdgeInsets.fromLTRB(
          20,
          20,
          20,
          MediaQuery.of(sheetContext).viewInsets.bottom + 20,
        ),
        child: Form(
          key: formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Complete Task: ${farmer.name}',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: acresController,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: const InputDecoration(
                  labelText: 'Acres covered',
                  prefixIcon: Icon(Icons.landscape_outlined),
                ),
                validator: (value) {
                  final acres = double.tryParse(value ?? '');
                  if (acres == null || !acres.isFinite || acres <= 0) {
                    return 'Enter acres greater than zero';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: tanksController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Tanks used',
                  prefixIcon: Icon(Icons.water_drop_outlined),
                ),
                validator: (value) {
                  final tanks = int.tryParse(value ?? '');
                  if (tanks == null || tanks <= 0) {
                    return 'Enter tanks greater than zero';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 20),
              ElevatedButton.icon(
                onPressed: () {
                  if (!formKey.currentState!.validate()) return;
                  Navigator.of(sheetContext).pop((
                    double.parse(acresController.text),
                    int.parse(tanksController.text),
                  ));
                },
                icon: const Icon(Icons.check_circle_outline),
                label: const Text('Save Task Completion'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.primaryGreen,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
              ),
            ],
          ),
        ),
      ),
    );
    acresController.dispose();
    tanksController.dispose();
    if (result == null || !mounted || _savingFarmerId != null) return;

    setState(() => _savingFarmerId = farmer.id);
    try {
      final saved = await ApiService.submitFarmerLog(
        missionId: _mission.id,
        farmerId: farmer.id,
        acres: result.$1,
        tanks: result.$2,
        geotagPhoto: farmer.geotagPhoto,
      );
      if (!saved) {
        throw Exception('The server did not save this task completion.');
      }

      if (!mounted) return;
      setState(() {
        farmer.completedAcres = result.$1;
        farmer.completedTanks = result.$2;
        farmer.isCompleted = true;
        farmer.pendingReason = null;
        farmer.completedAt = DateTime.now();
        if (_mission.farmers.every((item) => item.isCompleted)) {
          _mission.status = 'Completed';
        }
        _savingFarmerId = null;
      });
    } catch (error) {
      if (mounted) {
        setState(() => _savingFarmerId = null);
        _showError('Task completion was not saved: $error');
      }
    }
  }

  Future<void> _markTaskPending(FarmerModel farmer) async {
    if (farmer.isCompleted || _savingFarmerId != null) return;

    final formKey = GlobalKey<FormState>();
    final reasonController = TextEditingController(
      text: farmer.pendingReason ?? '',
    );
    final reason = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetContext) => Padding(
        padding: EdgeInsets.fromLTRB(
          20,
          20,
          20,
          MediaQuery.of(sheetContext).viewInsets.bottom + 20,
        ),
        child: Form(
          key: formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Mark Pending: ${farmer.name}',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: reasonController,
                maxLength: 500,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Reason for pending',
                  hintText: 'Explain why this task could not be completed',
                  alignLabelWithHint: true,
                  prefixIcon: Icon(Icons.pending_actions),
                ),
                validator: (value) => value == null || value.trim().isEmpty
                    ? 'A reason is required'
                    : null,
              ),
              const SizedBox(height: 12),
              ElevatedButton.icon(
                onPressed: () {
                  if (!formKey.currentState!.validate()) return;
                  Navigator.of(sheetContext).pop(reasonController.text.trim());
                },
                icon: const Icon(Icons.save_outlined),
                label: const Text('Save Pending Status'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.primaryGreen,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
              ),
            ],
          ),
        ),
      ),
    );
    reasonController.dispose();
    if (reason == null || !mounted || _savingFarmerId != null) return;

    setState(() => _savingFarmerId = farmer.id);
    try {
      final saved = await ApiService.submitFarmerLog(
        missionId: _mission.id,
        farmerId: farmer.id,
        status: 'pending',
        pendingReason: reason,
      );
      if (!saved) {
        throw Exception('The server did not save this pending status.');
      }

      if (!mounted) return;
      setState(() {
        farmer.pendingReason = reason;
        farmer.completedAcres = 0;
        farmer.completedTanks = 0;
        farmer.completedAt = null;
        farmer.isCompleted = false;
        _savingFarmerId = null;
      });
    } catch (error) {
      if (mounted) {
        setState(() => _savingFarmerId = null);
        _showError('Pending status was not saved: $error');
      }
    }
  }

  Future<void> _submitDailyReport() async {
    final photo = _arrivalPhoto;
    if (photo == null || photo.photoUrl == null) {
      _showError('Capture and upload the arrival geotag photo first.');
      return;
    }
    if (_mission.farmers.isEmpty ||
        _mission.farmers.any(
          (farmer) =>
              !farmer.isCompleted &&
              (farmer.pendingReason == null ||
                  farmer.pendingReason!.trim().isEmpty),
        )) {
      _showError('Complete each task or mark it pending with a reason.');
      return;
    }

    setState(() => _isSubmittingReport = true);
    try {
      await ApiService.submitMissionReport(
        missionId: _mission.id,
        pilotName: _mission.pilotName,
        completedFarmers: _mission.completedFarmersCount,
        totalAcres: _mission.farmers.fold(
          0,
          (total, farmer) => total + farmer.completedAcres,
        ),
        totalTanks: _mission.totalCompletedTanks,
        geotagPhoto: photo,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          backgroundColor: AppTheme.primaryGreen,
          content: Text(
            'Mission report sent to Sales Officer, Field Officer, and Admin.',
          ),
        ),
      );
      Navigator.of(context).pop();
    } catch (error) {
      if (!mounted) return;
      setState(() => _isSubmittingReport = false);
      _showError('Mission report was not submitted: $error');
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message.replaceFirst('Exception: ', ''))),
    );
  }

  @override
  Widget build(BuildContext context) {
    final allTasksResolved = _mission.farmers.isNotEmpty &&
        _mission.farmers.every(
          (farmer) =>
              farmer.isCompleted ||
              (farmer.pendingReason?.trim().isNotEmpty ?? false),
        );
    final reportReady =
        ApiService.useLiveBackend &&
        allTasksResolved &&
        _arrivalPhoto?.photoUrl != null;

    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: const CustomAppBar(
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
                    _buildMissionSummary(),
                    if (!ApiService.useLiveBackend) ...[
                      const SizedBox(height: 12),
                      _buildBackendNotice(),
                    ],
                    const SizedBox(height: 14),
                    _buildArrivalPhotoCard(),
                    const SizedBox(height: 18),
                    const Text(
                      'Field Tasks',
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.textDark,
                      ),
                    ),
                    const SizedBox(height: 10),
                    for (final farmer in _mission.farmers)
                      _buildTaskCard(farmer),
                  ],
                ),
              ),
            ),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: const BoxDecoration(
                color: Colors.white,
                border: Border(top: BorderSide(color: AppTheme.borderLight)),
              ),
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: reportReady && !_isSubmittingReport
                      ? _submitDailyReport
                      : null,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.primaryGreen,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  child: Text(
                    _isSubmittingReport
                        ? 'Submitting report...'
                        : 'Submit Daily Mission Report',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMissionSummary() {
    final pendingCount = _mission.farmers
        .where(
          (farmer) =>
              !farmer.isCompleted &&
              (farmer.pendingReason?.trim().isNotEmpty ?? false),
        )
        .length;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.borderLight),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            _mission.title,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
          ),
          const SizedBox(height: 5),
          Text(
            '${_mission.farmName} • ${_mission.date}',
            style: const TextStyle(color: AppTheme.textMuted, fontSize: 12),
          ),
          const Divider(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Pilot: ${_mission.pilotName}'),
              Text(
                '${_mission.completedFarmersCount} completed • $pendingCount pending',
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            'Completed: ${_mission.farmers.fold<double>(0, (total, farmer) => total + farmer.completedAcres)} acres • ${_mission.totalCompletedTanks} tanks',
            style: const TextStyle(
              fontSize: 12,
              color: AppTheme.primaryGreen,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildArrivalPhotoCard() {
    final photo = _arrivalPhoto;
    final photoUrl = photo?.photoUrl;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: photoUrl == null ? AppTheme.borderLight : AppTheme.borderGreen,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            'Arrival Geotag Photo',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
          ),
          const SizedBox(height: 4),
          Text(
            !ApiService.useLiveBackend
                ? 'Enable the live backend in Profile / Settings to upload arrival photos.'
                : _arrivalFarmer == null
                ? 'No field is assigned to this mission.'
                : 'Capture at ${_arrivalFarmer!.location} before completing the first field task.',
            style: const TextStyle(fontSize: 12, color: AppTheme.textMuted),
          ),
          const SizedBox(height: 12),
          if (photo == null || photoUrl == null)
            ElevatedButton.icon(
              onPressed:
                  _arrivalFarmer == null ||
                      _isUploadingArrival ||
                      !ApiService.useLiveBackend
                  ? null
                  : _captureArrivalPhoto,
              icon: _isUploadingArrival
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Icon(Icons.camera_alt_outlined),
              label: Text(
                _isUploadingArrival
                    ? 'Uploading geotag photo...'
                    : 'Capture & Upload Arrival Photo',
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primaryGreen,
                padding: const EdgeInsets.symmetric(vertical: 13),
              ),
            )
          else
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(
                      Icons.verified,
                      color: AppTheme.primaryGreen,
                      size: 18,
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        '${photo.filename} uploaded',
                        style: const TextStyle(
                          color: AppTheme.primaryGreen,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    TextButton(
                      onPressed:
                          _isUploadingArrival || !ApiService.useLiveBackend
                          ? null
                          : _captureArrivalPhoto,
                      child: const Text('Retake'),
                    ),
                  ],
                ),
                Text(
                  '${photo.locationName}\n${photo.timestamp}\n${photo.latitude.toStringAsFixed(6)}, ${photo.longitude.toStringAsFixed(6)}',
                  style: const TextStyle(
                    fontSize: 11,
                    color: AppTheme.textMuted,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 10),
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Image.network(
                    photoUrl,
                    height: 180,
                    width: double.infinity,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) => Container(
                      height: 100,
                      alignment: Alignment.center,
                      color: AppTheme.surfaceMuted,
                      child: const Text(
                        'Uploaded photo preview unavailable',
                        style: TextStyle(
                          color: AppTheme.textMuted,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }

  Widget _buildTaskCard(FarmerModel farmer) {
    final isArrivalTask = farmer.id == _arrivalFarmer?.id;
    final isSaving = _savingFarmerId == farmer.id;
    final canComplete =
        !farmer.isCompleted &&
        !isSaving &&
        _savingFarmerId == null &&
        ApiService.useLiveBackend &&
        (!isArrivalTask || _arrivalPhoto?.photoUrl != null);

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: farmer.isCompleted
              ? AppTheme.borderGreen
              : AppTheme.borderLight,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '${farmer.name} • ${farmer.location}',
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: AppTheme.textDark,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            farmer.isCompleted
                ? 'Completed: ${farmer.completedAcres} acres • ${farmer.completedTanks} tanks'
                : 'Planned: ${farmer.plannedAcres} acres • ${farmer.plannedTanks} tanks',
            style: const TextStyle(fontSize: 12, color: AppTheme.textMuted),
          ),
          if (!farmer.isCompleted && farmer.pendingReason != null) ...[
            const SizedBox(height: 5),
            Text(
              'Pending reason: ${farmer.pendingReason}',
              style: const TextStyle(
                fontSize: 12,
                color: Color(0xFF92400E),
              ),
            ),
          ],
          if (isArrivalTask) ...[
            const SizedBox(height: 4),
            const Text(
              'First field task',
              style: TextStyle(
                fontSize: 11,
                color: AppTheme.primaryGreen,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            child: farmer.isCompleted
                ? OutlinedButton.icon(
                    onPressed: null,
                    icon: const Icon(Icons.check_circle_outline),
                    label: const Text('Task Completed'),
                  )
                : Row(
                    children: [
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: canComplete
                              ? () => _completeTask(farmer)
                              : null,
                          icon: isSaving
                              ? const SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                )
                              : const Icon(Icons.check_circle_outline),
                          label: Text(
                            isSaving ? 'Saving...' : 'Complete Task',
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppTheme.primaryGreen,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: !ApiService.useLiveBackend ||
                                  _savingFarmerId != null
                              ? null
                              : () => _markTaskPending(farmer),
                          icon: const Icon(Icons.pending_actions),
                          label: const Text('Pending'),
                        ),
                      ),
                    ],
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildBackendNotice() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFFFFBEB),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFFFDE68A)),
      ),
      child: const Text(
        'Enable the live backend in Profile / Settings to upload photos and submit mission reports.',
        style: TextStyle(fontSize: 12, color: Color(0xFF92400E)),
      ),
    );
  }
}
