import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'screens/temperature_chart_screen.dart';

void main() {
  runApp(const PlotToolApp());
}

class PlotToolApp extends StatelessWidget {
  const PlotToolApp({super.key});

  @override
  Widget build(BuildContext context) {
    final textTheme = GoogleFonts.spaceGroteskTextTheme();

    return MaterialApp(
      title: 'PlotTool',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: const ColorScheme.light(
          primary: Color(0xFF0E5A8A),
          secondary: Color(0xFF2E8B57),
          surface: Color(0xFFF4F1EA),
        ),
        scaffoldBackgroundColor: const Color(0xFFF4F1EA),
        textTheme: textTheme,
      ),
      home: const TemperatureChartScreen(),
    );
  }
}
