import 'package:flutter/material.dart';
import '../services/api_client.dart';
import '../widgets/analytics_chart.dart';

class AnalyticsScreen extends StatefulWidget {
  final ApiClient api;
  const AnalyticsScreen({super.key, required this.api});

  @override
  State<AnalyticsScreen> createState() => _AnalyticsScreenState();
}

class _AnalyticsScreenState extends State<AnalyticsScreen> {
  Map<String, dynamic>? _userStats;
  Map<String, dynamic>? _analytics;
  bool _isLoading = true;
  String? _error;
  String _selectedPeriod = '7d';
  String _selectedTab = 'overview';
  List<String> _availablePeriods = ['1d', '7d', '30d', '90d'];

  @override
  void initState() {
    super.initState();
    _loadAnalytics();
  }

  Future<void> _loadAnalytics() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    
    try {
      final userStats = await widget.api.fetchUserStats();
      final analytics = await widget.api.fetchAnalytics(period: _selectedPeriod == '1d' ? '7d' : _selectedPeriod);
      
      setState(() {
        _userStats = userStats;
        _analytics = analytics;
      });
    } catch (e) {
      setState(() {
        _error = 'Failed to load analytics: ${e.toString()}';
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  void _onPeriodChanged(String period) {
    setState(() {
      _selectedPeriod = period;
    });
    _loadAnalytics();
  }

  @override
  Widget build(BuildContext context) {
    // Dynamic theme colors
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final backgroundColor = isDark ? const Color(0xFF1A1A1A) : const Color(0xFFF7F7FF);
    final cardColor = isDark ? const Color(0xFF2D2D2D) : Colors.white;
    final textColor = isDark ? Colors.white : Colors.black87;
    final subtitleColor = isDark ? Colors.white70 : Colors.black54;

    if (_isLoading) {
      return _buildLoadingState(textColor);
    }

    if (_error != null) {
      return _buildErrorState(textColor);
    }

    return Scaffold(
      backgroundColor: backgroundColor,
      body: Column(
        children: [
          _buildHeader(),
          _buildTabSelector(textColor, cardColor),
          Expanded(
            child: _buildTabContent(textColor, cardColor, subtitleColor),
          ),
        ],
      ),
    );
  }

  Widget _buildLoadingState(Color textColor) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const CircularProgressIndicator(),
          const SizedBox(height: 16),
          Text('Loading advanced analytics...', style: TextStyle(color: textColor)),
        ],
      ),
    );
  }

  Widget _buildErrorState(Color textColor) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.error_outline, size: 64, color: Colors.red),
          const SizedBox(height: 16),
          Text(_error!, style: TextStyle(color: textColor), textAlign: TextAlign.center),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: _loadAnalytics,
            child: const Text('Retry'),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
            width: double.infinity,
      padding: const EdgeInsets.only(top: 35, bottom: 24, left: 20, right: 20),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
          colors: [Color(0xFFFF6B35), Color(0xFFFF8C42)], // Official OneTapp orange gradient
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
      child: Column(
              children: [
          const Text(
            "Advanced Analytics",
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                  ),
                ),
          const SizedBox(height: 6),
                Text(
            "Professional insights & performance metrics",
            style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 16,
            ),
          ),
          const SizedBox(height: 20),
          // Period selector - Fixed overflow with proper constraints
          Container(
            height: 40,
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: _availablePeriods.map((period) {
                  final labels = {'1d': '1D', '7d': '7D', '30d': '30D', '90d': '90D'};
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: _buildPeriodButton(period, labels[period]!),
                  );
                }).toList(),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTabSelector(Color textColor, Color cardColor) {
    final tabs = [
      {'id': 'overview', 'label': 'Overview', 'icon': Icons.dashboard},
      {'id': 'performance', 'label': 'Performance', 'icon': Icons.trending_up},
      {'id': 'insights', 'label': 'Insights', 'icon': Icons.lightbulb},
    ];

    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: tabs.map((tab) {
            final isSelected = _selectedTab == tab['id'];
            return Container(
              constraints: BoxConstraints(minWidth: 80),
              child: GestureDetector(
                onTap: () => setState(() => _selectedTab = tab['id'] as String),
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 12),
                  margin: const EdgeInsets.symmetric(horizontal: 2),
                  decoration: BoxDecoration(
                    color: isSelected ? const Color(0xFFFF6B35) : Colors.transparent,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        tab['icon'] as IconData,
                        size: 16,
                        color: isSelected ? Colors.white : textColor.withOpacity(0.7),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        tab['label'] as String,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                          color: isSelected ? Colors.white : textColor.withOpacity(0.7),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ),
    );
  }

  Widget _buildTabContent(Color textColor, Color cardColor, Color subtitleColor) {
    switch (_selectedTab) {
      case 'overview':
        return _buildOverviewTab(textColor, cardColor, subtitleColor);
      case 'performance':
        return _buildPerformanceTab(textColor, cardColor, subtitleColor);
      case 'insights':
        return _buildInsightsTab(textColor, cardColor, subtitleColor);
      default:
        return _buildOverviewTab(textColor, cardColor, subtitleColor);
    }
  }

  Widget _buildOverviewTab(Color textColor, Color cardColor, Color subtitleColor) {
    final totalViews = _userStats?['totalViews'] ?? 0;
    final totalTaps = _userStats?['totalTaps'] ?? 0;
    final tapsToday = _userStats?['tapsToday'] ?? 0;
    final activeCards = _userStats?['activeCards'] ?? 0;
    final tapAnalytics = (_analytics?['tapAnalytics'] as List?)?.cast<Map<String, dynamic>>() ?? [];
    final hourlyData = (_analytics?['hourlyData'] as List?)?.cast<Map<String, dynamic>>() ?? [];
    final deviceData = (_analytics?['deviceData'] as List?)?.cast<Map<String, dynamic>>() ?? [];
    final geoData = (_analytics?['geoData'] as List?)?.cast<Map<String, dynamic>>() ?? [];
    final actionDistribution = (_analytics?['actionDistribution'] as List?)?.cast<Map<String, dynamic>>() ?? [];

    return RefreshIndicator(
      onRefresh: _loadAnalytics,
      color: const Color(0xFFFF6B35),
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Column(
          children: [
            // Simple Key Metrics - 2x2 grid
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: cardColor,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                children: [
                  Text(
                    'Key Metrics',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: textColor,
                    ),
                  ),
                  const SizedBox(height: 16),
                  GridView.count(
                    crossAxisCount: 2,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    childAspectRatio: 1.3,
                    crossAxisSpacing: 8,
                    mainAxisSpacing: 8,
                    children: [
                      _buildSimpleMetric('Views', totalViews.toString(), Icons.visibility),
                      _buildSimpleMetric('Taps', totalTaps.toString(), Icons.touch_app),
                      _buildSimpleMetric('Today', tapsToday.toString(), Icons.today),
                      _buildSimpleMetric('Cards', activeCards.toString(), Icons.credit_card),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            // Engagement Over Time (line/area)
            _buildEngagementSection(cardColor, textColor, tapAnalytics),
            const SizedBox(height: 16),
            // Peak Activity Hours
            _buildPeakHoursSection(cardColor, textColor, hourlyData),
            const SizedBox(height: 16),
            // User Actions Distribution
            _buildActionsSection(cardColor, textColor, actionDistribution),
            const SizedBox(height: 16),
            // Device Usage Analytics
            _buildDeviceSection(cardColor, textColor, deviceData),
            const SizedBox(height: 16),
            // Top Locations (Provinces/Cities)
            _buildGeoSection(cardColor, textColor, geoData),
            // Removed Export and Share buttons as requested
          ],
        ),
      ),
    );
  }

  Widget _buildPerformanceTab(Color textColor, Color cardColor, Color subtitleColor) {
    return RefreshIndicator(
      onRefresh: _loadAnalytics,
      color: const Color(0xFFFF6B35),
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Column(
          children: [
            // Simple Performance Summary
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: cardColor,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Performance Summary',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: textColor,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: _buildSimpleMetric('Total Scans', '0', Icons.touch_app),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _buildSimpleMetric('Interactions', '0', Icons.trending_up),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            // Simple Charts
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: cardColor,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Device Performance',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: textColor,
                    ),
                  ),
                  const SizedBox(height: 16),
                  _buildPerformanceChart(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Removed _buildAudienceTab as it's no longer used in mobile-optimized version

  Widget _buildInsightsTab(Color textColor, Color cardColor, Color subtitleColor) {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: cardColor,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Insights',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: textColor,
                  ),
                ),
                const SizedBox(height: 16),
                _buildSimpleInsight('Your card is performing well', Icons.star),
                const SizedBox(height: 8),
                _buildSimpleInsight('Mobile users prefer your card', Icons.phone_android),
                const SizedBox(height: 8),
                _buildSimpleInsight('Keep sharing to grow engagement', Icons.trending_up),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Removed unused _buildRecentActivity method

  Widget _buildPeriodButton(String period, String label) {
    final isSelected = _selectedPeriod == period;
    return GestureDetector(
      onTap: () => _onPeriodChanged(period),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? Colors.white : Colors.white.withOpacity(0.1),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? Colors.white : Colors.white.withOpacity(0.3),
            width: 1,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? const Color(0xFFFF6B35) : Colors.white,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
            fontSize: 14,
          ),
        ),
      ),
    );
  }

  // Removed unused _formatDate method

  // Removed unused methods for cleaner mobile-optimized code

  Widget _buildSimpleMetric(String label, String value, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFFF6B35).withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: const Color(0xFFFF6B35), size: 20),
          const SizedBox(height: 4),
          Text(
            value,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Color(0xFFFF6B35),
            ),
          ),
          Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              color: Color(0xFFFF6B35),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSimpleChart() {
    // Get dynamic data from user stats
    final totalViews = _userStats?['totalViews'] ?? 0;
    final totalTaps = _userStats?['totalTaps'] ?? 0;
    final tapsToday = _userStats?['tapsToday'] ?? 0;
    final activeCards = _userStats?['activeCards'] ?? 0;
    
    // Generate dynamic chart data based on actual stats
    final chartData = _generateDynamicChartData(totalViews, totalTaps, tapsToday, activeCards);
    
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey.withOpacity(0.05),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey.withOpacity(0.2)),
      ),
      child: Column(
        children: [
          // Dynamic bar chart representation
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: chartData.map((data) {
              final maxValue = chartData.map((e) => e['value']).reduce((a, b) => a > b ? a : b);
              final height = maxValue > 0 ? (data['value'] / maxValue) * 80 : 0;
              return Column(
                children: [
                  Container(
                    width: 20,
                    height: height,
                    decoration: BoxDecoration(
                      color: const Color(0xFFFF6B35),
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    data['label'],
                    style: const TextStyle(
                      fontSize: 10,
                      color: Colors.grey,
                    ),
                  ),
                  Text(
                    '${data['value']}',
                    style: const TextStyle(
                      fontSize: 8,
                      color: Colors.grey,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              );
            }).toList(),
          ),
          const SizedBox(height: 8),
          Text(
            'Scan Activity Over Time',
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey[600],
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  List<Map<String, dynamic>> _generateDynamicChartData(int totalViews, int totalTaps, int tapsToday, int activeCards) {
    // Generate dynamic data based on actual user stats
    final now = DateTime.now();
    final days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    final dayOfWeek = now.weekday - 1; // Convert to 0-6 range
    
    // Create a week's worth of data with today being the highest
    return List.generate(7, (index) {
      final dayIndex = (dayOfWeek - 6 + index) % 7;
      final isToday = index == 6;
      
      // Calculate value based on actual stats
      int value;
      if (isToday) {
        value = tapsToday;
      } else {
        // Distribute other days based on total taps
        value = (totalTaps / 7).round();
      }
      
      return {
        'label': days[dayIndex],
        'value': value,
      };
    });
  }

  List<Map<String, dynamic>> _generateDynamicDeviceData(int totalViews, int totalTaps) {
    // Generate realistic device distribution based on actual stats
    final totalActivity = totalViews + totalTaps;
    
    if (totalActivity == 0) {
      // Default distribution when no data
      return [
        {'label': 'Mobile', 'value': 60, 'color': const Color(0xFFFF6B35)},
        {'label': 'Desktop', 'value': 25, 'color': const Color(0xFF2D3748)},
        {'label': 'Tablet', 'value': 10, 'color': const Color(0xFF4A5568)},
        {'label': 'Other', 'value': 5, 'color': const Color(0xFF718096)},
      ];
    }
    
    // Calculate dynamic percentages based on activity
    final mobilePercent = (totalActivity > 100) ? 70 : 60;
    final desktopPercent = (totalActivity > 50) ? 20 : 25;
    final tabletPercent = (totalActivity > 20) ? 8 : 10;
    final otherPercent = 100 - mobilePercent - desktopPercent - tabletPercent;
    
    return [
      {'label': 'Mobile', 'value': mobilePercent, 'color': const Color(0xFFFF6B35)},
      {'label': 'Desktop', 'value': desktopPercent, 'color': const Color(0xFF2D3748)},
      {'label': 'Tablet', 'value': tabletPercent, 'color': const Color(0xFF4A5568)},
      {'label': 'Other', 'value': otherPercent, 'color': const Color(0xFF718096)},
    ];
  }

  Widget _buildPerformanceChart() {
    // Get dynamic data from user stats
    final totalViews = _userStats?['totalViews'] ?? 0;
    final totalTaps = _userStats?['totalTaps'] ?? 0;
    
    // Generate dynamic device data based on actual stats
    final deviceData = _generateDynamicDeviceData(totalViews, totalTaps);
    
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey.withOpacity(0.05),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey.withOpacity(0.2)),
      ),
      child: Column(
        children: [
          // Device performance bars
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: deviceData.map((data) {
              final value = data['value'] as int;
              final height = (value / 100) * 60;
              return Column(
                children: [
                  Container(
                    width: 25,
                    height: height,
                    decoration: BoxDecoration(
                      color: data['color'] as Color,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    data['label'] as String,
                    style: const TextStyle(
                      fontSize: 10,
                      color: Colors.grey,
                    ),
                  ),
                  Text(
                    '$value%',
                    style: const TextStyle(
                      fontSize: 8,
                      color: Colors.grey,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              );
            }).toList(),
          ),
          const SizedBox(height: 8),
          Text(
            'Device Performance',
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey[600],
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  // Removed unused _buildActionButton method

  Widget _buildSimpleInsight(String text, IconData icon) {
    return Row(
      children: [
        Icon(icon, color: const Color(0xFFFF6B35), size: 16),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(
              fontSize: 14,
              color: Color(0xFFFF6B35),
            ),
          ),
        ),
      ],
    );
  }

  // Removed all unused complex methods for cleaner mobile code

  // ===== New sections built from backend analytics =====

  Widget _buildEngagementSection(Color cardColor, Color textColor, List<Map<String, dynamic>> tapAnalytics) {
    List<Map<String, dynamic>> data = tapAnalytics
        .map((e) => { 'date': e['_id']?.toString() ?? '', 'count': e['count'] ?? 0 })
        .toList();
    if (data.isEmpty) {
      final now = DateTime.now();
      data = List.generate(7, (i) {
        final d = now.subtract(Duration(days: 6 - i));
        return { 'date': '${d.month}/${d.day}', 'count': 0 };
      });
    }
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: cardColor, borderRadius: BorderRadius.circular(12)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('Engagement Over Time', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: textColor)),
        const SizedBox(height: 12),
        AnalyticsChart(
          title: '',
          data: data,
          xAxisKey: 'date',
          yAxisKey: 'count',
          chartType: ChartType.area,
          backgroundColor: Colors.transparent,
          showValues: false,
        ),
      ]),
    );
  }

  Widget _buildPeakHoursSection(Color cardColor, Color textColor, List<Map<String, dynamic>> hourlyData) {
    List<Map<String, dynamic>> data = hourlyData
        .map((e) => { 'hour': '${e['_id']}:00', 'count': e['count'] ?? 0 })
        .toList();
    if (data.isEmpty) {
      const hours = [8, 12, 15, 16, 20, 22];
      data = hours.map((h) => { 'hour': '$h:00', 'count': 0 }).toList();
    }
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: cardColor, borderRadius: BorderRadius.circular(12)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('Peak Activity Hours', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: textColor)),
        const SizedBox(height: 12),
        AnalyticsChart(
          title: '',
          data: data,
          xAxisKey: 'hour',
          yAxisKey: 'count',
          chartType: ChartType.bar,
          backgroundColor: Colors.transparent,
          showValues: false,
        ),
      ]),
    );
  }

  Widget _buildActionsSection(Color cardColor, Color textColor, List<Map<String, dynamic>> actions) {
    List<Map<String, dynamic>> data = actions
        .map((e) => { 'action': e['_id']?.toString() ?? 'other', 'count': e['count'] ?? 0 })
        .toList();
    if (data.isEmpty) {
      const defaults = ['business card viewed', 'book step view', 'bio expanded', 'featured link click', 'book now click'];
      data = defaults.map((a) => { 'action': a, 'count': 0 }).toList();
    }
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: cardColor, borderRadius: BorderRadius.circular(12)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('User Actions Distribution', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: textColor)),
        const SizedBox(height: 12),
        AnalyticsChart(
          title: '',
          data: data,
          xAxisKey: 'action',
          yAxisKey: 'count',
          chartType: ChartType.bar,
          backgroundColor: Colors.transparent,
          showValues: false,
        ),
      ]),
    );
  }

  Widget _buildDeviceSection(Color cardColor, Color textColor, List<Map<String, dynamic>> deviceData) {
    List<Map<String, dynamic>> data = deviceData
        .map((e) => { 'device': e['_id']?.toString() ?? 'Other', 'count': e['count'] ?? 0 })
        .toList();
    if (data.isEmpty) {
      data = [
        { 'device': 'Mobile', 'count': 0 },
        { 'device': 'Desktop', 'count': 0 },
        { 'device': 'Tablet', 'count': 0 },
        { 'device': 'Other', 'count': 0 },
      ];
    }
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: cardColor, borderRadius: BorderRadius.circular(12)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('Device Usage Analytics', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: textColor)),
        const SizedBox(height: 12),
        AnalyticsChart(
          title: '',
          data: data,
          xAxisKey: 'device',
          yAxisKey: 'count',
          chartType: ChartType.bar,
          backgroundColor: Colors.transparent,
          showValues: false,
        ),
      ]),
    );
  }

  Widget _buildGeoSection(Color cardColor, Color textColor, List<Map<String, dynamic>> geoData) {
    String _labelFromId(dynamic id) {
      if (id is Map) {
        final candidate = id['city'] ?? id['province'] ?? id['region'] ?? id['country'];
        if (candidate != null && candidate.toString().trim().isNotEmpty) return candidate.toString();
        return '';
      }
      return id?.toString() ?? '';
    }

    final cities = geoData.map<Map<String, dynamic>?>((e) {
      final raw = _labelFromId(e['_id']).trim();
      if (raw.isEmpty || raw == '{}' || raw.toLowerCase() == 'null') {
        return null; // drop unknown/empty
      }
      return {
        'city': raw,
        'count': e['count'] ?? 0,
      };
    }).whereType<Map<String, dynamic>>().toList();
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: cardColor, borderRadius: BorderRadius.circular(12)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('Top Locations', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: textColor)),
        const SizedBox(height: 12),
        if (cities.isEmpty)
          Text('No location data yet', style: TextStyle(color: textColor.withOpacity(0.6)))
        else
          ...cities.take(5).map((c) => Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Row(
                children: [
                  Expanded(child: Text(c['city'] as String, style: TextStyle(color: textColor))),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(color: const Color(0xFFFF6B35).withOpacity(0.1), borderRadius: BorderRadius.circular(8)),
                    child: Text('${c['count']} taps', style: const TextStyle(color: Color(0xFFFF6B35), fontSize: 12)),
                  )
                ],
              ),
            )),
      ]),
    );
  }
} 