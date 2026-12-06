import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'app.dart';
import 'package:supershop_app/data/restaurant_store.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    final prefs = await SharedPreferences.getInstance();
    final store = RestaurantStore(prefs)..load();
    runApp(RestaurantApp(store: store));
  } catch (e) {
    runApp(MaterialApp(
        home: Scaffold(
            body: Center(child: Text('Unable to open local POS data: $e')))));
  }
}
