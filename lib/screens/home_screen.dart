import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../services/weather_services.dart';
import '../models/weathers.dart';
import '../models/forecast.dart';
import '../widgets/weather_card.dart';
import '../widgets/forecast_card.dart';
import '../widgets/animated_background.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final WeatherService _weatherService = WeatherService();
  final TextEditingController _cityController = TextEditingController();

  Weather? _currentWeather;
  List<ForecastDay> _forecast = [];
  bool _loading = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadLastCity();
  }

  Future<void> _loadLastCity() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String city = prefs.getString("lastCity") ?? "London";
    _cityController.text = city;
    _fetchWeather(city);
  }

  Future<void> _saveLastCity(String city) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setString("lastCity", city);
  }

  Future<void> _fetchWeather(String city) async {
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      _saveLastCity(city);

      final weather = await _weatherService.getCurrentWeather(city);
      final forecast = await _weatherService.getForecast(city);

      setState(() {
        _currentWeather = weather;
        _forecast = forecast;
      });
    } catch (e) {
      setState(() {
        _error = "⚠ Error: $e";
      });
    } finally {
      setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      extendBodyBehindAppBar: true,

      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),

      body: Stack(
        children: [
          // Animated Weather Background
          AnimatedWeatherBackground(
            condition: _currentWeather?.description ?? "clear",
          ),

          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // 🎨 Stylish Weather App Title
                  Text(
                    "Weather App",
                    style: TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.5,
                      color: Colors.white.withValues(alpha: 0.9),
                      shadows: [
                        Shadow(
                          color: Colors.white.withValues(alpha: 0.7),
                          blurRadius: 20,
                          offset: Offset(0, 0),
                        ),
                        Shadow(
                          color: Colors.black.withValues(alpha: 0.2),
                          blurRadius: 10,
                          offset: Offset(2, 2),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 20),

                  // Search bar
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _cityController,
                          decoration: InputDecoration(
                            hintText: "Enter city",
                            filled: true,
                            fillColor: Colors.white.withValues(alpha: 0.8),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      ElevatedButton(
                        onPressed: () {
                          final city = _cityController.text.trim();
                          if (city.isNotEmpty) _fetchWeather(city);
                        },
                        child: const Text("Search"),
                      ),
                    ],
                  ),

                  const SizedBox(height: 20),

                  if (_loading)
                    const Center(
                        child:
                        CircularProgressIndicator(color: Colors.white)),

                  if (_error != null)
                    Card(
                      color: Colors.red[200],
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Text(
                          _error!,
                          style: const TextStyle(fontSize: 16),
                        ),
                      ),
                    ),

                  const SizedBox(height: 12),

                  if (_currentWeather != null)
                    Center(
                      child: WeatherCard(weather: _currentWeather!),
                    ),

                  const SizedBox(height: 20),

                  if (_forecast.isNotEmpty)
                    Expanded(
                      child: ListView(
                        scrollDirection: Axis.horizontal,
                        children: _forecast
                            .map((f) => Padding(
                          padding: const EdgeInsets.only(right: 12),
                          child: ForecastCard(forecast: f),
                        ))
                            .toList(),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
