import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../models/billing_model.dart';
import '../services/mock_data_service.dart';
import '../widgets/custom_app_bar.dart';
import '../widgets/tanks_bar_chart.dart';
import '../widgets/bottom_nav_bar.dart';
import 'owner_financial_report_screen.dart';
import 'task_assignment_screen.dart';
import 'profile_settings_screen.dart';

class OwnerMonthlyOverviewScreen extends StatefulWidget {
  const OwnerMonthlyOverviewScreen({super.key});

  @override
  State<OwnerMonthlyOverviewScreen> createState() =>
      _OwnerMonthlyOverviewScreenState();
}

class _OwnerMonthlyOverviewScreenState extends State<OwnerMonthlyOverviewScreen> {
  int _navIndex = 0;
  late MonthOverviewModel _overview;

  @override
  void initState() {
    super.initState();
    _overview = MockDataService.getOctoberOverview();
  }

  void _onBottomNavTapped(int index) {
    setState(() => _navIndex = index);
    if (index == 1) {
      Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => const OwnerFinancialReportScreen()),
      );
    } else if (index == 2) {
      Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => const TaskAssignmentScreen(role: 'Admin / Owner')),
      );
    } else if (index == 3) {
      Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => const ProfileSettingsScreen()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: CustomAppBar(
        title: 'October 2025 Performance',
        showBackButton: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.table_chart_outlined, color: Colors.white),
            tooltip: 'Financial Table',
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => const OwnerFinancialReportScreen(),
                ),
              );
            },
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Header Banner Card (matching screenshot with Company and Total Tank Covered)
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF1E3A8A), Color(0xFF1E7E34)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(14),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.08),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Company: ${_overview.company}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Total Tank Covered:',
                          style: TextStyle(
                            color: Colors.white70,
                            fontSize: 13,
                          ),
                        ),
                        Text(
                          '${_overview.totalTanksCovered.toString().replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (Match m) => '${m[1]},')}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),

              // 3-Column Metrics Row (Total Revenue, Active Pilots, Farmers Served)
              Row(
                children: [
                  Expanded(
                    child: _buildSummaryCard(
                      title: 'Total Revenue (₹):',
                      value: '6,27,500',
                      textColor: AppTheme.textDark,
                      isHighlight: true,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _buildSummaryCard(
                      title: 'Active Pilots',
                      value: '${_overview.activePilots}',
                      textColor: AppTheme.textDark,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _buildSummaryCard(
                      title: 'Farmers Served',
                      value: '${_overview.farmersServed}',
                      textColor: AppTheme.textDark,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Daily Tanks Covered Bar Chart
              TanksBarChart(stats: _overview.dailyChartStats),
              const SizedBox(height: 16),

              // Recent Activity Section
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppTheme.borderLight),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Recent Activity',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                            color: AppTheme.textDark,
                          ),
                        ),
                        GestureDetector(
                          onTap: () {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => const OwnerFinancialReportScreen(),
                              ),
                            );
                          },
                          child: const Text(
                            'View Billing Table →',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: AppTheme.primaryGreen,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    _buildActivityItem(
                      pilotName: 'Pilot Rajesh K.',
                      action: 'completed 7 farmers at Greenfields Farm',
                      tanks: '280 Tanks',
                      avatarColor: Colors.blue.shade100,
                    ),
                    const Divider(height: 18, color: AppTheme.borderLight),
                    _buildActivityItem(
                      pilotName: 'Pilot Amit S.',
                      action: 'completed 5 farmers at Sunset Orchards',
                      tanks: '195 Tanks',
                      avatarColor: Colors.teal.shade100,
                    ),
                    const Divider(height: 18, color: AppTheme.borderLight),
                    _buildActivityItem(
                      pilotName: 'Pilot Manoj V.',
                      action: 'completed 6 farmers at Highfield Agro',
                      tanks: '210 Tanks',
                      avatarColor: Colors.amber.shade100,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Quick Action Button to Billing Table
              ElevatedButton.icon(
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => const OwnerFinancialReportScreen(),
                    ),
                  );
                },
                icon: const Icon(Icons.receipt_long_outlined),
                label: const Text('Open Full Financial & Billing Summary'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.primaryGreen,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: CustomBottomNavBar(
        currentIndex: _navIndex,
        onTap: _onBottomNavTapped,
        isOwner: true,
      ),
    );
  }

  Widget _buildSummaryCard({
    required String title,
    required String value,
    required Color textColor,
    bool isHighlight = false,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: isHighlight ? AppTheme.borderGreen : AppTheme.borderLight,
          width: isHighlight ? 1.5 : 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w500,
              color: AppTheme.textMuted,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            value,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: isHighlight ? AppTheme.primaryGreen : textColor,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActivityItem({
    required String pilotName,
    required String action,
    required String tanks,
    required Color avatarColor,
  }) {
    return Row(
      children: [
        CircleAvatar(
          radius: 18,
          backgroundColor: avatarColor,
          child: const Icon(Icons.person, color: AppTheme.textDark, size: 20),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '$pilotName $action',
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: AppTheme.textDark,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                tanks,
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.primaryGreen,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
