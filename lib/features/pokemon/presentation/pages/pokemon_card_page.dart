import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pokedex/core/l10n/l10n_context.dart';
import 'package:pokedex/features/pokemon/domain/entities/pokemon_detail.dart';
import 'package:share_plus/share_plus.dart';

import '../providers/pokemon_full_detail_provider.dart';
import '../widgets/pokemon_list_tile.dart';
import '../widgets/pokemon_share_card.dart';

/// Mesa de la tarjeta: muestra la Pokémon Card y la comparte como imagen.
///
/// La tarjeta se ve en pantalla antes de compartir, así la imagen del
/// Pokémon ya está cargada cuando se toma la foto. Observa el detalle
/// guardado en Drift: si la descarga termina con la página abierta, la
/// tarjeta se completa sola.
class PokemonCardPage extends ConsumerStatefulWidget {
  const PokemonCardPage({super.key, required this.pokemonId});

  final int pokemonId;

  /// Resolución de la foto: 3 píxeles por punto, 1080 x 1512 px.
  static const double capturePixelRatio = 3;

  @override
  ConsumerState<PokemonCardPage> createState() => _PokemonCardPageState();
}

class _PokemonCardPageState extends ConsumerState<PokemonCardPage> {
  /// Marco de la foto: el RepaintBoundary que rodea a la tarjeta.
  final _cardKey = GlobalKey();
  var _sharing = false;

  /// Cámara: dibuja la tarjeta en un PNG. El RepaintBoundary va dentro del
  /// FittedBox, así la foto sale siempre a tamaño completo aunque en
  /// pantalla se vea reducida.
  Future<Uint8List> _capturePng() async {
    // Espera a que termine el cuadro en curso para no fotografiar a medias.
    await WidgetsBinding.instance.endOfFrame;
    final boundary =
        _cardKey.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    final image = await boundary.toImage(
      pixelRatio: PokemonCardPage.capturePixelRatio,
    );
    try {
      final data = await image.toByteData(format: ui.ImageByteFormat.png);
      return data!.buffer.asUint8List();
    } finally {
      image.dispose();
    }
  }

  /// Envío: toma la foto y abre la hoja de compartir del sistema.
  Future<void> _share(BuildContext buttonContext, PokemonDetail detail) async {
    final pokemon = detail.pokemon;
    // En iPad la hoja de compartir sale como globo junto al botón.
    final box = buttonContext.findRenderObject() as RenderBox?;
    final origin = box == null
        ? null
        : box.localToGlobal(Offset.zero) & box.size;

    setState(() => _sharing = true);
    try {
      final bytes = await _capturePng();
      final fileName =
          'pokemon-${pokemon.nationalDexNumber}-${pokemon.name}.png';
      await SharePlus.instance.share(
        ShareParams(
          files: [XFile.fromData(bytes, mimeType: 'image/png')],
          fileNameOverrides: [fileName],
          text: '${pokemon.displayName} ${pokemon.dexLabel}',
          sharePositionOrigin: origin,
        ),
      );
    } catch (error) {
      debugPrint('[Card] No se pudo compartir: $error');
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(context.texts.cardShareError)));
    } finally {
      if (mounted) setState(() => _sharing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final detail = ref.watch(fullDetailProvider(widget.pokemonId)).value;
    // Sin estadísticas guardadas la tarjeta saldría vacía: se espera.
    final ready = detail != null && detail.stats.isNotEmpty;
    final name = detail?.pokemon.displayName;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          name == null
              ? context.texts.cardTitle
              : context.texts.cardTitleOf(name),
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 8, 24, 16),
                child: Center(
                  child: ready
                      // Se reduce si la pantalla es chica; nunca se agranda.
                      ? FittedBox(
                          fit: BoxFit.scaleDown,
                          child: RepaintBoundary(
                            key: _cardKey,
                            child: PokemonShareCard(detail: detail),
                          ),
                        )
                      : const CircularProgressIndicator(),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 16),
              child: Builder(
                builder: (buttonContext) => FilledButton.icon(
                  style: FilledButton.styleFrom(
                    minimumSize: const Size.fromHeight(52),
                  ),
                  onPressed: !ready || _sharing
                      ? null
                      : () => _share(buttonContext, detail),
                  icon: _sharing
                      ? const SizedBox.square(
                          dimension: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.share_rounded),
                  label: Text(
                    _sharing
                        ? context.texts.cardPreparing
                        : context.texts.cardShare,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
