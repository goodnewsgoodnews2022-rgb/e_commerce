// store_analytics_screen.dart – Professional UI
// ignore_for_file: deprecated_member_use, unnecessary_string_interpolations

import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class StoreAnalyticsScreen extends StatefulWidget {
  final String storeId;

  const StoreAnalyticsScreen({super.key, required this.storeId});

  @override
  State<StoreAnalyticsScreen> createState() => _StoreAnalyticsScreenState();
}

class _StoreAnalyticsScreenState extends State<StoreAnalyticsScreen> {
  final SupabaseClient _supabase = Supabase.instance.client;

  bool _isLoading = true;
  String? _errorMessage;

  // Metrics
  double _totalBalance = 0.0;
  double _availableBalance = 0.0;
  double _todaySales = 0.0;
  int _todayOrders = 0;
  int _todayVisitors = 0;
  double _conversionRate = 0.0;
  double _salesGrowth = 0.0;
  double _ordersGrowth = 0.0;
  double _visitorsGrowth = 0.0;
  double _conversionGrowth = 0.0;
  List<Map<String, dynamic>> _recentOrders = [];
  Map<String, double> _weeklySales = {};

  @override
  void initState() {
    super.initState();
    _loadAnalytics();
  }

  Future<void> _loadAnalytics() async {
    setState(() => _isLoading = true);
    try {
      // Total sales
      final totalSalesRes = await _supabase
          .from('orders')
          .select('total_amount')
          .eq('store_id', widget.storeId);
      _totalBalance = totalSalesRes.fold<double>(
        0,
        (sum, item) => sum + (item['total_amount'] ?? 0.0),
      );
      _availableBalance = _totalBalance * 0.8;

      // Today
      final today = DateTime.now().toIso8601String().substring(0, 10);
      final todayRes = await _supabase
          .from('orders')
          .select('total_amount, id')
          .eq('store_id', widget.storeId)
          .gte('created_at', '$today 00:00:00')
          .lte('created_at', '$today 23:59:59');
      _todaySales = todayRes.fold<double>(
        0,
        (sum, item) => sum + (item['total_amount'] ?? 0.0),
      );
      _todayOrders = todayRes.length;

      // Visitors
      final viewsRes = await _supabase
          .from('products')
          .select('views_count')
          .eq('store_id', widget.storeId);
      _todayVisitors = viewsRes.fold<int>(
        0,
        (sum, item) => sum + ((item['views_count'] as num?) ?? 0).toInt(),
      );

      // Conversion
      _conversionRate = _todayVisitors > 0 ? (_todayOrders / _todayVisitors) * 100 : 0;

      // Growth vs yesterday
      final yesterday = DateTime.now().subtract(const Duration(days: 1)).toIso8601String().substring(0, 10);
      final yesterdaySalesRes = await _supabase
          .from('orders')
          .select('total_amount')
          .eq('store_id', widget.storeId)
          .gte('created_at', '$yesterday 00:00:00')
          .lte('created_at', '$yesterday 23:59:59');
      final yesterdaySales = yesterdaySalesRes.fold<double>(
        0,
        (sum, item) => sum + (item['total_amount'] ?? 0.0),
      );
      final yesterdayOrdersRes = await _supabase
          .from('orders')
          .select('id')
          .eq('store_id', widget.storeId)
          .gte('created_at', '$yesterday 00:00:00')
          .lte('created_at', '$yesterday 23:59:59');
      final yesterdayOrders = yesterdayOrdersRes.length;

      _salesGrowth = yesterdaySales > 0 ? ((_todaySales - yesterdaySales) / yesterdaySales) * 100 : 0;
      _ordersGrowth = yesterdayOrders > 0 ? ((_todayOrders - yesterdayOrders) / yesterdayOrders) * 100 : 0;
      _visitorsGrowth = 15.3; // placeholder
      _conversionGrowth = 2.1; // placeholder

      // Weekly sales
      final weekAgo = DateTime.now().subtract(const Duration(days: 7)).toIso8601String().substring(0, 10);
      final weekRes = await _supabase
          .from('orders')
          .select('created_at, total_amount')
          .eq('store_id', widget.storeId)
          .gte('created_at', weekAgo);
      final Map<String, double> dailySales = {};
      for (var item in weekRes) {
        final day = (item['created_at'] as String).substring(0, 10);
        dailySales[day] = (dailySales[day] ?? 0) + (item['total_amount'] ?? 0.0);
      }
      final now = DateTime.now();
      for (int i = 6; i >= 0; i--) {
        final date = now.subtract(Duration(days: i));
        final key = date.toIso8601String().substring(0, 10);
        dailySales.putIfAbsent(key, () => 0.0);
      }
      final sortedKeys = dailySales.keys.toList()..sort();
      _weeklySales = {};
      for (var key in sortedKeys) {
        _weeklySales[key] = dailySales[key]!;
      }

      // Recent orders
      final recentRes = await _supabase
          .from('orders')
          .select('id, order_number, total_amount, status, created_at')
          .eq('store_id', widget.storeId)
          .order('created_at', ascending: false)
          .limit(5);
      _recentOrders = List<Map<String, dynamic>>.from(recentRes);

      setState(() => _isLoading = false);
    } catch (e) {
      setState(() {
        _errorMessage = e.toString();
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }
    if (_errorMessage != null) {
      return Scaffold(
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline, size: 60, color: Colors.red),
              const SizedBox(height: 16),
              Text('Error: $_errorMessage'),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: _loadAnalytics,
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
      );
    }

    final now = DateTime.now();
    final todayStr = '${now.day}/${now.month}/${now.year}';

    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 1,
        title: const Text(
          'Store Analytics',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadAnalytics,
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ---- Balance Cards (Gradient) ----
            Row(
              children: [
                Expanded(
                  child: _buildGradientBalanceCard(
                    'Total Balance',
                    '₦${_totalBalance.toStringAsFixed(2)}',
                    const LinearGradient(
                      colors: [Color(0xFF7C3AED), Color(0xFF6D28D9)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    Icons.account_balance_wallet,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildGradientBalanceCard(
                    'Available to withdraw',
                    '₦${_availableBalance.toStringAsFixed(2)}',
                    const LinearGradient(
                      colors: [Color(0xFF059669), Color(0xFF047857)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    Icons.money_off,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // ---- Withdraw Button ----
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Withdraw functionality coming soon')),
                  );
                },
                icon: const Icon(Icons.arrow_downward),
                label: const Text(
                  'Withdraw',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.purple.shade700,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 24),

            // ---- Today's Summary ----
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  "Today's Summary",
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade200,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    todayStr,
                    style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // ---- Metric Cards (4 in a 2x2 grid) ----
            GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: 2,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 1.3,
              children: [
                _buildModernMetricCard(
                  label: 'Sales',
                  value: '₦${_todaySales.toStringAsFixed(2)}',
                  change: '${_salesGrowth > 0 ? '+' : ''}${_salesGrowth.toStringAsFixed(1)}%',
                  changeColor: _salesGrowth >= 0 ? Colors.green : Colors.red,
                  icon: Icons.trending_up,
                  iconColor: Colors.purple.shade700,
                ),
                _buildModernMetricCard(
                  label: 'Orders',
                  value: '$_todayOrders',
                  change: '${_ordersGrowth > 0 ? '+' : ''}${_ordersGrowth.toStringAsFixed(1)}%',
                  changeColor: _ordersGrowth >= 0 ? Colors.green : Colors.red,
                  icon: Icons.shopping_cart,
                  iconColor: Colors.blue.shade700,
                ),
                _buildModernMetricCard(
                  label: 'Visitors',
                  value: '$_todayVisitors',
                  change: '${_visitorsGrowth > 0 ? '+' : ''}${_visitorsGrowth.toStringAsFixed(1)}%',
                  changeColor: _visitorsGrowth >= 0 ? Colors.green : Colors.red,
                  icon: Icons.people,
                  iconColor: Colors.orange.shade700,
                ),
                _buildModernMetricCard(
                  label: 'Conversion',
                  value: '${_conversionRate.toStringAsFixed(1)}%',
                  change: '${_conversionGrowth > 0 ? '+' : ''}${_conversionGrowth.toStringAsFixed(1)}%',
                  changeColor: _conversionGrowth >= 0 ? Colors.green : Colors.red,
                  icon: Icons.percent,
                  iconColor: Colors.teal.shade700,
                ),
              ],
            ),
            const SizedBox(height: 24),

            // ---- Sales Overview (Chart) ----
            Text(
              'Sales Overview',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 4),
            Text(
              'This Week',
              style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
            ),
            const SizedBox(height: 12),
            _buildPolishedWeeklyChart(),

            const SizedBox(height: 24),

            // ---- Recent Orders ----
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Recent Orders',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                TextButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => OrderScreen(storeId: widget.storeId),
                      ),
                    );
                  },
                  child: const Text('See all'),
                ),
              ],
            ),
            const SizedBox(height: 8),
            if (_recentOrders.isEmpty)
              const Center(child: Text('No orders yet.'))
            else
              ..._recentOrders.map((order) => _buildModernOrderTile(order)),
          ],
        ),
      ),
    );
  }

  // ---- Professional Balance Card (Gradient) ----
  Widget _buildGradientBalanceCard(String title, String amount, Gradient gradient, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: gradient,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: Colors.white.withOpacity(0.8), size: 20),
              const SizedBox(width: 8),
              Text(
                title,
                style: const TextStyle(
                  color: Colors.white70,
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            amount,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  // ---- Modern Metric Card ----
  Widget _buildModernMetricCard({
    required String label,
    required String value,
    required String change,
    required Color changeColor,
    required IconData icon,
    required Color iconColor,
  }) {
    return Card(
      elevation: 1,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: iconColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(icon, color: iconColor, size: 18),
                ),
                const Spacer(),
                Text(
                  change,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: changeColor,
                  ),
                ),
              ],
            ),
            Text(
              value,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              label,
              style: TextStyle(
                fontSize: 11,
                color: Colors.grey.shade600,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ---- Polished Weekly Chart ----
  Widget _buildPolishedWeeklyChart() {
    if (_weeklySales.isEmpty) {
      return const Center(child: Text('No sales data for this week.'));
    }
    final days = _weeklySales.keys.toList();
    final values = _weeklySales.values.toList();
    final maxVal = values.reduce((a, b) => a > b ? a : b);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          SizedBox(
            height: 140,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: List.generate(days.length, (index) {
                final day = days[index];
                final value = values[index];
                final height = maxVal > 0 ? (value / maxVal) * 110 : 0;
                final dayStr = DateTime.tryParse(day)?.weekday;
                final label = dayStr != null ? ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'][dayStr - 1] : day.substring(5);
                return Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Container(
                        height: height.toDouble(),
                        width: 28,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              Theme.of(context).colorScheme.primary,
                              Theme.of(context).colorScheme.primary.withOpacity(0.6),
                            ],
                            begin: Alignment.bottomCenter,
                            end: Alignment.topCenter,
                          ),
                          borderRadius: BorderRadius.circular(6),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        label,
                        style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w500),
                      ),
                      Text(
                        '₦${value.toInt()}',
                        style: const TextStyle(fontSize: 8, color: Colors.grey),
                      ),
                    ],
                  ),
                );
              }),
            ),
          ),
        ],
      ),
    );
  }

  // ---- Modern Order Tile ----
  Widget _buildModernOrderTile(Map<String, dynamic> order) {
    final status = order['status'] ?? 'pending';
    Color statusColor;
    switch (status.toLowerCase()) {
      case 'delivered':
      case 'completed':
      case 'paid':
      case 'fulfilled':
        statusColor = Colors.green;
        break;
      case 'processing':
        statusColor = Colors.orange;
        break;
      case 'shipped':
        statusColor = Colors.blue;
        break;
      default:
        statusColor = Colors.grey;
    }

    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      elevation: 1,
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: Colors.purple.shade100,
          child: Icon(Icons.receipt, color: Colors.purple.shade700),
        ),
        title: Text(
          order['order_number'] ?? 'Order #${order['id']}',
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        subtitle: Text(
          order['created_at']?.toString().substring(0, 10) ?? '',
          style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              '₦${(order['total_amount'] ?? 0.0).toStringAsFixed(2)}',
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
            ),
            const SizedBox(width: 10),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: statusColor.withOpacity(0.15),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                status,
                style: TextStyle(
                  fontSize: 10,
                  color: statusColor,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Placeholder – replace with your actual OrderScreen
class OrderScreen extends StatelessWidget {
  final String storeId;
  const OrderScreen({super.key, required this.storeId});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Orders')),
      body: const Center(child: Text('Order list for this store')),
    );
  }
}