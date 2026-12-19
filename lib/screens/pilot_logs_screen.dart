import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../models/farmer_model.dart';
import '../models/mission_model.dart';
import '../theme/app_theme.dart';

class PilotLogsScreen extends StatelessWidget {
  final String pilotName;
  final List<MissionModel> missions;
  final double ratePerTank;
  final int initialTab;

  const PilotLogsScreen({
    super.key,
    required this.pilotName,
    required this.missions,
    required this.ratePerTank,
    this.initialTab = 0,
  });

  List<_PilotLogEntry> _entries() {
    final entries = <_PilotLogEntry>[];
    for (final mission in missions) {
      final missionDate = _parseMissionDate(mission.date);
      for (final farmer in mission.farmers) {
        final date = farmer.completedAt ?? missionDate;
        if (date != null) {
          entries.add(_PilotLogEntry(farmer: farmer, date: date));
        }
      }
    }
    return entries;
  }

  DateTime? _parseMissionDate(String value) {
    final parsed = DateTime.tryParse(value);
    if (parsed != null) return parsed;
    try {
      return DateFormat('MMM d, yyyy').parseStrict(value);
    } on FormatException {
      return null;
    }
  }

  List<MapEntry<DateTime, List<_PilotLogEntry>>> _periods({
    required bool monthly,
  }) {
    final grouped = <DateTime, List<_PilotLogEntry>>{};
    for (final entry in _entries()) {
      final date = entry.date;
      final key = DateTime(
        date.year,
        date.month,
        monthly ? 1 : date.day,
      );
      grouped.putIfAbsent(key, () => []).add(entry);
    }
    final periods = grouped.entries.toList()
      ..sort((left, right) => right.key.compareTo(left.key));
    return periods;
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      initialIndex: initialTab,
      child: Scaffold(
        backgroundColor: AppTheme.background,
        appBar: AppBar(
          title: Text('$pilotName — Pilot Logs'),
          bottom: const TabBar(
            tabs: [
              Tab(text: 'Daily Log'),
              Tab(text: 'Monthly Log'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            _buildPeriodList(context, monthly: false),
            _buildPeriodList(context, monthly: true),
          ],
        ),
      ),
    );
  }

  Widget _buildPeriodList(BuildContext context, {required bool monthly}) {
    final periods = _periods(monthly: monthly);
    if (periods.isEmpty) {
      return Center(
        child: Text(
          'No ${monthly ? 'monthly' : 'daily'} logs recorded for $pilotName.',
          textAlign: TextAlign.center,
          style: const TextStyle(color: AppTheme.textMuted),
        ),
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: periods.length,
      separatorBuilder: (_, _) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final period = periods[index];
        final title = monthly
            ? DateFormat('MMMM yyyy').format(period.key)
            : DateFormat('MMMM d, yyyy').format(period.key);
        return _buildPeriodCard(
          title: title,
          entries: period.value,
        );
      },
    );
  }

  Widget _buildPeriodCard({
    required String title,
    required List<_PilotLogEntry> entries,
  }) {
    final completed = entries.where((entry) => entry.farmer.isCompleted);
    final pending = entries
        .where(
          (entry) =>
              !entry.farmer.isCompleted &&
              (entry.farmer.pendingReason?.trim().isNotEmpty ?? false),
        )
        .toList();
    final acres = completed.fold<double>(
      0,
      (total, entry) => total + entry.farmer.completedAcres,
    );
    final tanksCovered = completed.fold<int>(
      0,
      (total, entry) => total + entry.farmer.completedTanks,
    );
    final plannedTankCount = entries.fold<int>(
      0,
      (total, entry) => total + entry.farmer.plannedTanks,
    );

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.borderLight),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: AppTheme.textDark,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            '${completed.length} completed • ${pending.length} pending',
            style: const TextStyle(fontSize: 12, color: AppTheme.textMuted),
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _buildMetric('Acres covered', '${acres.toStringAsFixed(1)} ac'),
              _buildMetric('Tanks covered', '$tanksCovered'),
              _buildMetric('Total tank count', '$plannedTankCount'),
              _buildMetric('Per-tank rate', _formatCurrency(ratePerTank)),
              _buildMetric(
                'Total earnings',
                _formatCurrency(tanksCovered * ratePerTank),
              ),
            ],
          ),
          if (pending.isNotEmpty) ...[
            const Divider(height: 24),
            for (final entry in pending)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Text(
                  'Pending: ${entry.farmer.name} — ${entry.farmer.pendingReason}',
                  style: const TextStyle(
                    fontSize: 12,
                    color: Color(0xFF92400E),
                  ),
                ),
              ),
          ],
        ],
      ),
    );
  }

  Widget _buildMetric(String label, String value) {
    return SizedBox(
      width: 145,
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: AppTheme.surfaceMuted,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: const TextStyle(fontSize: 10, color: AppTheme.textMuted),
            ),
            const SizedBox(height: 4),
            Text(
              value,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.bold,
                color: AppTheme.primaryGreen,
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _formatCurrency(double amount) => '₹ ${amount.toStringAsFixed(2)}';
}

class _PilotLogEntry {
  final FarmerModel farmer;
  final DateTime date;

  const _PilotLogEntry({
    required this.farmer,
    required this.date,
  });
}
