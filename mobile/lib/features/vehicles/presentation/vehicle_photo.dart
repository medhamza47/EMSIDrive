import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Displays the photo recorded for a model in the bundled vehicle catalog.
class VehiclePhoto extends StatelessWidget {
  const VehiclePhoto({
    required this.brand,
    required this.model,
    this.vehicleType = 'VOITURE',
    this.width = 72,
    this.height = 52,
    super.key,
  });

  final String brand;
  final String model;
  final String vehicleType;
  final double width;
  final double height;

  static Future<Map<String, String>>? _photosFuture;

  static Future<Map<String, String>> _loadPhotos() async {
    final source = await rootBundle.loadString('assets/vehicles/catalog.json');
    final catalog = jsonDecode(source) as Map<String, dynamic>;
    final models = catalog['models'] as List<dynamic>;
    return {
      for (final entry in models)
        if (entry['image'] case final String image)
          '${(entry['brand'] as String).trim().toLowerCase()}|'
                  '${(entry['model'] as String).trim().toLowerCase()}':
              image,
    };
  }

  static Future<Map<String, String>> get _photos =>
      _photosFuture ??= _loadPhotos();

  Widget _placeholder(BuildContext context) => ColoredBox(
    color: Theme.of(context).colorScheme.surfaceContainerHigh,
    child: Icon(
      vehicleType.toUpperCase() == 'MOTO'
          ? Icons.two_wheeler_outlined
          : Icons.directions_car_outlined,
      color: Theme.of(context).colorScheme.primary,
    ),
  );

  @override
  Widget build(BuildContext context) {
    final key = '${brand.trim().toLowerCase()}|${model.trim().toLowerCase()}';
    return ClipRRect(
      borderRadius: BorderRadius.circular(10),
      child: SizedBox(
        width: width,
        height: height,
        child: FutureBuilder<Map<String, String>>(
          future: _photos,
          builder: (context, snapshot) {
            final path = snapshot.data?[key];
            if (path == null) return _placeholder(context);
            return Image.asset(
              path,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) =>
                  _placeholder(context),
            );
          },
        ),
      ),
    );
  }
}
