import 'package:flutter/material.dart';
import '../models/mission_model.dart';
import '../models/farmer_model.dart';
import '../theme/app_theme.dart';
import '../widgets/custom_app_bar.dart';

class TaskAssignmentScreen extends StatefulWidget {
  final String role; // 'Field Officer' or 'Sales Officer' or 'Admin / Owner'

  const TaskAssignmentScreen({super.key, required this.role});

  @override
  State<TaskAssignmentScreen> createState() => _TaskAssignmentScreenState();
}

class _TaskAssignmentScreenState extends State<TaskAssignmentScreen> {
  final _companyController = TextEditingController(text: 'AgriSolutions');
  final _farmController = TextEditingController(text: 'Sunset Valley Orchards');
  final _dateController = TextEditingController(text: 'Oct 27, 2025');

  String _selectedPilot = 'Rajesh K.';
  String _selectedShift = 'Morning Shift - 07:00 AM';

  final List<FarmerModel> _farmers = [
    FarmerModel(
      id: 'f-1',
      name: 'Ramesh Patel',
      location: 'Sector 1, Village A',
      plannedAcres: 12.0,
      plannedTanks: 4,
    ),
    FarmerModel(
      id: 'f-2',
      name: 'Suresh Kumar',
      location: 'Sector 2, Village A',
      plannedAcres: 10.0,
      plannedTanks: 3,
    ),
    FarmerModel(
      id: 'f-3',
      name: 'Anil Deshmukh',
      location: 'Sector 3, Village B',
      plannedAcres: 15.0,
      plannedTanks: 5,
    ),
  ];

  @override
  void dispose() {
    _companyController.dispose();
    _farmController.dispose();
    _dateController.dispose();
    super.dispose();
  }

  void _addFarmerDialog() {
    final nameCtrl = TextEditingController();
    final locCtrl = TextEditingController();
    final acresCtrl = TextEditingController();
    final tanksCtrl = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          title: const Text('Add Farmer to Mission', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: 'Farmer Name')),
                const SizedBox(height: 10),
                TextField(controller: locCtrl, decoration: const InputDecoration(labelText: 'Village / Location')),
                const SizedBox(height: 10),
                TextField(controller: acresCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Planned Acres')),
                const SizedBox(height: 10),
                TextField(controller: tanksCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Estimated Tanks')),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancel', style: TextStyle(color: AppTheme.textMuted)),
            ),
            ElevatedButton(
              onPressed: () {
                if (nameCtrl.text.isNotEmpty) {
                  setState(() {
                    _farmers.add(
                      FarmerModel(
                        id: 'f-${DateTime.now().millisecondsSinceEpoch}',
                        name: nameCtrl.text,
                        location: locCtrl.text.isEmpty ? 'Village A' : locCtrl.text,
                        plannedAcres: double.tryParse(acresCtrl.text) ?? 10.0,
                        plannedTanks: int.tryParse(tanksCtrl.text) ?? 3,
                      ),
                    );
                  });
                }
                Navigator.pop(ctx);
              },
              style: ElevatedButton.styleFrom(backgroundColor: AppTheme.primaryGreen),
              child: const Text('Add'),
            ),
          ],
        );
      },
    );
  }

  void _dispatchMission() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: AppTheme.primaryGreen,
        content: Text(
          'Mission ticket created! Assigned to $_selectedPilot with ${_farmers.length} farmers.',
        ),
      ),
    );
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: CustomAppBar(
        title: '${widget.role}: Task Assignment',
        showBackButton: true,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Ticket Header
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppTheme.borderLight),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Mission Ticket Details',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.textDark,
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _dateController,
                      decoration: const InputDecoration(
                        labelText: 'Scheduled Date',
                        prefixIcon: Icon(Icons.calendar_today, size: 20),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _companyController,
                      decoration: const InputDecoration(
                        labelText: 'Company / Collab Partner',
                        prefixIcon: Icon(Icons.business_outlined, size: 20),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _farmController,
                      decoration: const InputDecoration(
                        labelText: 'Farm / Area Name',
                        prefixIcon: Icon(Icons.location_on_outlined, size: 20),
                      ),
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      value: _selectedPilot,
                      decoration: const InputDecoration(
                        labelText: 'Assign Drone Pilot',
                        prefixIcon: Icon(Icons.person_pin_outlined, size: 20),
                      ),
                      items: const [
                        DropdownMenuItem(value: 'Rajesh K.', child: Text('Pilot: Rajesh K. (Available)')),
                        DropdownMenuItem(value: 'Amit S.', child: Text('Pilot: Amit S. (Available)')),
                        DropdownMenuItem(value: 'Manoj V.', child: Text('Pilot: Manoj V. (Available)')),
                      ],
                      onChanged: (val) {
                        if (val != null) setState(() => _selectedPilot = val);
                      },
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      value: _selectedShift,
                      decoration: const InputDecoration(
                        labelText: 'Shift Time',
                        prefixIcon: Icon(Icons.access_time, size: 20),
                      ),
                      items: const [
                        DropdownMenuItem(value: 'Morning Shift - 07:00 AM', child: Text('Morning Shift - 07:00 AM')),
                        DropdownMenuItem(value: 'Afternoon Shift - 01:00 PM', child: Text('Afternoon Shift - 01:00 PM')),
                      ],
                      onChanged: (val) {
                        if (val != null) setState(() => _selectedShift = val);
                      },
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Farmers list
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Planned Farmers (${_farmers.length})',
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.textDark,
                    ),
                  ),
                  TextButton.icon(
                    onPressed: _addFarmerDialog,
                    icon: const Icon(Icons.add, color: AppTheme.primaryGreen, size: 18),
                    label: const Text(
                      'Add Farmer',
                      style: TextStyle(color: AppTheme.primaryGreen, fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),

              ..._farmers.map((farmer) {
                return Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: AppTheme.borderLight),
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: AppTheme.surfaceMuted,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.person_outline, size: 20, color: AppTheme.primaryGreen),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              farmer.name,
                              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                            ),
                            Text(
                              '${farmer.location} • Planned: ${farmer.plannedAcres.toInt()} Acres, ${farmer.plannedTanks} Tanks',
                              style: const TextStyle(fontSize: 11, color: AppTheme.textMuted),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete_outline, color: Colors.redAccent, size: 20),
                        onPressed: () {
                          setState(() {
                            _farmers.removeWhere((f) => f.id == farmer.id);
                          });
                        },
                      ),
                    ],
                  ),
                );
              }),
              const SizedBox(height: 16),

              // Dispatch Button
              ElevatedButton.icon(
                onPressed: _dispatchMission,
                icon: const Icon(Icons.send_outlined),
                label: const Text('Create & Dispatch Mission Ticket'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.primaryGreen,
                  padding: const EdgeInsets.symmetric(vertical: 15),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
