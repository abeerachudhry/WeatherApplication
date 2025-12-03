import 'dart:ui';
import 'package:flutter/material.dart';
import '../models/weathers.dart';

class WeatherCard extends StatelessWidget {
  final Weather weather;

  const WeatherCard({super.key, required this.weather});

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(25),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
        child: Container(
          width: 260,
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.18),
            borderRadius: BorderRadius.circular(25),
            border: Border.all(width: 1, color: Colors.white.withOpacity(0.3)),
          ),
          child: Column(
            children: [
              Text(weather.cityName,
                  style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold)),
              const SizedBox(height: 10),
              Icon(Icons.wb_sunny, size: 48, color: Colors.yellow.shade800),
              const SizedBox(height: 10),
              Text("${weather.temp.toStringAsFixed(1)}°C",
                  style: const TextStyle(fontSize: 44, fontWeight: FontWeight.w600)),
              Text(weather.description, style: const TextStyle(fontSize: 20)),
              const SizedBox(height: 12),
              Text("Humidity: ${weather.humidity}%", style: const TextStyle(fontSize: 16)),
              Text("Wind: ${weather.windSpeed} m/s", style: const TextStyle(fontSize: 16)),
            ],
          ),
        ),
      ),
    );
  }
}
