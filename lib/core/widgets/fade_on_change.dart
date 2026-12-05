import 'package:flutter/material.dart';

/// Fundido de cambio: cada vez que cambia [value], [child] aparece con un
/// fundido corto y sube unos pixeles.
///
/// No cambia la key de [child]: el contenido no se reconstruye desde cero,
/// asi una pestaña o una lista conservan su scroll y su estado. Si el
/// sistema pide menos animaciones, cambia sin moverse.
class FadeOnChange extends StatefulWidget {
  const FadeOnChange({
    super.key,
    required this.value,
    required this.child,
    this.duration = const Duration(milliseconds: 220),
  });

  /// Lo que dispara el fundido al cambiar (la pestaña, la vista...).
  final Object value;
  final Widget child;
  final Duration duration;

  @override
  State<FadeOnChange> createState() => _FadeOnChangeState();
}

class _FadeOnChangeState extends State<FadeOnChange>
    with SingleTickerProviderStateMixin {
  // Empieza en 1: la primera vez se ve sin animar.
  late final _controller = AnimationController(
    vsync: this,
    duration: widget.duration,
    value: 1,
  );

  late final _curve = CurvedAnimation(
    parent: _controller,
    curve: Curves.easeOutCubic,
  );

  late final _offset = Tween<Offset>(
    begin: const Offset(0, 0.015),
    end: Offset.zero,
  ).animate(_curve);

  @override
  void didUpdateWidget(FadeOnChange oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.value != oldWidget.value &&
        !MediaQuery.disableAnimationsOf(context)) {
      _controller.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _curve.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _curve,
      child: SlideTransition(position: _offset, child: widget.child),
    );
  }
}
