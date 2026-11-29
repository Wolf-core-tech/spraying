class BillingRowModel {
  final String date;
  final int farmers;
  final int tanks;
  final double amount;
  final String status; // 'Paid' or 'Pending'

  const BillingRowModel({
    required this.date,
    required this.farmers,
    required this.tanks,
    required this.amount,
    required this.status,
  });

  factory BillingRowModel.fromJson(Map<String, dynamic> json) {
    return BillingRowModel(
      date: json['date'] ?? '',
      farmers: (json['farmers'] as num?)?.toInt() ?? 0,
      tanks: (json['tanks'] as num?)?.toInt() ?? 0,
      amount: (json['amount'] as num?)?.toDouble() ?? 0.0,
      status: json['status'] ?? 'Pending',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'date': date,
      'farmers': farmers,
      'tanks': tanks,
      'amount': amount,
      'status': status,
    };
  }
}

class MonthOverviewModel {
  final String month;
  final String company;
  final double totalRevenue;
  final int activePilots;
  final int farmersServed;
  final int totalTanksCovered;
  final double ratePerTank;
  final List<BillingRowModel> dailyRows;
  final List<DailyTankStat> dailyChartStats;

  const MonthOverviewModel({
    required this.month,
    required this.company,
    required this.totalRevenue,
    required this.activePilots,
    required this.farmersServed,
    required this.totalTanksCovered,
    required this.ratePerTank,
    required this.dailyRows,
    required this.dailyChartStats,
  });
}

class DailyTankStat {
  final String label;
  final int tanks;

  const DailyTankStat(this.label, this.tanks);
}
