import 'package:flutter/material.dart';

class AnalyticsChart extends StatelessWidget {
  final String title;
  final List<Map<String, dynamic>> data;
  final String xAxisKey;
  final String yAxisKey;
  final Color primaryColor;
  final Color backgroundColor;
  final bool showGrid;
  final bool showValues;
  final ChartType chartType;

  const AnalyticsChart({
    super.key,
    required this.title,
    required this.data,
    required this.xAxisKey,
    required this.yAxisKey,
    this.primaryColor = const Color(0xFF7B61FF),
    this.backgroundColor = Colors.white,
    this.showGrid = true,
    this.showValues = true,
    this.chartType = ChartType.line,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? Colors.white : const Color(0xFF2D2D2D);
    
    return Container(
      padding: const EdgeInsets.all(16),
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
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: textColor,
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 180, // Reduced height for mobile
            child: _buildChart(),
          ),
        ],
      ),
    );
  }

  Widget _buildChart() {
    if (data.isEmpty) {
      return const Center(
        child: Text(
          'No data available',
          style: TextStyle(color: Colors.grey),
        ),
      );
    }

    switch (chartType) {
      case ChartType.line:
        return _buildLineChart();
      case ChartType.bar:
        return _buildBarChart();
      case ChartType.pie:
        return _buildPieChart();
      case ChartType.area:
        return _buildAreaChart();
    }
  }

  Widget _buildLineChart() {
    final maxValue = data.fold(0.0, (max, item) => 
      (item[yAxisKey] as num).toDouble() > max ? (item[yAxisKey] as num).toDouble() : max);
    final safeMax = maxValue <= 0 ? 1.0 : maxValue;
    
    return CustomPaint(
      painter: LineChartPainter(
        data: data,
        xAxisKey: xAxisKey,
        yAxisKey: yAxisKey,
        maxValue: safeMax,
        primaryColor: primaryColor,
        showGrid: showGrid,
        showValues: showValues,
      ),
      size: const Size(double.infinity, 180),
    );
  }

  Widget _buildBarChart() {
    final maxValue = data.fold(0.0, (max, item) => 
      (item[yAxisKey] as num).toDouble() > max ? (item[yAxisKey] as num).toDouble() : max);
    final safeMax = maxValue <= 0 ? 1.0 : maxValue;
    
    return CustomPaint(
      painter: BarChartPainter(
        data: data,
        xAxisKey: xAxisKey,
        yAxisKey: yAxisKey,
        maxValue: safeMax,
        primaryColor: primaryColor,
        showGrid: showGrid,
        showValues: showValues,
      ),
      size: const Size(double.infinity, 180),
    );
  }

  Widget _buildPieChart() {
    return CustomPaint(
      painter: PieChartPainter(
        data: data,
        xAxisKey: xAxisKey,
        yAxisKey: yAxisKey,
        primaryColor: primaryColor,
        showValues: showValues,
      ),
      size: const Size(double.infinity, 180),
    );
  }

  Widget _buildAreaChart() {
    final maxValue = data.fold(0.0, (max, item) => 
      (item[yAxisKey] as num).toDouble() > max ? (item[yAxisKey] as num).toDouble() : max);
    final safeMax = maxValue <= 0 ? 1.0 : maxValue;
    
    return CustomPaint(
      painter: AreaChartPainter(
        data: data,
        xAxisKey: xAxisKey,
        yAxisKey: yAxisKey,
        maxValue: safeMax,
        primaryColor: primaryColor,
        showGrid: showGrid,
        showValues: showValues,
      ),
      size: const Size(double.infinity, 180),
    );
  }
}

enum ChartType { line, bar, pie, area }

class LineChartPainter extends CustomPainter {
  final List<Map<String, dynamic>> data;
  final String xAxisKey;
  final String yAxisKey;
  final double maxValue;
  final Color primaryColor;
  final bool showGrid;
  final bool showValues;

