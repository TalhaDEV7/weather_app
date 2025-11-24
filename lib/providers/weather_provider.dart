import 'package:flutter/material.dart';
import '../models/weather_model.dart';
import '../services/weather_service.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:geolocator/geolocator.dart';

class WeatherProvider extends ChangeNotifier {
  final WeatherService weatherService = WeatherService();

  WeatherModel? weather;
  bool isLoading = false;
  String? errorMessage;

  List<String> recentSearches = [];

  WeatherProvider() {
    loadRecentSearches();
  }

 
  Future<void> saveCity(String city) async {
    final prefs = await SharedPreferences.getInstance();

    // Avoid duplicates
    if (!recentSearches.contains(city)) {
      recentSearches.insert(0, city);
    }

   // recent search length
    if (recentSearches.length > 7) {
      recentSearches = recentSearches.sublist(0, 7);
    }

    prefs.setStringList('recent_searches', recentSearches);
    notifyListeners();
  }


  Future<void> loadRecentSearches() async {
    final prefs = await SharedPreferences.getInstance();
    recentSearches = prefs.getStringList('recent_searches') ?? [];
    notifyListeners();
  }

  Future<void> getWeather(String city) async {
    isLoading = true;
    errorMessage = null;
    notifyListeners();

    try {
      weather = await weatherService.fetchWeather(city);
      saveCity(city);
    } catch (error) {
      errorMessage = error.toString();
    }

    isLoading = false;
    notifyListeners();
  }

 
  Future<void> getWeatherByLocation() async {
    isLoading = true;
    notifyListeners();

    try {
      Position pos = await _determinePosition();
      weather = await weatherService.fetchWeatherByCoordinates(
        pos.latitude,
        pos.longitude,
      );
    } catch (e) {
      errorMessage = e.toString();
    }

    isLoading = false;
    notifyListeners();
  }

 
  Future<Position> _determinePosition() async {
    bool serviceEnabled;
    LocationPermission permission;

    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      throw Exception("Location services are disabled.");
    }

    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        throw Exception("Location permission denied.");
      }
    }

    if (permission == LocationPermission.deniedForever) {
      throw Exception("Location permission permanently denied.");
    }

    return await Geolocator.getCurrentPosition();
  }
}

