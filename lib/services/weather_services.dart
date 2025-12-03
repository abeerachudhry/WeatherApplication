import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/weathers.dart';
import '../models/forecast.dart';
import '../secrets.dart';

class WeatherService {
  static const String baseUrl = "https://api.openweathermap.org/data/2.5";

  Future<Weather> getCurrentWeather(String city) async {
    final url = Uri.parse("$baseUrl/weather?q=$city&appid=$WEATHER_API_KEY&units=metric");
    final res = await http.get(url);

    if (res.statusCode == 200) {
      return Weather.fromJson(json.decode(res.body));
    }
    throw Exception("City not found");
  }

  Future<List<ForecastDay>> getForecast(String city) async {
    final url = Uri.parse("$baseUrl/forecast?q=$city&appid=$WEATHER_API_KEY&units=metric");
    final res = await http.get(url);

    if (res.statusCode != 200) {
      throw Exception("Failed to fetch forecast");
    }

    final data = json.decode(res.body);
    final List list = data['list'];

    List<ForecastDay> forecast = [];
    for (int i = 0; i < list.length && forecast.length < 3; i += 8) {
      final item = list[i];

      forecast.add(
        ForecastDay(
          date: item['dt_txt'].split(" ")[0],
          minTemp: (item['main']['temp_min'] as num).toDouble(),
          maxTemp: (item['main']['temp_max'] as num).toDouble(),
          description: item['weather'][0]['description'],
          icon: item['weather'][0]['icon'],
        ),
      );
    }
    return forecast;
  }
}
