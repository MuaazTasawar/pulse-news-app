// lib/features/markets/models/alert_model.dart

class StockAlert {
  final int? id;
  final String symbol;
  final String name;
  final double targetPrice;
  final String condition; // 'above' or 'below'
  final bool isActive;
  final DateTime createdAt;
  final DateTime? triggeredAt;

  StockAlert({
    this.id,
    required this.symbol,
    required this.name,
    required this.targetPrice,
    required this.condition,
    this.isActive = true,
    required this.createdAt,
    this.triggeredAt,
  });

  Map<String, dynamic> toMap() => {
        if (id != null) 'id': id,
        'symbol': symbol,
        'name': name,
        'targetPrice': targetPrice,
        'condition': condition,
        'isActive': isActive ? 1 : 0,
        'createdAt': createdAt.toIso8601String(),
        'triggeredAt': triggeredAt?.toIso8601String(),
      };

  factory StockAlert.fromMap(Map<String, dynamic> m) => StockAlert(
        id: m['id'] as int?,
        symbol: m['symbol'],
        name: m['name'],
        targetPrice: (m['targetPrice'] as num).toDouble(),
        condition: m['condition'],
        isActive: (m['isActive'] as int) == 1,
        createdAt: DateTime.parse(m['createdAt']),
        triggeredAt: m['triggeredAt'] != null
            ? DateTime.parse(m['triggeredAt'])
            : null,
      );
}
