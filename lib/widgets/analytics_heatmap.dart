import 'package:flutter/material.dart';

class AnalyticsHeatmap extends StatelessWidget {
  final String title;
  final List<Map<String, dynamic>> data;
  final String xAxisKey;
  final String yAxisKey;
  final String valueKey;
  final Color backgroundColor;
  final Color textColor;
  final bool showLegend;
  final bool showValues;

  const AnalyticsHeatmap({
    super.key,
    required this.title,
    required this.data,
    required this.xAxisKey,
    required this.yAxisKey,
    required this.valueKey,
    this.backgroundColor = Colors.white,
    this.textColor = const Color(0xFF2D2D2D),
    this.showLegend = true,
    this.showValues = true,
  });

  @override
  Widget build(BuildContext context) {
    if (data.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: backgroundColor,
          borderRadius: BorderRadius.circular(16),
        ),
        child: const Center(
          child: Text(
            'No data available for heatmap',
            style: TextStyle(color: Colors.grey),
          ),
        ),
      );
    }

    // Get unique values for x and y axes
    final xValues = data.map((item) => item[xAxisKey].toString()).toSet().toList();
    final yValues = data.map((item) => item[yAxisKey].toString()).toSet().toList();
    
    // Find max value for color intensity
    final maxValue = data.fold(0.0, (max, item) {
      final value = (item[valueKey] as num).toDouble();
      return value > max ? value : max;
    });

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: textColor,
            ),
          ),
          const SizedBox(height: 20),
          _buildHeatmapGrid(xValues, yValues, maxValue),
          if (showLegend) ...[
            const SizedBox(height: 20),
            _buildLegend(maxValue),
          ],
        ],
      ),
    );
  }

  Widget _buildHeatmapGrid(List<String> xValues, List<String> yValues, double maxValue) {
    return Column(
      children: [
        // X-axis labels
        Row(
          children: [
            const SizedBox(width: 60), // Space for Y-axis labels
            ...xValues.map((label) => Expanded(
              child: Center(
                child: Text(
                  label,
                  style: TextStyle(
                    fontSize: 12,
                    color: textColor.withOpacity(0.7),
                    fontWeight: FontWeight.w500,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
            )),
          ],
        ),
        const SizedBox(height: 8),
        // Heatmap grid
        ...yValues.asMap().entries.map((yEntry) {
          final yIndex = yEntry.key;
          final yValue = yEntry.value;
          
          return Row(
            children: [
              // Y-axis label
              SizedBox(
                width: 60,
                child: Text(
                  yValue,
                  style: TextStyle(
                    fontSize: 12,
                    color: textColor.withOpacity(0.7),
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              // Heatmap cells
              ...xValues.asMap().entries.map((xEntry) {
                final xIndex = xEntry.key;
                final xValue = xEntry.value;
                
                // Find the value for this cell
                final cellData = data.firstWhere(
                  (item) => item[xAxisKey].toString() == xValue && item[yAxisKey].toString() == yValue,
                  orElse: () => {valueKey: 0},
                );
                
                final cellValue = (cellData[valueKey] as num).toDouble();
                final intensity = maxValue > 0 ? (cellValue / maxValue).toDouble() : 0.0;
                
                return Expanded(
                  child: Container(
                    margin: const EdgeInsets.all(1),
                    height: 40,
                    decoration: BoxDecoration(
                      color: _getHeatmapColor(intensity),
                      borderRadius: BorderRadius.circular(4),
                      border: Border.all(
                        color: Colors.grey.withOpacity(0.3),
                        width: 0.5,
                      ),
                    ),
                    child: showValues && cellValue > 0
                        ? Center(
                            child: Text(
                              cellValue.toStringAsFixed(0),
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w600,
                                color: intensity > 0.5 ? Colors.white : Colors.black87,
                              ),
                            ),
                          )
                        : null,
                  ),
                );
              }),
            ],
          );
        }),
      ],
    );
  }

  Widget _buildLegend(double maxValue) {
    return Row(
      children: [
        Text(
          'Intensity:',
          style: TextStyle(
            fontSize: 12,
            color: textColor.withOpacity(0.7),
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Row(
            children: [
              Text(
                '0',
                style: TextStyle(
                  fontSize: 10,
                  color: textColor.withOpacity(0.5),
                ),
              ),
              Expanded(
                child: Container(
                  height: 20,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(10),
                    gradient: const LinearGradient(
                      colors: [
                        Color(0xFFE3F2FD),
                        Color(0xFF1976D2),
                      ],
                    ),
                  ),
                ),
              ),
              Text(
                maxValue.toStringAsFixed(0),
                style: TextStyle(
                  fontSize: 10,
                  color: textColor.withOpacity(0.5),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Color _getHeatmapColor(double intensity) {
    if (intensity == 0) return Colors.grey.withOpacity(0.1);
    
    // Create a gradient from light blue to dark blue
    final colors = [
      const Color(0xFFE3F2FD), // Very light blue
      const Color(0xFFBBDEFB), // Light blue
      const Color(0xFF90CAF9), // Medium light blue
      const Color(0xFF64B5F6), // Medium blue
      const Color(0xFF42A5F5), // Blue
      const Color(0xFF2196F3), // Medium dark blue
      const Color(0xFF1E88E5), // Dark blue
      const Color(0xFF1976D2), // Very dark blue
    ];
    
    final colorIndex = (intensity * (colors.length - 1)).round();
    return colors[colorIndex.clamp(0, colors.length - 1)];
  }
}

class AnalyticsTimeline extends StatelessWidget {
  final String title;
  final List<Map<String, dynamic>> events;
  final String dateKey;
  final String titleKey;
  final String descriptionKey;
  final Color backgroundColor;
  final Color textColor;

  const AnalyticsTimeline({
    super.key,
    required this.title,
    required this.events,
    required this.dateKey,
    required this.titleKey,
    required this.descriptionKey,
    this.backgroundColor = Colors.white,
    this.textColor = const Color(0xFF2D2D2D),
  });

  @override
  Widget build(BuildContext context) {
    if (events.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: backgroundColor,
          borderRadius: BorderRadius.circular(16),
        ),
        child: const Center(
          child: Text(
            'No events available',
            style: TextStyle(color: Colors.grey),
          ),
        ),
      );
    }

    // Sort events by date (newest first)
    final sortedEvents = List<Map<String, dynamic>>.from(events);
    sortedEvents.sort((a, b) {
      final dateA = DateTime.tryParse(a[dateKey].toString()) ?? DateTime(1970);
      final dateB = DateTime.tryParse(b[dateKey].toString()) ?? DateTime(1970);
      return dateB.compareTo(dateA);
    });

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: textColor,
            ),
          ),
          const SizedBox(height: 20),
          ...sortedEvents.asMap().entries.map((entry) {
            final index = entry.key;
            final event = entry.value;
            final isLast = index == sortedEvents.length - 1;
            
            return _buildTimelineItem(event, isLast);
          }),
        ],
      ),
    );
  }

  Widget _buildTimelineItem(Map<String, dynamic> event, bool isLast) {
    final date = DateTime.tryParse(event[dateKey].toString()) ?? DateTime.now();
    final title = event[titleKey].toString();
    final description = event[descriptionKey].toString();
    
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Timeline indicator
        Column(
          children: [
            Container(
              width: 12,
              height: 12,
              decoration: const BoxDecoration(
                color: Color(0xFF7B61FF),
                shape: BoxShape.circle,
              ),
            ),
            if (!isLast)
              Container(
                width: 2,
                height: 40,
                color: Colors.grey.withOpacity(0.3),
              ),
          ],
        ),
        const SizedBox(width: 16),
        // Event content
        Expanded(
          child: Padding(
            padding: const EdgeInsets.only(bottom: 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: textColor,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  description,
                  style: TextStyle(
                    fontSize: 14,
                    color: textColor.withOpacity(0.7),
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  _formatDate(date),
                  style: TextStyle(
                    fontSize: 12,
                    color: textColor.withOpacity(0.5),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date);
    
    if (difference.inDays == 0) {
      return 'Today at ${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
    } else if (difference.inDays == 1) {
      return 'Yesterday at ${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
    } else if (difference.inDays < 7) {
      return '${difference.inDays} days ago';
    } else {
      return '${date.day}/${date.month}/${date.year}';
    }
  }
}
