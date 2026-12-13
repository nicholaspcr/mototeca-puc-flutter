import 'dart:async';

import 'package:flutter/material.dart';

import '../app/flavor.dart';
import '../theme.dart';

/// On only when built with `--dart-define=MOTOTECA_ADS=sim`.
const adsSimulated = String.fromEnvironment('MOTOTECA_ADS') == 'sim';

/// Stand-in for the AdMob anchored banner from the monetization proposal. It
/// follows the same rules (rider app only, nothing until it loads, a new ad
/// every minute) but draws its own creatives, so it also runs on the web,
/// where the AdMob SDK does not.
class AdBanner extends StatefulWidget {
  const AdBanner({
    super.key,
    this.enabled = adsSimulated,
    this.loadDelay = const Duration(milliseconds: 800),
  });

  final bool enabled;

  /// A real ad arrives some time after the screen; until then no space is
  /// taken, and if it never arrives the screen keeps its full height.
  final Duration loadDelay;

  static const height = 60.0;
  static const refresh = Duration(seconds: 60);

  @override
  State<AdBanner> createState() => _AdBannerState();
}

class _AdBannerState extends State<AdBanner> {
  static const _creatives = [
    ('Capacetes e jaquetas', 'Equipamento para pilotar'),
    ('Seguro para sua moto', 'Cotação em poucos minutos'),
    ('Pneus com instalação', 'A medida certa da sua moto'),
  ];

  final _timers = <Timer>[];
  var _loaded = false;
  var _index = 0;

  @override
  void initState() {
    super.initState();
    if (!widget.enabled) return;
    _timers.add(Timer(widget.loadDelay, () => setState(() => _loaded = true)));
    _timers.add(
      Timer.periodic(
        AdBanner.refresh,
        (_) => setState(() => _index = (_index + 1) % _creatives.length),
      ),
    );
  }

  @override
  void dispose() {
    for (final timer in _timers) {
      timer.cancel();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.enabled || !_loaded || !AppFlavorScope.of(context).isRider) {
      return const SizedBox.shrink();
    }
    final (title, subtitle) = _creatives[_index];
    return Semantics(
      container: true,
      label: 'Anúncio',
      child: DecoratedBox(
        decoration: const BoxDecoration(
          color: Colors.white,
          border: Border(top: BorderSide(color: MtColors.slate200)),
        ),
        child: SafeArea(
          top: false,
          child: SizedBox(
            height: AdBanner.height,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Row(
                children: [
                  const _AdLabel(),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _AdText(title: title, subtitle: subtitle),
                  ),
                  OutlinedButton(
                    // The app theme stretches buttons to full width.
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(64, 36),
                      foregroundColor: MtColors.petrol,
                      side: const BorderSide(color: MtColors.petrol),
                      shape: const StadiumBorder(),
                    ),
                    onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text(
                          'Anúncio simulado: nenhum link é aberto.',
                        ),
                      ),
                    ),
                    child: const Text('Abrir'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _AdLabel extends StatelessWidget {
  const _AdLabel();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: MtColors.rust,
        borderRadius: BorderRadius.circular(4),
      ),
      child: const Text(
        'Anúncio',
        style: TextStyle(
          color: Colors.white,
          fontSize: 10,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class _AdText extends StatelessWidget {
  const _AdText({required this.title, required this.subtitle});

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: MtColors.graphite,
          ),
        ),
        Text(
          '$subtitle · simulado',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontSize: 11, color: MtColors.slate500),
        ),
      ],
    );
  }
}
