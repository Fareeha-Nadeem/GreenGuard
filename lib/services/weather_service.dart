import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class WeatherService {

  static const String _apiKey = 'bb9926ce18a05a10d8e39e5084148690';
  static const String _baseUrl = 'https://api.openweathermap.org/data/2.5';

  static Map<String, WeatherData> _weatherCache = {};
  static DateTime _lastFetch = DateTime.now().subtract(const Duration(minutes: 30));

  static const Map<String, Map<String, double>> pakistaniCities = {
    'Karachi': {'lat': 24.8607, 'lon': 67.0011},
    'Lahore': {'lat': 31.5204, 'lon': 74.3587},
    'Islamabad': {'lat': 33.6844, 'lon': 73.0479},
    'Rawalpindi': {'lat': 33.5651, 'lon': 73.0169},
    'Faisalabad': {'lat': 31.4504, 'lon': 73.1350},
    'Multan': {'lat': 30.1575, 'lon': 71.5249},
    'Hyderabad': {'lat': 25.3960, 'lon': 68.3578},
    'Peshawar': {'lat': 34.0151, 'lon': 71.5249},
    'Quetta': {'lat': 30.1798, 'lon': 66.9750},
  };

  Future<WeatherData> getWeatherForCity(String cityName) async {
    if (_weatherCache.containsKey(cityName) &&
        DateTime.now().difference(_lastFetch).inMinutes < 30) {
      return _weatherCache[cityName]!;
    }

    try {
      final coordinates = pakistaniCities[cityName];
      if (coordinates == null) {
        throw Exception('City not found');
      }

      final url = '$_baseUrl/weather?lat=${coordinates['lat']}&lon=${coordinates['lon']}&appid=$_apiKey&units=metric';
      final response = await http.get(Uri.parse(url));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final weather = WeatherData.fromJson(data);

        // Update cache
        _weatherCache[cityName] = weather;
        _lastFetch = DateTime.now();

        return weather;
      } else {
        throw Exception('Failed to load weather data');
      }
    } catch (e) {
      debugPrint('Weather API Error: $e');
      return _getMockWeatherData(cityName);
    }
  }

  WeatherData _getMockWeatherData(String cityName) {
    final random = DateTime.now().millisecond;
    final temp = 28 + (random % 8);
    final humidity = 55 + (random % 20);
    final conditions = ['Sunny', 'Partly Cloudy', 'Clear', 'Hot'][random % 4];

    return WeatherData(
      temperature: temp.toDouble(),
      humidity: humidity.toDouble(),
      condition: conditions,
      cityName: cityName,
      windSpeed: 5 + (random % 10).toDouble(),
      pressure: 1010 + (random % 15),
      feelsLike: (temp - 2).toDouble(),
    );
  }

  String getPlantCareAdvice(WeatherData weather) {
    if (weather.temperature > 35) {
      return '🌡️ Extreme heat! Water your plants in the evening and provide shade.';
    } else if (weather.temperature > 30) {
      return '☀️ Hot day! Increase watering frequency and mist leaves.';
    } else if (weather.humidity < 40) {
      return '💧 Low humidity! Group plants together or use a humidifier.';
    } else if (weather.condition.contains('Rain')) {
      return '🌧️ Rain expected! Hold off on watering today.';
    } else if (weather.condition.contains('Cloud')) {
      return '☁️ Cloudy day - good for transplanting and pruning.';
    }
    return '🌱 Perfect conditions for plant care!';
  }
}

class WeatherData {
  final double temperature;
  final double humidity;
  final String condition;
  final String cityName;
  final double windSpeed;
  final int pressure;
  final double feelsLike;

  WeatherData({
    required this.temperature,
    required this.humidity,
    required this.condition,
    required this.cityName,
    required this.windSpeed,
    required this.pressure,
    required this.feelsLike,
  });

  factory WeatherData.fromJson(Map<String, dynamic> json) {
    return WeatherData(
      temperature: json['main']['temp'].toDouble(),
      humidity: json['main']['humidity'].toDouble(),
      condition: json['weather'][0]['main'],
      cityName: json['name'],
      windSpeed: json['wind']['speed'].toDouble(),
      pressure: json['main']['pressure'],
      feelsLike: json['main']['feels_like'].toDouble(),
    );
  }

  IconData getWeatherIcon() {
    switch (condition.toLowerCase()) {
      case 'clear':
        return Icons.wb_sunny_rounded;
      case 'clouds':
        return Icons.cloud_rounded;
      case 'rain':
      case 'drizzle':
        return Icons.water_drop_rounded;
      case 'thunderstorm':
        return Icons.flash_on_rounded;
      case 'snow':
        return Icons.ac_unit_rounded;
      case 'mist':
      case 'fog':
      case 'haze':
        return Icons.cloud_queue_rounded;
      default:
        return Icons.wb_cloudy_rounded;
    }
  }

  Color getWeatherColor() {
    if (temperature > 35) return Colors.red;
    if (temperature > 30) return Colors.orange;
    if (temperature < 15) return Colors.blue;
    if (condition.contains('Rain')) return Colors.lightBlue;
    return Colors.amber;
  }
}


class WeatherProvider extends ChangeNotifier {
  WeatherData? _currentWeather;
  String _selectedCity = 'Karachi';
  bool _isLoading = false;
  final WeatherService _weatherService = WeatherService();

  WeatherData? get currentWeather => _currentWeather;
  String get selectedCity => _selectedCity;
  bool get isLoading => _isLoading;

  Future<void> loadWeather() async {
    _isLoading = true;
    notifyListeners();

    try {
      _currentWeather = await _weatherService.getWeatherForCity(_selectedCity);
    } catch (e) {
      debugPrint('Weather loading error: $e');
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<void> changeCity(String city) async {
    _selectedCity = city;
    await loadWeather();

    // Save to preferences
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('selected_city', city);
  }

  Future<void> loadSavedCity() async {
    final prefs = await SharedPreferences.getInstance();
    _selectedCity = prefs.getString('selected_city') ?? 'Karachi';
    await loadWeather();
  }
}