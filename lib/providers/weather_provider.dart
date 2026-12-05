import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/weather.dart';
import '../repo/weather_repo.dart';
import 'city_provider.dart';

final dioProvider = Provider<Dio>((ref) => Dio());

final weatherRepoProvider = Provider<WeatherRepo>((ref) {
  final dio = ref.watch(dioProvider);
  return WeatherRepo(dio);
});

final weatherProvider = FutureProvider<Weather>(
  (ref) {
    final city = ref.watch(selectedCityProvider);
    final weatherRepo = ref.watch(weatherRepoProvider);
    return weatherRepo.getWeather(city.latitude, city.longitude);
  },
  retry: (retryCount, error) => null,
);
