import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:url_launcher/url_launcher.dart';

class VehicleBrand {
  const VehicleBrand({required this.name, this.logoPath});

  final String name;
  final String? logoPath;

  static final Map<String, Future<List<VehicleBrand>>> _brandsFutures = {};

  static Future<List<VehicleBrand>> loadAll({String vehicleType = 'VOITURE'}) {
    final type = vehicleType.toUpperCase();
    return _brandsFutures.putIfAbsent(type, () => _load(type));
  }

  static Future<List<VehicleBrand>> _load(String vehicleType) async {
    if (vehicleType == 'MOTO') {
      final models = await VehicleModel.loadAll();
      final source = await rootBundle.loadString(
        'assets/vehicles/brands/logos.json',
      );
      final data = jsonDecode(source) as Map<String, dynamic>;
      final logos = <String, String>{
        for (final raw in [
          ...(data['logos'] as List<dynamic>),
          ...((data['motorcycleLogos'] as List<dynamic>?) ?? const []),
        ])
          (raw['brand'] as String).trim().toLowerCase():
              raw['image'] as String,
      };
      final names =
          models
              .where((model) => model.vehicleType == vehicleType)
              .map((model) => model.brand)
              .toSet()
              .toList()
            ..sort((a, b) => a.toLowerCase().compareTo(b.toLowerCase()));
      return names
          .map(
            (name) => VehicleBrand(
              name: name,
              logoPath: logos[name.trim().toLowerCase()],
            ),
          )
          .toList();
    }
    final source = await rootBundle.loadString(
      'assets/vehicles/brands/logos.json',
    );
    final data = jsonDecode(source) as Map<String, dynamic>;
    final brands =
        (data['logos'] as List<dynamic>).map((entry) {
          final logo = entry as Map<String, dynamic>;
          return VehicleBrand(
            name: logo['brand'] as String,
            logoPath: logo['image'] as String,
          );
        }).toList()..sort(
          (a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()),
        );
    return brands;
  }
}

class VehicleModel {
  const VehicleModel({
    required this.brand,
    required this.name,
    required this.vehicleType,
    this.photoPath,
    this.photoAuthor,
    this.photoLicense,
    this.photoLicenseUrl,
    this.photoSourcePage,
    this.photoChanges,
  });

  final String name;
  final String? photoPath;
  final String vehicleType;
  final String? photoAuthor;
  final String? photoLicense;
  final String? photoLicenseUrl;
  final String? photoSourcePage;
  final String? photoChanges;

  static Future<List<VehicleModel>>? _modelsFuture;

  static Future<List<VehicleModel>> loadForBrand(
    String brand, {
    String vehicleType = 'VOITURE',
  }) async {
    final models = await (_modelsFuture ??= _loadAll());
    return models
        .where(
          (model) =>
              model.vehicleType == vehicleType.toUpperCase() &&
              model.brand.toLowerCase() == brand.toLowerCase(),
        )
        .toList(growable: false);
  }

  static Future<List<VehicleModel>> loadAll() => _modelsFuture ??= _loadAll();

  final String brand;

  static Future<List<VehicleModel>> _loadAll() async {
    final source = await rootBundle.loadString('assets/vehicles/catalog.json');
    final data = jsonDecode(source) as Map<String, dynamic>;
    final photoCredits = <String, Map<String, dynamic>>{
      for (final raw in data['images'] as List<dynamic>)
        '${(raw['type'] as String? ?? 'VOITURE').toUpperCase()}|'
                '${(raw['brand'] as String).trim().toLowerCase()}|'
                '${(raw['model'] as String).trim().toLowerCase()}':
            raw as Map<String, dynamic>,
    };
    return (data['models'] as List<dynamic>)
        .map((entry) {
          final model = entry as Map<String, dynamic>;
          final vehicleType = (model['type'] as String? ?? 'VOITURE')
              .toUpperCase();
          final credit =
              photoCredits['$vehicleType|${(model['brand'] as String).trim().toLowerCase()}|'
                  '${(model['model'] as String).trim().toLowerCase()}'];
          return VehicleModel(
            brand: model['brand'] as String,
            name: model['model'] as String,
            vehicleType: vehicleType,
            photoPath: model['image'] as String?,
            photoAuthor: credit?['author'] as String?,
            photoLicense: credit?['license'] as String?,
            photoLicenseUrl: credit?['licenseUrl'] as String?,
            photoSourcePage: credit?['sourcePage'] as String?,
            photoChanges: [
              credit?['imageChanges'] as String?,
              credit?['imageNote'] as String?,
            ].whereType<String>().where((value) => value.isNotEmpty).join(' '),
          );
        })
        .toList(growable: false);
  }
}

class VehicleBrandSelector extends StatelessWidget {
  const VehicleBrandSelector({
    required this.selectedBrand,
    required this.onChanged,
    this.allowClear = true,
    this.onModelSelected,
    this.vehicleType = 'VOITURE',
    super.key,
  });

  final String? selectedBrand;
  final ValueChanged<String?> onChanged;
  final bool allowClear;
  final ValueChanged<VehicleModel>? onModelSelected;
  final String vehicleType;

