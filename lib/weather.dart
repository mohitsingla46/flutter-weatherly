import 'dart:convert';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:weatherly/additional_info.dart';
import 'package:weatherly/hourly_forcast.dart';
import 'package:http/http.dart' as http;

class Weather extends StatefulWidget {
  const Weather({super.key});

  @override
  State<Weather> createState() => _WeatherState();
}

class _WeatherState extends State<Weather> {
  late Future<Map<String, dynamic>> weatherData;

  @override
  initState() {
    super.initState();
    weatherData = getcurrentweather();
  }

  Future<Map<String, dynamic>> getcurrentweather() async {
    try {
      String city = "Kharar";
      String apiKey = "548f32b01d1744c89638ef5db2c39919";
      var url = Uri.parse(
        'https://api.openweathermap.org/data/2.5/forecast?q=$city&appid=$apiKey&units=metric',
      );
      var response = await http.get(url);
      final data = jsonDecode(response.body);

      if (data['cod'] != '200') {
        throw "Error fetching weather data: ${data['message']}";
      }

      return data;
    } catch (e) {
      throw e.toString();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Weatherly', style: TextStyle(fontWeight: FontWeight.bold)),
        actions: [
          IconButton(
            icon: Icon(Icons.refresh),
            onPressed: () {
              setState(() {
                weatherData = getcurrentweather();
              });
            },
          ),
        ],
      ),
      body: FutureBuilder(
        future: weatherData,
        builder: (context, asyncSnapshot) {
          if (asyncSnapshot.connectionState == ConnectionState.waiting) {
            return Center(child: CircularProgressIndicator.adaptive());
          }

          if (asyncSnapshot.hasError) {
            return Center(
              child: Text("Error: ${asyncSnapshot.error.toString()}"),
            );
          }

          final data = asyncSnapshot.data as Map<String, dynamic>;
          final currentWeather = data['list'][0];
          final currenttemperature = currentWeather['main']['temp'].round();
          final currentweatherCondition = currentWeather['weather'][0]['main'];
          final currentPressure = currentWeather['main']['pressure'];
          final currentHumidity = currentWeather['main']['humidity'];
          final double currentWindSpeed =
              (currentWeather['wind']['speed'] as num).toDouble();
          final int currentWindSpeedKMH = (currentWindSpeed * 3.6).round();

          final currentweatherConditionIcon = switch (currentweatherCondition) {
            "Clear" => Icons.sunny,
            "Clouds" => Icons.cloud,
            "Rain" => Icons.cloud_queue,
            "Thunderstorm" => Icons.flash_on,
            "Snow" => Icons.ac_unit,
            _ => Icons.wb_sunny,
          };

          return Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: double.infinity,
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        // Dark shadow for depth
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.3),
                          blurRadius: 20,
                          spreadRadius: 1,
                          offset: Offset(0, 10),
                        ),
                        // Lighter shadow for softer edges
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.2),
                          blurRadius: 10,
                          spreadRadius: -2,
                          offset: Offset(0, 5),
                        ),
                        // Top highlight for 3D effect
                        BoxShadow(
                          color: Colors.white.withValues(alpha: 0.1),
                          blurRadius: 5,
                          spreadRadius: 0,
                          offset: Offset(0, -2),
                        ),
                      ],
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(16),
                      child: BackdropFilter(
                        filter: ImageFilter.blur(sigmaX: 5, sigmaY: 5),
                        child: Container(
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: Colors.white.withValues(alpha: 0.2),
                            ),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(16.0),
                            child: Column(
                              children: [
                                Text(
                                  "$currenttemperature°C",
                                  style: TextStyle(
                                    fontSize: 32,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                SizedBox(height: 16),
                                Icon(currentweatherConditionIcon, size: 64),
                                SizedBox(height: 16),
                                Text(
                                  currentweatherCondition,
                                  style: TextStyle(fontSize: 20),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                SizedBox(height: 20),
                Text(
                  'Hourly Forecast',
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                ),
                SizedBox(height: 16),
                SizedBox(
                  height: 120,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    itemCount: 5,
                    itemBuilder: (context, index) {
                      final hourlyData = data['list'][index + 1];
                      final time = DateTime.parse(hourlyData['dt_txt']);
                      final hourlyTime = DateFormat('j').format(time);
                      final hourlyTemp = "${hourlyData['main']['temp'].round()}°C";
                      final hourlyCondition = hourlyData['weather'][0]['main'];
                      final hourlyIcon = switch (hourlyCondition) {
                        "Clear" => Icons.sunny,
                        "Clouds" => Icons.cloud,
                        "Rain" => Icons.cloud_queue,
                        "Thunderstorm" => Icons.flash_on,
                        "Snow" => Icons.ac_unit,
                        _ => Icons.wb_sunny,
                      };

                      return HourlyForecast(
                        time: hourlyTime,
                        icon: hourlyIcon,
                        temperature: hourlyTemp,
                      );
                    },
                  ),
                ),
                SizedBox(height: 20),
                Text(
                  'Additional Information',
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                ),
                SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    AdditionalInfo(
                      icon: Icons.water_drop,
                      label: 'Humidity',
                      value: '$currentHumidity%',
                    ),
                    AdditionalInfo(
                      icon: Icons.air,
                      label: 'Wind Speed',
                      value: '$currentWindSpeedKMH km/h',
                    ),
                    AdditionalInfo(
                      icon: Icons.compress,
                      label: 'Pressure',
                      value: '$currentPressure hPa',
                    ),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
