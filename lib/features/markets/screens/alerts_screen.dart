// lib/features/markets/screens/alerts_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/constants/app_constants.dart';
import '../providers/alerts_provider.dart';
import '../models/alert_model.dart';

class AlertsScreen extends StatefulWidget {
  const AlertsScreen({super.key});

  @override
  State<AlertsScreen> createState() => _AlertsScreenState();
}

class _AlertsScreenState extends State<AlertsScreen> {
  @override
  void initState() {
    super.initState();
    context.read<AlertsProvider>().load();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final provider = context.watch<AlertsProvider>();

    return Scaffold(
      appBar: AppBar(
        title: Text('PRICE ALERTS',
            style: GoogleFonts.spaceMono(
                color: AppColors.cyan,
                fontSize: 16,
                fontWeight: FontWeight.bold,
                letterSpacing: 3)),
        actions: [
          IconButton(
            icon: const Icon(Icons.add_rounded, color: AppColors.cyan),
            onPressed: () => _showAddAlert(context),
          ),
        ],
      ),
      body: provider.alerts.isEmpty
          ? _buildEmpty(context, isDark)
          : _buildList(context, provider, isDark),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppColors.cyan,
        foregroundColor: Colors.black,
        icon: const Icon(Icons.add_alarm_rounded),
        label: Text('New Alert',
            style: GoogleFonts.spaceMono(fontWeight: FontWeight.bold)),
        onPressed: () => _showAddAlert(context),
      ),
    );
  }

  Widget _buildEmpty(BuildContext context, bool isDark) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.add_alarm_outlined,
              size: 64,
              color:
                  isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted),
          const SizedBox(height: 16),
          Text('No price alerts',
              style: Theme.of(context).textTheme.headlineSmall),
          const SizedBox(height: 8),
          Text('Get notified when stocks, gold or oil\nhit your target price.',
              style: Theme.of(context).textTheme.bodySmall,
              textAlign: TextAlign.center),
        ],
      ),
    );
  }

  Widget _buildList(
      BuildContext context, AlertsProvider provider, bool isDark) {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: provider.alerts.length,
      itemBuilder: (context, i) {
        final alert = provider.alerts[i];
        return Dismissible(
          key: Key(alert.id.toString()),
          direction: DismissDirection.endToStart,
          background: Container(
            alignment: Alignment.centerRight,
            padding: const EdgeInsets.only(right: 20),
            decoration: BoxDecoration(
              color: AppColors.red.withOpacity(0.8),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.delete_outline_rounded,
                color: Colors.white, size: 28),
          ),
          onDismissed: (_) => provider.deleteAlert(alert.id!),
          child: _AlertCard(alert: alert, isDark: isDark),
        );
      },
    );
  }

  void _showAddAlert(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _AddAlertSheet(
        onAdd: (alert) => context.read<AlertsProvider>().addAlert(alert),
      ),
    );
  }
}

class _AlertCard extends StatelessWidget {
  final StockAlert alert;
  final bool isDark;
  const _AlertCard({required this.alert, required this.isDark});

  @override
  Widget build(BuildContext context) {
    final isAbove = alert.condition == 'above';
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkCard : AppColors.lightCard,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: alert.isActive
              ? AppColors.cyan.withOpacity(0.3)
              : (isDark ? AppColors.darkBorder : AppColors.lightBorder),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: (isAbove ? AppColors.green : AppColors.red)
                  .withOpacity(0.12),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                  color: (isAbove ? AppColors.green : AppColors.red)
                      .withOpacity(0.4)),
            ),
            child: Icon(
              isAbove ? Icons.trending_up_rounded : Icons.trending_down_rounded,
              color: isAbove ? AppColors.green : AppColors.red,
              size: 22,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(alert.name,
                    style: Theme.of(context).textTheme.titleMedium),
                Text(
                  '${alert.symbol}  •  ${isAbove ? 'Above' : 'Below'}  \$${alert.targetPrice.toStringAsFixed(2)}',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ),
          _statusBadge(alert),
        ],
      ),
    );
  }

  Widget _statusBadge(StockAlert alert) {
    final (label, color) = alert.isActive
        ? ('ACTIVE', AppColors.green)
        : ('TRIGGERED', AppColors.orange);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: color.withOpacity(0.4)),
      ),
      child: Text(label,
          style: GoogleFonts.spaceMono(
              color: color, fontSize: 9, fontWeight: FontWeight.bold)),
    );
  }
}

