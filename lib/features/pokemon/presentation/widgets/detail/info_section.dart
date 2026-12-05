import 'package:flutter/material.dart';
import 'package:pokedex/core/l10n/l10n_context.dart';
import 'package:pokedex/features/pokemon/domain/entities/pokemon_detail.dart';

import 'detail_labels.dart';
import 'detail_section.dart';

/// Ficha de datos: altura, peso, generacion y grupos huevo. Las formas se
/// ven en la tarjeta de evoluciones.
class InfoSection extends StatelessWidget {
  const InfoSection({super.key, required this.detail});

  final PokemonDetail detail;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final height = detail.heightMeters;
    final weight = detail.weightKilograms;
    final generation = detail.generationId;
    final texts = context.texts;
    final labels = DetailLabels.of(context);
    final eggGroups = detail.eggGroups.map(labels.eggGroup).join(', ');

    final rows = [
      (texts.infoHeight, height == null ? '—' : '${context.decimal(height)} m'),
      (
        texts.infoWeight,
        weight == null ? '—' : '${context.decimal(weight)} kg',
      ),
      (
        texts.filterGeneration,
        generation == null ? '—' : DetailLabels.generation(generation),
      ),
      (texts.infoEggGroups, eggGroups.isEmpty ? '—' : eggGroups),
    ];

    return DetailSection(
      title: texts.infoTitle,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (var i = 0; i < rows.length; i++) ...[
            if (i > 0) Divider(height: 1, color: scheme.outlineVariant),
            _InfoRow(label: rows[i].$1, value: rows[i].$2),
          ],
        ],
      ),
    );
  }
}

/// Renglon de dato: etiqueta a la izquierda y valor a la derecha.
class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 44),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: theme.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
