import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/weather_model.dart';

class WeatherService {
  final String apiKey = "6b3857b4c2967841a1b78df507c7b98b";

  Future<WeatherModel> fetchWeather(String city) async {
    if (city.trim().isEmpty) {
      throw Exception("Please enter a city name");
    }

    final url = Uri.parse(
      "https://api.openweathermap.org/data/2.5/weather?q=$city&appid=$apiKey&units=metric"
    );

    try {
      final response = await http.get(url);

      if (response.statusCode == 200) {
        return WeatherModel.fromJson(jsonDecode(response.body));
      } else {
        final body = jsonDecode(response.body);
        throw Exception(body["message"] ?? "Failed to load weather");
      }
    } catch (e) {
      throw Exception("No internet connection");
    }
  }

  Future<WeatherModel> fetchWeatherByCoordinates(double lat, double lon) async {
    final url = Uri.parse(
      "https://api.openweathermap.org/data/2.5/weather?lat=$lat&lon=$lon&appid=$apiKey&units=metric"
    );

    try {
      final response = await http.get(url);

      if (response.statusCode == 200) {
        return WeatherModel.fromJson(jsonDecode(response.body));
      } else {
        final body = jsonDecode(response.body);
        throw Exception(body["message"] ?? "Failed to load weather by location");
      }
    } catch (e) {
      throw Exception("There is No internet connection");
    }
  }
}
