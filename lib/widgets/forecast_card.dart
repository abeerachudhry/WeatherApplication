import 'package:flutter/material.dart';
import '../models/forecast.dart';

class ForecastCard extends StatelessWidget {
  final ForecastDay forecast;
  const ForecastCard({super.key, required this.forecast});

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Colors.orange[100],
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      margin: const EdgeInsets.symmetric(horizontal: 8),
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(forecast.date, style: const TextStyle(fontWeight: FontWeight.bold)),
            Image.network("https://openweathermap.org/img/wn/${forecast.icon}.png"),
            Text("${forecast.minTemp.toStringAsFixed(1)}°C - ${forecast.maxTemp.toStringAsFixed(1)}°C"),
            Text(forecast.description),
          ],
        ),
      ),
    );
  }
}