class _AddAlertSheet extends StatefulWidget {
  final Function(StockAlert) onAdd;
  const _AddAlertSheet({required this.onAdd});

  @override
  State<_AddAlertSheet> createState() => _AddAlertSheetState();
}

class _AddAlertSheetState extends State<_AddAlertSheet> {
  String _selectedSymbol = 'AAPL';
  String _condition = 'above';
  final _priceController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: EdgeInsets.fromLTRB(
          20, 20, 20, MediaQuery.of(context).viewInsets.bottom + 20),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        border: Border(
          top: BorderSide(
              color: isDark ? AppColors.darkBorder : AppColors.lightBorder),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 40, height: 4,
              decoration: BoxDecoration(
                  color:
                      isDark ? AppColors.darkBorder : AppColors.lightBorder,
                  borderRadius: BorderRadius.circular(2)),
            ),
          ),
          const SizedBox(height: 16),
          Text('CREATE PRICE ALERT',
              style: GoogleFonts.spaceMono(
                  color: AppColors.cyan,
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 2)),
          const SizedBox(height: 20),
          // Symbol Picker
          Text('Asset', style: Theme.of(context).textTheme.labelLarge),
          const SizedBox(height: 8),
          SizedBox(
            height: 44,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: AppConstants.marketSymbols.map((s) {
                final isSelected = _selectedSymbol == s['symbol'];
                return GestureDetector(
                  onTap: () =>
                      setState(() => _selectedSymbol = s['symbol']!),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 150),
                    margin: const EdgeInsets.only(right: 8),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 8),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? AppColors.cyan
                          : (isDark
                              ? AppColors.darkCard
                              : AppColors.lightCard),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                          color: isSelected
                              ? AppColors.cyan
                              : (isDark
                                  ? AppColors.darkBorder
                                  : AppColors.lightBorder)),
                    ),
                    child: Text(
                      s['name']!,
                      style: GoogleFonts.spaceMono(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: isSelected ? Colors.black : null),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 16),
          // Condition
          Text('Condition', style: Theme.of(context).textTheme.labelLarge),
          const SizedBox(height: 8),
          Row(
            children: [
              _conditionBtn(isDark, 'above', '📈 Above'),
              const SizedBox(width: 8),
              _conditionBtn(isDark, 'below', '📉 Below'),
            ],
          ),
          const SizedBox(height: 16),
          // Target price
          Text('Target Price (\$)',
              style: Theme.of(context).textTheme.labelLarge),
          const SizedBox(height: 8),
          TextField(
            controller: _priceController,
            keyboardType:
                const TextInputType.numberWithOptions(decimal: true),
            style: Theme.of(context).textTheme.bodyLarge,
            decoration: InputDecoration(
              hintText: '0.00',
              prefixText: '\$ ',
              filled: true,
              fillColor: isDark ? AppColors.darkCard : AppColors.lightCard,
              border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: BorderSide(
                      color: isDark
                          ? AppColors.darkBorder
                          : AppColors.lightBorder)),
              enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: BorderSide(
                      color: isDark
                          ? AppColors.darkBorder
                          : AppColors.lightBorder)),
              focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide:
                      const BorderSide(color: AppColors.cyan, width: 1.5)),
            ),
          ),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.cyan,
                foregroundColor: Colors.black,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10)),
              ),
              onPressed: _submit,
              child: Text('Set Alert',
                  style: GoogleFonts.spaceMono(
                      fontWeight: FontWeight.bold, fontSize: 14)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _conditionBtn(bool isDark, String value, String label) {
    final isSelected = _condition == value;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _condition = value),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: isSelected
                ? AppColors.cyan
                : (isDark ? AppColors.darkCard : AppColors.lightCard),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
                color: isSelected
                    ? AppColors.cyan
                    : (isDark
                        ? AppColors.darkBorder
                        : AppColors.lightBorder)),
          ),
          child: Text(label,
              textAlign: TextAlign.center,
              style: GoogleFonts.spaceMono(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: isSelected ? Colors.black : null)),
        ),
      ),
    );
  }

  void _submit() {
    final price = double.tryParse(_priceController.text);
    if (price == null || price <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a valid price')),
      );
      return;
    }
    final symbolInfo = AppConstants.marketSymbols
        .firstWhere((s) => s['symbol'] == _selectedSymbol);
    widget.onAdd(StockAlert(
      symbol: _selectedSymbol,
      name: symbolInfo['name']!,
      targetPrice: price,
      condition: _condition,
      createdAt: DateTime.now(),
    ));
    Navigator.pop(context);
  }
}
