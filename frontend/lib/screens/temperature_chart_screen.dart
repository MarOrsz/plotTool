import 'dart:math' as math;

import 'package:file_picker/file_picker.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../models/temperature_point.dart';
import '../services/api_service.dart';

class TemperatureChartScreen extends StatefulWidget {
  const TemperatureChartScreen({super.key});

  @override
  State<TemperatureChartScreen> createState() => _TemperatureChartScreenState();
}

class _TemperatureChartScreenState extends State<TemperatureChartScreen> {
  final ApiService _api = ApiService();
  final DateFormat _labelFormat = DateFormat('HH:mm');

  List<TemperaturePoint> _points = const [];
  bool _isLoading = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadSample();
  }

  Future<void> _loadSample() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final points = await _api.fetchSample();
      if (!mounted) return;
      setState(() => _points = points);
    } catch (err) {
      if (!mounted) return;
      setState(() => _error = err.toString());
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _pickAndUploadXml() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['xml'],
      withData: true,
    );

    if (result == null || result.files.isEmpty) {
      return;
    }

    final file = result.files.single;
    if (file.bytes == null) {
      setState(() => _error = 'Could not read the selected file bytes.');
      return;
    }

    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final points = await _api.uploadXml(file.bytes!, file.name);
      if (!mounted) return;
      setState(() => _points = points);
    } catch (err) {
      if (!mounted) return;
      setState(() => _error = err.toString());
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFFF7EFD8), Color(0xFFD5E5D5), Color(0xFFD0DFE8)],
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 8),
                Text(
                  'Temperature Plot',
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.8,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Upload XML or use sample data from backend',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(height: 16),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: [
                    ElevatedButton.icon(
                      onPressed: _isLoading ? null : _pickAndUploadXml,
                      icon: const Icon(Icons.upload_file),
                      label: const Text('Upload XML'),
                    ),
                    OutlinedButton.icon(
                      onPressed: _isLoading ? null : _loadSample,
                      icon: const Icon(Icons.refresh),
                      label: const Text('Load Sample'),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                if (_isLoading)
                  const LinearProgressIndicator(minHeight: 3)
                else if (_error != null)
                  Text(
                    _error!,
                    style: const TextStyle(color: Colors.redAccent),
                  ),
                const SizedBox(height: 16),
                Expanded(
                  child: Card(
                    elevation: 1,
                    color: Colors.white.withValues(alpha: 0.75),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(12, 12, 18, 18),
                      child: _points.isEmpty
                          ? const Center(child: Text('No points available'))
                          : LineChart(_buildChartData()),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  LineChartData _buildChartData() {
    final minTemp = _points.map((p) => p.temperatureC).reduce(math.min);
    final maxTemp = _points.map((p) => p.temperatureC).reduce(math.max);

    final spots = <FlSpot>[];
    for (var i = 0; i < _points.length; i++) {
      spots.add(FlSpot(i.toDouble(), _points[i].temperatureC));
    }

    return LineChartData(
      minY: (minTemp - 1).floorToDouble(),
      maxY: (maxTemp + 1).ceilToDouble(),
      gridData: FlGridData(
        show: true,
        drawVerticalLine: false,
        horizontalInterval: 1,
      ),
      borderData: FlBorderData(show: false),
      titlesData: FlTitlesData(
        topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
        rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
        bottomTitles: AxisTitles(
          sideTitles: SideTitles(
            showTitles: true,
            reservedSize: 36,
            interval: _points.length > 8 ? (_points.length / 4).ceilToDouble() : 1,
            getTitlesWidget: (value, meta) {
              final index = value.round();
              if (index < 0 || index >= _points.length) {
                return const SizedBox.shrink();
              }
              return Transform.rotate(
                angle: -0.3,
                child: Text(
                  _labelFormat.format(_points[index].timestamp),
                  style: const TextStyle(fontSize: 10),
                ),
              );
            },
          ),
        ),
        leftTitles: AxisTitles(
          sideTitles: SideTitles(
            showTitles: true,
            reservedSize: 42,
            interval: 1,
            getTitlesWidget: (value, meta) => Text(
              '${value.toStringAsFixed(0)}°C',
              style: const TextStyle(fontSize: 11),
            ),
          ),
        ),
      ),
      lineBarsData: [
        LineChartBarData(
          spots: spots,
          color: const Color(0xFF0E5A8A),
          barWidth: 3,
          isCurved: true,
          belowBarData: BarAreaData(
            show: true,
            color: const Color(0xFF0E5A8A).withValues(alpha: 0.15),
          ),
          dotData: FlDotData(show: _points.length < 40),
        ),
      ],
      lineTouchData: LineTouchData(
        enabled: true,
        touchTooltipData: LineTouchTooltipData(
          tooltipBgColor: const Color(0xFF2A3439),
          getTooltipItems: (items) {
            return items.map((item) {
              final point = _points[item.spotIndex];
              final time = DateFormat('yyyy-MM-dd HH:mm').format(point.timestamp);
              return LineTooltipItem(
                '$time\n${point.temperatureC.toStringAsFixed(1)} °C',
                const TextStyle(color: Colors.white),
              );
            }).toList();
          },
        ),
      ),
    );
  }
}
