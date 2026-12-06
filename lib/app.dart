import 'package:flutter/material.dart';
import 'package:supershop_app/core/theme/app_theme.dart';
import 'package:supershop_app/data/restaurant_store.dart';
import 'package:supershop_app/features/workspace/home_screen.dart';

class RestaurantApp extends StatelessWidget {
  const RestaurantApp({super.key, required this.store});
  final RestaurantStore store;
  @override
  Widget build(BuildContext context) => MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'Restaurant POS',
        theme: AppTheme.light(),
        home: Home(store: store),
      );
}
