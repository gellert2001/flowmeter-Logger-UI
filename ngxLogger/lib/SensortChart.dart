import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:ngxlogger/WebSocket.dart';
import '';

class SensorChart extends StatelessWidget {
  final SocketService socket; // A kért attribútum

  const SensorChart({super.key, required this.socket});

  @override
  Widget build(BuildContext context) {
    final data = socket.readData;

    if (data.isEmpty) {
      return const SizedBox(
        height: 200,
        child: Center(child: Text('Waitng for the data')),
      );
    }

    final orderedData = data.reversed.toList();
    final spots = List.generate(
      orderedData.length,
          (i) => FlSpot(i.toDouble(), orderedData[i].value),
    );

    return SizedBox(
      height: 220,
      child: LineChart(
        LineChartData(
          lineBarsData: [
            LineChartBarData(
              spots: spots,
              isCurved: true,
              color: Colors.orange,
              barWidth: 3,
            ),
          ],
        ),
        duration: Duration.zero,
      ),
    );
  }
}