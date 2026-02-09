// statistics_page.dart
import 'package:exercice2/services/api_service_secure.dart';
import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:exercice2/models/patient_data_model.dart';
import 'package:exercice2/services/api_service_secure.dart';
import 'package:intl/intl.dart';

class StatisticsPage extends StatefulWidget {
  const StatisticsPage({super.key});

  @override
  State<StatisticsPage> createState() => _StatisticsPageState();
}

class _StatisticsPageState extends State<StatisticsPage> {
  List<PatientData> _apiData = [];
  List<_DataPoint> _data = [];
  String _period = '30jours';
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      _apiData = await ApiServiceSecure().getPatientData();
      _generateDataPoints();
    } catch (e) {
      _showSnack('Erreur API : $e');
    } finally {
      setState(() => _isLoading = false);
    }
  }

  void _generateDataPoints() {
    final now = DateTime.now();
    final limit = now.subtract(Duration(
        days: _period == '7jours' ? 7 : _period == '30jours' ? 30 : 90));

    final filtered = _apiData.where((e) => e.createdAt.isAfter(limit)).toList()
      ..sort((a, b) => a.createdAt.compareTo(b.createdAt));

    _data = filtered.map((e) {
      final daysDiff = e.createdAt.difference(limit).inDays;
      return _DataPoint(
        day: daysDiff,
        date: e.createdAt,
        systolic: e.systolic ?? 120,
        diastolic: e.diastolic ?? 80,
        temperature: e.temperature ?? 36.5,
        weight: e.weight ?? 70,
        heartRate: e.heartRate ?? 70,
      );
    }).toList();
  }

  void _showSnack(String msg) => ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text(msg),
      behavior: SnackBarBehavior.floating,
      shape:
      RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Statistiques'),
        centerTitle: true,
        elevation: 0,
        backgroundColor: Colors.transparent,
        flexibleSpace: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: isDark
                  ? [const Color(0xFF1E3C72), const Color(0xFF2A5298)]
                  : [Colors.blueAccent, Colors.lightBlueAccent],
            ),
          ),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: SegmentedButton<String>(
              segments: const [
                ButtonSegment(value: '7jours', label: Text('7 j')),
                ButtonSegment(value: '30jours', label: Text('30 j')),
                ButtonSegment(value: '90jours', label: Text('90 j')),
              ],
              selected: {_period},
              onSelectionChanged: (s) {
                setState(() => _period = s.first);
                _generateDataPoints();
              },
            ),
          ),
        ],
      ),
      body: _isLoading
          ? _SkeletonCharts()
          : SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            _ChartCard(
              title: 'Tension artérielle (mmHg)',
              color: Colors.redAccent,
              child: _bloodPressureChart(),
            ),
            const SizedBox(height: 16),
            _ChartCard(
              title: 'Température (°C)',
              color: Colors.orangeAccent,
              child: _temperatureChart(),
            ),
            const SizedBox(height: 16),
            _ChartCard(
              title: 'Poids (kg)',
              color: Colors.greenAccent,
              child: _weightChart(),
            ),
            const SizedBox(height: 16),
            _ChartCard(
              title: 'Fréquence cardiaque (bpm)',
              color: Colors.purpleAccent,
              child: _heartRateChart(),
            ),
          ],
        ),
      ),
    );
  }

  /* -----------------------------------------------------------
   *  Axes / grid / labels helpers
   * ----------------------------------------------------------*/
  SideTitles _bottomTitles() {
    final limitDays = _period == '7jours' ? 7 : _period == '30jours' ? 30 : 90;
    return SideTitles(
      showTitles: true,
      reservedSize: 32,
      interval: 1,
      getTitlesWidget: (value, meta) {
        final date = DateTime.now()
            .subtract(Duration(days: limitDays))
            .add(Duration(days: value.toInt()));
        return Padding(
          padding: const EdgeInsets.only(top: 8),
          child: Text(
            DateFormat('d/M').format(date),
            style: const TextStyle(fontSize: 10, color: Colors.grey),
          ),
        );
      },
    );
  }

  SideTitles _leftTitles(
      {required double min, required double max, required double interval}) =>
      SideTitles(
        showTitles: true,
        reservedSize: 44,
        interval: interval,
        getTitlesWidget: (value, meta) => Text(
          value.toStringAsFixed(value.truncateToDouble() == value ? 0 : 1),
          style: const TextStyle(fontSize: 10, color: Colors.grey),
        ),
      );

  FlTitlesData _titles(
      {required double minY, required double maxY, required double intervalY}) =>
      FlTitlesData(
        bottomTitles: AxisTitles(sideTitles: _bottomTitles()),
        leftTitles: AxisTitles(
            sideTitles: _leftTitles(min: minY, max: maxY, interval: intervalY)),
        topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
        rightTitles:
        const AxisTitles(sideTitles: SideTitles(showTitles: false)),
      );

  FlGridData _grid() => FlGridData(
    show: true,
    drawVerticalLine: true,
    horizontalInterval: 1,
    verticalInterval: 1,
    getDrawingHorizontalLine: (_) =>
        FlLine(color: Colors.grey.shade300, strokeWidth: 1),
    getDrawingVerticalLine: (_) =>
        FlLine(color: Colors.grey.shade300, strokeWidth: 1),
  );

  LineChartBarData _line(List<FlSpot> spots, Color color) =>
      LineChartBarData(
        spots: spots,
        color: color,
        isCurved: true,
        dotData: FlDotData(
          show: true,
          getDotPainter: (_, __, ___, ____) => FlDotCirclePainter(
            radius: 4,
            color: color,
            strokeWidth: 2,
            strokeColor: Colors.white,
          ),
        ),
        barWidth: 3,
        belowBarData:
        BarAreaData(show: true, color: color.withOpacity(0.15)),
      );

  /* -----------------------------------------------------------
   *  4 graphiques finaux
   * ----------------------------------------------------------*/
  Widget _bloodPressureChart() {
    const minY = 60, maxY = 180, interval = 20;
    return LineChart(
      LineChartData(
        minY: minY.toDouble(),
        maxY: maxY.toDouble(),
        gridData: _grid(),
        titlesData: _titles(minY:60, maxY: 160, intervalY: 10),
        lineTouchData: LineTouchData(enabled: true),
        lineBarsData: [
          _line(_data.map((e) => FlSpot(e.day.toDouble(), e.systolic)).toList(),
              Colors.redAccent),
          _line(
              _data.map((e) => FlSpot(e.day.toDouble(), e.diastolic)).toList(),
              Colors.blueAccent),
        ],
      ),
    );
  }

  Widget _temperatureChart() {
    const minY = 35, maxY = 45, interval = 1;
    return LineChart(
      LineChartData(
        minY: minY.toDouble(),
        maxY: maxY.toDouble(),
        gridData: _grid(),
        titlesData: _titles(minY: 35, maxY: 45, intervalY:1),
        lineTouchData: LineTouchData(enabled: true),
        lineBarsData: [
          _line(
              _data.map((e) => FlSpot(e.day.toDouble(), e.temperature)).toList(),
              Colors.orangeAccent),
        ],
      ),
    );
  }

  Widget _weightChart() {
    final weights = _data.map((e) => e.weight).toList();
    final minY = (weights.reduce((a, b) => a < b ? a : b) - 2).roundToDouble();
    final maxY = (weights.reduce((a, b) => a > b ? a : b) + 2).roundToDouble();
    final interval = (maxY - minY) / 6;
    return LineChart(
      LineChartData(
        minY: minY,
        maxY: maxY,
        gridData: _grid(),
        titlesData: _titles(minY: minY, maxY: maxY, intervalY: interval),
        lineTouchData: LineTouchData(enabled: true),
        lineBarsData: [
          _line(_data.map((e) => FlSpot(e.day.toDouble(), e.weight)).toList(),
              Colors.greenAccent),
        ],
      ),
    );
  }

  Widget _heartRateChart() {
    const minY = 80, maxY = 180, interval = 10;
    return LineChart(
      LineChartData(
        minY: minY.toDouble(),
        maxY: maxY.toDouble(),
        gridData: _grid(),
        titlesData: _titles(minY: 80, maxY: 150, intervalY: 10),
        lineTouchData: LineTouchData(enabled: true),
        lineBarsData: [
          _line(
              _data.map((e) => FlSpot(e.day.toDouble(), e.heartRate)).toList(),
              Colors.purpleAccent),
        ],
      ),
    );
  }
}

/* -------------------------- WIDGETS -------------------------- */
class _ChartCard extends StatelessWidget {
  final String title;
  final Color color;
  final Widget child;

  const _ChartCard({
    required this.title,
    required this.color,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: LinearGradient(
          colors: [
            color.withOpacity(0.15),
            color.withOpacity(0.05),
          ],
        ),
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.2),
            blurRadius: 12,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: isDark ? Colors.white : Colors.black87,
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(height: 200, child: child),
          ],
        ),
      ),
    );
  }
}

class _SkeletonCharts extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: List.generate(
          4,
              (_) => Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: Container(
              height: 260,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(24),
                color: Colors.grey[300],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/* -------------------------- DATA MODEL -------------------------- */
class _DataPoint {
  final int day;
  final DateTime date;
  final double systolic;
  final double diastolic;
  final double temperature;
  final double weight;
  final double heartRate;

  _DataPoint({
    required this.day,
    required this.date,
    required this.systolic,
    required this.diastolic,
    required this.temperature,
    required this.weight,
    required this.heartRate,
  });
}