import 'package:dio/dio.dart';

import '../models/weather.dart';

class WeatherRepo {
  final Dio _dio;

  const WeatherRepo(this._dio);

  static const String _baseUrl = 'https://api.open-meteo.com/v1/forecast';

  Future<Weather> getWeather(double latitude, double longitude) async {
    final response = await _dio.get<Map<String, dynamic>>(
      _baseUrl,
      queryParameters: <String, dynamic>{
        'latitude': latitude,
        'longitude': longitude,
        'current': 'temperature_2m,wind_speed_10m',
      },
    );
    return Weather.fromJson(response.data!);
  }
}