  Future<void> _openPicker(BuildContext context) async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (_) => _VehicleBrandPickerSheet(
        vehicleType: vehicleType,
        onBrandSelected: (brand) => onChanged(brand.name),
        onModelSelected: onModelSelected,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          vehicleType == 'MOTO' ? 'Marque de moto' : 'Marque de voiture',
          style: theme.textTheme.titleSmall,
        ),
        const SizedBox(height: 8),
        OutlinedButton(
          onPressed: () => _openPicker(context),
          style: OutlinedButton.styleFrom(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
          ),
          child: Row(
            children: [
              if (selectedBrand case final brand?) ...[
                FutureBuilder<List<VehicleBrand>>(
                  future: VehicleBrand.loadAll(vehicleType: vehicleType),
                  builder: (context, snapshot) {
                    final matches = snapshot.data?.where(
                      (item) => item.name == brand,
                    );
                    final selected = matches?.firstOrNull;
                    return selected == null
                        ? const SizedBox(width: 36, height: 36)
                        : _BrandLogo(brand: selected, size: 36);
                  },
                ),
                const SizedBox(width: 12),
              ] else ...[
                Icon(
                  vehicleType == 'MOTO'
                      ? Icons.two_wheeler_outlined
                      : Icons.directions_car_outlined,
                ),
                const SizedBox(width: 12),
              ],
              Expanded(
                child: Text(
                  selectedBrand ??
                      (allowClear
                          ? 'Toutes les marques'
                          : 'Choisir une marque'),
                  textAlign: TextAlign.start,
                ),
              ),
              if (selectedBrand != null && allowClear)
                IconButton(
                  tooltip: 'Effacer la marque',
                  onPressed: () => onChanged(null),
                  icon: const Icon(Icons.close, size: 18),
                  visualDensity: VisualDensity.compact,
                )
              else
                const Icon(Icons.arrow_drop_down),
            ],
          ),
        ),
      ],
    );
  }
}

class _VehicleBrandPickerSheet extends StatefulWidget {
  const _VehicleBrandPickerSheet({
    required this.onBrandSelected,
    required this.vehicleType,
    this.onModelSelected,
  });

  final ValueChanged<VehicleBrand> onBrandSelected;
  final ValueChanged<VehicleModel>? onModelSelected;
  final String vehicleType;

  @override
  State<_VehicleBrandPickerSheet> createState() =>
      _VehicleBrandPickerSheetState();
}