  LineChartPainter({
    required this.data,
    required this.xAxisKey,
    required this.yAxisKey,
    required this.maxValue,
    required this.primaryColor,
    required this.showGrid,
    required this.showValues,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (data.isEmpty) return;

    final paint = Paint()
      ..color = primaryColor
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final fillPaint = Paint()
      ..color = primaryColor.withOpacity(0.1)
      ..style = PaintingStyle.fill;

    final gridPaint = Paint()
      ..color = Colors.grey.withOpacity(0.3)
      ..strokeWidth = 1;

    final textStyle = TextStyle(
      color: Colors.grey[600],
      fontSize: 12,
    );

    // Draw grid lines
    if (showGrid) {
      for (int i = 0; i <= 5; i++) {
        final y = size.height * (i / 5);
        canvas.drawLine(
          Offset(0, y),
          Offset(size.width, y),
          gridPaint,
        );
      }
    }

    // Calculate points
    final points = <Offset>[];
    for (int i = 0; i < data.length; i++) {
      final x = (size.width / (data.length - 1)) * i;
      final y = size.height - (size.height * (data[i][yAxisKey] as num).toDouble() / maxValue);
      points.add(Offset(x, y));
    }

    // Draw area under line
    if (points.isNotEmpty) {
      final path = Path();
      path.moveTo(points.first.dx, size.height);
      for (final point in points) {
        path.lineTo(point.dx, point.dy);
      }
      path.lineTo(points.last.dx, size.height);
      path.close();
      canvas.drawPath(path, fillPaint);
    }

    // Draw line
    for (int i = 0; i < points.length - 1; i++) {
      canvas.drawLine(points[i], points[i + 1], paint);
    }

    // Draw points
    final pointPaint = Paint()
      ..color = primaryColor
      ..style = PaintingStyle.fill;
    
    for (final point in points) {
      canvas.drawCircle(point, 4, pointPaint);
    }

    // Draw values
    if (showValues) {
      for (int i = 0; i < data.length; i++) {
        final textPainter = TextPainter(
          text: TextSpan(
            text: data[i][yAxisKey].toString(),
            style: textStyle,
          ),
          textDirection: TextDirection.ltr,
        );
        textPainter.layout();
        textPainter.paint(
          canvas,
          Offset(points[i].dx - textPainter.width / 2, points[i].dy - 20),
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

class BarChartPainter extends CustomPainter {
  final List<Map<String, dynamic>> data;
  final String xAxisKey;
  final String yAxisKey;
  final double maxValue;
  final Color primaryColor;
  final bool showGrid;
  final bool showValues;

  BarChartPainter({
    required this.data,
    required this.xAxisKey,
    required this.yAxisKey,
    required this.maxValue,
    required this.primaryColor,
    required this.showGrid,
    required this.showValues,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (data.isEmpty) return;

    final paint = Paint()
      ..color = primaryColor
      ..style = PaintingStyle.fill;

    final gridPaint = Paint()
      ..color = Colors.grey.withOpacity(0.3)
      ..strokeWidth = 1;

    final textStyle = TextStyle(
      color: Colors.grey[600],
      fontSize: 12,
    );

    // Draw grid lines
    if (showGrid) {
      for (int i = 0; i <= 5; i++) {
        final y = size.height * (i / 5);
        canvas.drawLine(
          Offset(0, y),
          Offset(size.width, y),
          gridPaint,
        );
      }
    }

    // Draw bars
    final barWidth = size.width / data.length * 0.6;
    final spacing = size.width / data.length * 0.2;

    for (int i = 0; i < data.length; i++) {
      final x = (size.width / data.length) * i + spacing;
      final barHeight = size.height * (data[i][yAxisKey] as num).toDouble() / maxValue;
      final y = size.height - barHeight;

      // Draw bar
      canvas.drawRect(
        Rect.fromLTWH(x, y, barWidth, barHeight),
        paint,
      );

      // Draw value on top
      if (showValues) {
        final textPainter = TextPainter(
          text: TextSpan(
            text: data[i][yAxisKey].toString(),
            style: textStyle,
          ),
          textDirection: TextDirection.ltr,
        );
        textPainter.layout();
        textPainter.paint(
          canvas,
          Offset(x + barWidth / 2 - textPainter.width / 2, y - 20),
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

class PieChartPainter extends CustomPainter {
  final List<Map<String, dynamic>> data;
  final String xAxisKey;
  final String yAxisKey;
  final Color primaryColor;
  final bool showValues;

  PieChartPainter({
    required this.data,
    required this.xAxisKey,
    required this.yAxisKey,
    required this.primaryColor,
    required this.showValues,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (data.isEmpty) return;

    final center = Offset(size.width / 2, size.height / 2);
    final radius = (size.width < size.height ? size.width : size.height) / 2 - 20;

    final total = data.fold(0.0, (sum, item) => sum + (item[yAxisKey] as num).toDouble());
    if (total == 0) return;

    double startAngle = -90 * (3.14159 / 180); // Start from top

    final colors = [
      primaryColor,
      primaryColor.withOpacity(0.8),
      primaryColor.withOpacity(0.6),
      primaryColor.withOpacity(0.4),
      primaryColor.withOpacity(0.2),
    ];

    for (int i = 0; i < data.length; i++) {
      final value = (data[i][yAxisKey] as num).toDouble();
      final sweepAngle = (value / total) * 2 * 3.14159;

      final paint = Paint()
        ..color = colors[i % colors.length]
        ..style = PaintingStyle.fill;

      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        startAngle,
        sweepAngle,
        true,
        paint,
      );

      startAngle += sweepAngle;
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

class AreaChartPainter extends CustomPainter {
  final List<Map<String, dynamic>> data;
  final String xAxisKey;
  final String yAxisKey;
  final double maxValue;
  final Color primaryColor;
  final bool showGrid;
  final bool showValues;

  AreaChartPainter({
    required this.data,
    required this.xAxisKey,
    required this.yAxisKey,
    required this.maxValue,
    required this.primaryColor,
    required this.showGrid,
    required this.showValues,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (data.isEmpty) return;

    final paint = Paint()
      ..color = primaryColor
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final fillPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          primaryColor.withOpacity(0.3),
          primaryColor.withOpacity(0.1),
        ],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height))
      ..style = PaintingStyle.fill;

    final gridPaint = Paint()
      ..color = Colors.grey.withOpacity(0.3)
      ..strokeWidth = 1;

    // Draw grid lines
    if (showGrid) {
      for (int i = 0; i <= 5; i++) {
        final y = size.height * (i / 5);
        canvas.drawLine(
          Offset(0, y),
          Offset(size.width, y),
          gridPaint,
        );
      }
    }

    // Calculate points
    final points = <Offset>[];
    for (int i = 0; i < data.length; i++) {
      final x = (size.width / (data.length - 1)) * i;
      final y = size.height - (size.height * (data[i][yAxisKey] as num).toDouble() / maxValue);
      points.add(Offset(x, y));
    }

    // Draw area
    if (points.isNotEmpty) {
      final path = Path();
      path.moveTo(points.first.dx, size.height);
      for (final point in points) {
        path.lineTo(point.dx, point.dy);
      }
      path.lineTo(points.last.dx, size.height);
      path.close();
      canvas.drawPath(path, fillPaint);
    }

    // Draw line
    for (int i = 0; i < points.length - 1; i++) {
      canvas.drawLine(points[i], points[i + 1], paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
