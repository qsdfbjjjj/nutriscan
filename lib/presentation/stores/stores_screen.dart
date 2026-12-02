import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

import '../../core/l10n/app_strings.dart';
import '../../core/widgets/state_views.dart';
import '../../domain/entities/store.dart';
import 'stores_cubit.dart';

/// Неделя 9: Google Maps + геопозиция.
/// Где проверить продукт перед покупкой — продуктовые магазины рядом.
class StoresScreen extends StatelessWidget {
  const StoresScreen({super.key});

  /// Google Maps есть только на Android, iOS и в вебе.
  static bool get mapsSupported =>
      kIsWeb ||
      defaultTargetPlatform == TargetPlatform.android ||
      defaultTargetPlatform == TargetPlatform.iOS;

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    return Scaffold(
      appBar: AppBar(
        title: Text(s.storesNearby),
        actions: [
          IconButton(
            tooltip: s.retry,
            icon: const Icon(Icons.my_location),
            onPressed: () => context.read<StoresCubit>().load(),
          ),
        ],
      ),
      body: BlocBuilder<StoresCubit, StoresState>(
        builder: (context, state) {
          if (state.status == StoresStatus.loading) return const LoadingView();

          final banner = state.locationError == null
              ? null
              : _LocationBanner(code: state.locationError!);

          final list = switch (state.status) {
            StoresStatus.failure => MessageView(
                icon: Icons.wifi_off,
                message: s.failure(state.error ?? ''),
                actionLabel: s.retry,
                onAction: () => context.read<StoresCubit>().load(),
              ),
            StoresStatus.empty => MessageView(icon: Icons.store_outlined, message: s.noStores),
            _ => _StoresList(stores: state.stores),
          };

          return LayoutBuilder(builder: (context, constraints) {
            final wide = constraints.maxWidth >= 640;
            final map = mapsSupported
                ? _StoresMap(state: state)
                : Center(child: Text(s.mapUnsupported, textAlign: TextAlign.center));
            final content = wide
                ? Row(children: [
                    Expanded(flex: 3, child: map),
                    const VerticalDivider(width: 1),
                    Expanded(flex: 2, child: list),
                  ])
                : Column(children: [
                    Expanded(flex: 3, child: map),
                    const Divider(height: 1),
                    Expanded(flex: 2, child: list),
                  ]);
            return Column(children: [if (banner != null) banner, Expanded(child: content)]);
          });
        },
      ),
    );
  }
}

class _StoresMap extends StatelessWidget {
  const _StoresMap({required this.state});

  final StoresState state;

  @override
  Widget build(BuildContext context) {
    final center = LatLng(state.center.latitude, state.center.longitude);
    return GoogleMap(
      // Ключ по центру — при смене позиции карта пересоздаётся с новой камерой.
      key: ValueKey(state.center),
      initialCameraPosition: CameraPosition(target: center, zoom: 14.5),
      myLocationEnabled: !state.usingDefaultLocation,
      myLocationButtonEnabled: !state.usingDefaultLocation,
      markers: {
        for (final store in state.stores)
          Marker(
            markerId: MarkerId(store.id),
            position: LatLng(store.latitude, store.longitude),
            infoWindow: InfoWindow(
              title: store.name,
              snippet: _distance(store.distanceMeters),
            ),
          ),
      },
    );
  }
}

class _StoresList extends StatelessWidget {
  const _StoresList({required this.stores});

  final List<Store> stores;

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      itemCount: stores.length,
      itemBuilder: (context, i) {
        final store = stores[i];
        return ListTile(
          leading: const Icon(Icons.storefront_outlined),
          title: Text(store.name),
          subtitle: Text(store.type ?? ''),
          trailing: Text(_distance(store.distanceMeters)),
        );
      },
    );
  }
}

class _LocationBanner extends StatelessWidget {
  const _LocationBanner({required this.code});

  final String code;

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    final theme = Theme.of(context);
    return MaterialBanner(
      backgroundColor: theme.colorScheme.secondaryContainer,
      leading: const Icon(Icons.location_off_outlined),
      content: Text(s.locationError(code)),
      actions: [
        if (code == 'deniedForever')
          TextButton(
            onPressed: () => context.read<StoresCubit>().openSettings(),
            child: Text(s.openSettings),
          ),
        TextButton(
          onPressed: () => context.read<StoresCubit>().load(),
          child: Text(s.retry),
        ),
      ],
    );
  }
}

String _distance(double? meters) {
  if (meters == null) return '';
  return meters < 1000 ? '${meters.round()} м' : '${(meters / 1000).toStringAsFixed(1)} км';
}
