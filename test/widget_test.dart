import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:weather_app/main.dart';
import 'package:weather_app/models/weather.dart';
import 'package:weather_app/providers/weather_provider.dart';
import 'package:weather_app/repo/weather_repo.dart';

class FakeWeatherRepo extends WeatherRepo {
  FakeWeatherRepo(this._handler) : super(Dio());

  final Future<Weather> Function(double latitude, double longitude) _handler;
  final List<(double, double)> requestedCoordinates = [];

  @override
  Future<Weather> getWeather(double latitude, double longitude) {
    requestedCoordinates.add((latitude, longitude));
    return _handler(latitude, longitude);
  }
}

void main() {
  test('Weather.fromJson parses int and double values from current map', () {
    final weather = Weather.fromJson(<String, dynamic>{
      'current': <String, dynamic>{
        'temperature_2m': 22,
        'wind_speed_10m': 11.4,
      },
    });

    expect(weather.temperature, 22.0);
    expect(weather.windSpeed, 11.4);
  });

  testWidgets('shows loading indicator then data for Cairo', (tester) async {
    final completer = Completer<Weather>();
    final fakeRepo = FakeWeatherRepo((_, _) => completer.future);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          weatherRepoProvider.overrideWithValue(fakeRepo),
        ],
        child: const WeatherApp(),
      ),
    );

    expect(find.text('Cairo'), findsWidgets);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    completer.complete(const Weather(temperature: 22.4, windSpeed: 11.2));
    await tester.pumpAndSettle();

    expect(find.text('22.4 °C'), findsOneWidget);
    expect(find.text('Wind Speed: 11.2 km/h'), findsOneWidget);
    expect(find.byIcon(Icons.wb_cloudy), findsOneWidget);
    expect(fakeRepo.requestedCoordinates, [(30.04, 31.24)]);
  });

  testWidgets('selecting another city reloads weather automatically', (
    tester,
  ) async {
    final fakeRepo = FakeWeatherRepo((lat, lon) async {
      if (lat == 51.51 && lon == -0.13) {
        return const Weather(temperature: 10.5, windSpeed: 19.0);
      }
      return const Weather(temperature: 30.2, windSpeed: 8.5);
    });

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          weatherRepoProvider.overrideWithValue(fakeRepo),
        ],
        child: const WeatherApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('30.2 °C'), findsOneWidget);
    expect(find.byIcon(Icons.wb_sunny), findsOneWidget);

    await tester.tap(find.widgetWithText(ChoiceChip, 'London'));
    await tester.pumpAndSettle();

    expect(find.text('10.5 °C'), findsOneWidget);
    expect(find.text('Wind Speed: 19.0 km/h'), findsOneWidget);
    expect(find.byIcon(Icons.ac_unit), findsOneWidget);
    expect(fakeRepo.requestedCoordinates, [
      (30.04, 31.24),
      (51.51, -0.13),
    ]);
  });

  testWidgets('shows error state and retries on Try again tap', (tester) async {
    var shouldFail = true;
    final fakeRepo = FakeWeatherRepo((_, _) async {
      if (shouldFail) {
        throw Exception('No internet');
      }
      return const Weather(temperature: 20.0, windSpeed: 5.0);
    });

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          weatherRepoProvider.overrideWithValue(fakeRepo),
        ],
        child: const WeatherApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(
      find.text(
        'Unable to load weather data.\nPlease check your internet connection.',
      ),
      findsOneWidget,
    );
    expect(find.text('Try again'), findsOneWidget);

    shouldFail = false;
    await tester.tap(find.text('Try again'));
    await tester.pumpAndSettle();

    expect(find.text('20.0 °C'), findsOneWidget);
    expect(fakeRepo.requestedCoordinates.length, 2);
  });

  testWidgets('Refresh button invalidates weatherProvider', (tester) async {
    var callCount = 0;
    final fakeRepo = FakeWeatherRepo((_, _) async {
      callCount++;
      return Weather(temperature: 20.0 + callCount, windSpeed: 10.0);
    });

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          weatherRepoProvider.overrideWithValue(fakeRepo),
        ],
        child: const WeatherApp(),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('21.0 °C'), findsOneWidget);

    await tester.tap(find.widgetWithText(OutlinedButton, 'Refresh'));
    await tester.pumpAndSettle();

    expect(find.text('22.0 °C'), findsOneWidget);
    expect(callCount, 2);
  });
}
