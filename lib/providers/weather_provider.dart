import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/weather_model.dart';
import '../services/weather_service.dart';

class WeatherProvider extends ChangeNotifier {
  final WeatherService weatherService = WeatherService();

  WeatherModel? weather;
  bool isLoading = false;
  String? errorMessage;

  List<String> recentSearches = [];

  double? currentLat;
  double? currentLon;

  WeatherProvider() {
    loadRecentSearches();
    loadLastWeatherOnStartup();
  }

  // --------------------------------------------------------------------------
  // SAVE LOCATION
  // --------------------------------------------------------------------------
  void setLocation(double lat, double lon) {
    currentLat = lat;
    currentLon = lon;
    notifyListeners();
  }

  // --------------------------------------------------------------------------
  // SAVE RECENT SEARCH CITY LIST
  // --------------------------------------------------------------------------
  Future<void> saveCity(String city) async {
    final prefs = await SharedPreferences.getInstance();

    if (!recentSearches.contains(city)) {
      recentSearches.insert(0, city);
    }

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

  // --------------------------------------------------------------------------
  // SAVE & LOAD LAST WEATHER DATA (OFFLINE SUPPORT)
  // --------------------------------------------------------------------------
  Future<void> saveLastWeather(WeatherModel model) async {
    final prefs = await SharedPreferences.getInstance();
    prefs.setString('last_weather_json', jsonEncode(model.toJson()));
    prefs.setString('last_city', model.name ?? "");
  }

  Future<void> loadLastWeatherOnStartup() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonString = prefs.getString('last_weather_json');

    if (jsonString != null) {
      final jsonData = jsonDecode(jsonString);
      weather = WeatherModel.fromJson(jsonData);
      notifyListeners();
    }
  }

  // --------------------------------------------------------------------------
  // GET WEATHER BY CITY
  // --------------------------------------------------------------------------
  Future<void> getWeather(String city) async {
    isLoading = true;
    errorMessage = null;
    notifyListeners();

    try {
      weather = await weatherService.fetchWeather(city);
      saveCity(city);
      await saveLastWeather(weather!);
    } catch (error) {
      errorMessage = error.toString();
    }

    isLoading = false;
    notifyListeners();
  }

  // --------------------------------------------------------------------------
  // GET WEATHER BY CURRENT LOCATION
  // --------------------------------------------------------------------------
  Future<void> getWeatherByLocation() async {
    isLoading = true;
    errorMessage = null;
    notifyListeners();

    try {
      Position pos = await _determinePosition();

      setLocation(pos.latitude, pos.longitude);

      weather = await weatherService.fetchWeatherByCoordinates(
        pos.latitude,
        pos.longitude,
      );

      await saveLastWeather(weather!);

    } catch (e) {
      errorMessage = e.toString();
    }

    isLoading = false;
    notifyListeners();
  }

  // --------------------------------------------------------------------------
  // PERMISSION HANDLING
  // --------------------------------------------------------------------------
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

    return await Geolocator.getCurrentPosition(
      desiredAccuracy: LocationAccuracy.high,
    );
  }
}