class _VehicleBrandPickerSheetState extends State<_VehicleBrandPickerSheet> {
  final _search = TextEditingController();
  String _query = '';
  VehicleBrand? _selectedBrand;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        bottom: MediaQuery.viewInsetsOf(context).bottom + 16,
      ),
      child: SizedBox(
        height: MediaQuery.sizeOf(context).height * 0.78,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                if (_selectedBrand != null)
                  IconButton(
                    tooltip: 'Retour aux marques',
                    onPressed: () => setState(() {
                      _selectedBrand = null;
                      _search.clear();
                      _query = '';
                    }),
                    icon: const Icon(Icons.arrow_back),
                  ),
                Expanded(
                  child: Text(
                    _selectedBrand?.name ?? 'Choisir une marque',
                    style: theme.textTheme.titleLarge,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _search,
              onChanged: (value) => setState(() => _query = value.trim()),
              decoration: InputDecoration(
                hintText: _selectedBrand == null
                    ? 'Rechercher une marque'
                    : 'Rechercher un modèle',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _query.isEmpty
                    ? null
                    : IconButton(
                        onPressed: () {
                          _search.clear();
                          setState(() => _query = '');
                        },
                        icon: const Icon(Icons.close),
                      ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: FutureBuilder<List<VehicleBrand>>(
                future: VehicleBrand.loadAll(vehicleType: widget.vehicleType),
                builder: (context, snapshot) {
                  if (snapshot.hasError) {
                    return const Center(
                      child: Text('Impossible de charger les marques.'),
                    );
                  }
                  if (!snapshot.hasData) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (_selectedBrand != null) {
                    return FutureBuilder<List<VehicleModel>>(
                      future: VehicleModel.loadForBrand(
                        _selectedBrand!.name,
                        vehicleType: widget.vehicleType,
                      ),
                      builder: (context, modelSnapshot) {
                        if (modelSnapshot.hasError) {
                          return const Center(
                            child: Text('Impossible de charger les modèles.'),
                          );
                        }
                        if (!modelSnapshot.hasData) {
                          return const Center(
                            child: CircularProgressIndicator(),
                          );
                        }
                        final models = modelSnapshot.data!
                            .where(
                              (model) => model.name.toLowerCase().contains(
                                _query.toLowerCase(),
                              ),
                            )
                            .toList(growable: false);
                        final photos = models
                            .where((model) => model.photoPath != null)
                            .length;
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Padding(
                              padding: const EdgeInsets.fromLTRB(4, 4, 4, 10),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    '$photos photo(s) disponible(s) sur ${models.length} modèle(s)',
                                    style: theme.textTheme.bodySmall,
                                  ),
                                  if (widget.vehicleType == 'MOTO') ...[
                                    const SizedBox(height: 3),
                                    Text(
                                      'Données modèles : VehiclesDB (CC BY 4.0)',
                                      style: theme.textTheme.labelSmall,
                                    ),
                                  ],
                                ],
                              ),
                            ),
                            Expanded(
                              child: models.isEmpty
                                  ? const Center(
                                      child: Text('Aucun modèle trouvé.'),
                                    )
                                  : ListView.separated(
                                      itemCount: models.length,
                                      separatorBuilder: (_, _) =>
                                          const Divider(height: 1),
                                      itemBuilder: (context, index) =>
                                          _VehicleModelTile(
                                            model: models[index],
                                            onTap:
                                                widget.onModelSelected == null
                                                ? null
                                                : () {
                                                    widget.onModelSelected!(
                                                      models[index],
                                                    );
                                                    Navigator.of(context).pop();
                                                  },
                                          ),
                                    ),
                            ),
                          ],
                        );
                      },
                    );
                  }
                  final brands = snapshot.data!
                      .where(
                        (brand) => brand.name.toLowerCase().contains(
                          _query.toLowerCase(),
                        ),
                      )
                      .toList(growable: false);
                  if (brands.isEmpty) {
                    return const Center(child: Text('Aucune marque trouvée.'));
                  }
                  return ListView.separated(
                    itemCount: brands.length,
                    separatorBuilder: (_, _) => const Divider(height: 1),
                    itemBuilder: (context, index) {
                      final brand = brands[index];
                      return ListTile(
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 4,
                        ),
                        leading: _BrandLogo(brand: brand, size: 44),
                        title: Text(brand.name),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () {
                          widget.onBrandSelected(brand);
                          setState(() {
                            _selectedBrand = brand;
                            _search.clear();
                            _query = '';
                          });
                        },
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _VehicleModelTile extends StatelessWidget {
  const _VehicleModelTile({required this.model, this.onTap});

  final VehicleModel model;
  final VoidCallback? onTap;

  Future<void> _showPhotoCredits(BuildContext context) async {
    final source = model.photoSourcePage;
    final licenseUrl = model.photoLicenseUrl;
    await showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Crédits de la photo'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Auteur : ${model.photoAuthor ?? 'non renseigné'}'),
            const SizedBox(height: 8),
            Text('Licence : ${model.photoLicense ?? 'non renseignée'}'),
            if (model.photoChanges case final changes?) ...[
              const SizedBox(height: 8),
              Text(changes),
            ],
          ],
        ),
        actions: [
          if (source != null && source.isNotEmpty)
            TextButton(
              onPressed: () => launchUrl(Uri.parse(source)),
              child: const Text('Voir la source'),
            ),
          if (licenseUrl != null && licenseUrl.isNotEmpty)
            TextButton(
              onPressed: () => launchUrl(Uri.parse(licenseUrl)),
              child: const Text('Voir la licence'),
            ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Fermer'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final photoPath = model.photoPath;
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
      leading: ClipRRect(
        borderRadius: BorderRadius.circular(9),
        child: SizedBox(
          width: 88,
          height: 56,
          child: photoPath == null
              ? ColoredBox(
                  color: Theme.of(context).colorScheme.surfaceContainerHigh,
                  child: Icon(
                    model.vehicleType == 'MOTO'
                        ? Icons.two_wheeler_outlined
                        : Icons.directions_car_outlined,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                )
              : Image.asset(
                  photoPath,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) => ColoredBox(
                    color: Theme.of(context).colorScheme.surfaceContainerHigh,
                    child: Icon(
                      model.vehicleType == 'MOTO'
                          ? Icons.two_wheeler_outlined
                          : Icons.directions_car_outlined,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                  ),
                ),
        ),
      ),
      title: Text(model.name),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (model.photoAuthor != null || model.photoLicense != null)
            IconButton(
              tooltip: 'Crédits de la photo',
              visualDensity: VisualDensity.compact,
              onPressed: () => _showPhotoCredits(context),
              icon: const Icon(Icons.info_outline, size: 20),
            ),
          if (onTap != null) const Icon(Icons.add_circle_outline),
        ],
      ),
      onTap: onTap,
    );
  }
}

class _BrandLogo extends StatelessWidget {
  const _BrandLogo({required this.brand, required this.size});

  final VehicleBrand brand;
  final double size;

  @override
  Widget build(BuildContext context) {
    final logoPath = brand.logoPath;
    final image = logoPath == null
        ? Icon(
            Icons.two_wheeler_outlined,
            color: Theme.of(context).colorScheme.primary,
          )
        : logoPath.toLowerCase().endsWith('.svg')
        ? SvgPicture.asset(logoPath, fit: BoxFit.contain)
        : Image.asset(logoPath, fit: BoxFit.contain);
    return Container(
      width: size,
      height: size,
      padding: const EdgeInsets.all(5),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Theme.of(context).dividerColor),
      ),
      child: image,
    );
  }
}
