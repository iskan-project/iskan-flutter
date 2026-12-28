import 'dart:async';

import 'package:flutter/material.dart';
import 'package:google_sign_in_web/web_only.dart' as gis;
import 'package:web/web.dart' as web;

/// Google owns the click handler. The native callback only signals availability.
class GoogleSignInButton extends StatelessWidget {
  final VoidCallback? onPressed;
  final bool isLoading;

  const GoogleSignInButton({
    super.key,
    required this.onPressed,
    this.isLoading = false,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 50,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final width = constraints.maxWidth.clamp(0.0, 400.0).floor();
          if (width == 0) return const SizedBox.shrink();
          return Center(
            child: SizedBox(
              width: width.toDouble(),
              height: 50,
              child: isLoading || onPressed == null
                  ? const _Progress()
                  : _GoogleButton(key: ValueKey(width), width: width),
            ),
          );
        },
      ),
    );
  }
}

class _Progress extends StatelessWidget {
  const _Progress();

  @override
  Widget build(BuildContext context) => const Center(
    child: SizedBox.square(
      dimension: 22,
      child: CircularProgressIndicator(
        strokeWidth: 2.4,
        semanticsLabel: 'جارٍ تحميل زر Google',
      ),
    ),
  );
}

class _GoogleButton extends StatefulWidget {
  const _GoogleButton({required super.key, required this.width});

  final int width;

  @override
  State<_GoogleButton> createState() => _GoogleButtonState();
}

enum _LoadState { loading, ready, failed }

class _GoogleButtonState extends State<_GoogleButton> {
  static const _host = '[id^="sign_in_button_"]';
  static const _sdk = 'https://accounts.google.com/gsi/client';
  Timer? _timer;
  late Widget _button;
  bool _sdkMissing = false;
  _LoadState _state = _LoadState.loading;

  @override
  void initState() {
    super.initState();
    _load();
  }

  void _load() {
    // Keep the same platform view during rebuilds at an unchanged width.
    final compact = widget.width < 220;
    _button = gis.renderButton(
      configuration: gis.GSIButtonConfiguration(
        locale: 'ar',
        type: compact ? gis.GSIButtonType.icon : gis.GSIButtonType.standard,
        theme: gis.GSIButtonTheme.outline,
        size: gis.GSIButtonSize.large,
        minimumWidth: compact ? null : widget.width.toDouble(),
      ),
    );

    // google_sign_in_web 0.12 has no button-ready callback. Check the outer
    // iframe only, never the cross-origin contents or the user's credentials.
    _timer = Timer.periodic(const Duration(milliseconds: 150), (timer) {
      final frame = web.document.querySelector('$_host iframe');
      final rect = frame?.getBoundingClientRect();
      if (rect != null && rect.width > 0 && rect.height > 0) {
        timer.cancel();
        setState(() => _state = _LoadState.ready);
      } else if (timer.tick >= 80) {
        timer.cancel();
        _sdkMissing = web.document.querySelector(_host) == null;
        setState(() => _state = _LoadState.failed);
      }
    });
  }

  void _retry() {
    // A blocked SDK leaves the plugin waiting for its original load callback.
    // Re-request it only if Google never created a platform view.
    if (_sdkMissing) {
      final script =
          web.document.querySelector('script[src="$_sdk"]')
              as web.HTMLScriptElement?;
      if (script != null) {
        script.replaceWith(
          web.HTMLScriptElement()
            ..nonce = script.nonce
            ..async = true
            ..src = _sdk,
        );
      }
    }
    setState(() {
      _state = _LoadState.loading;
      _load();
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_state == _LoadState.failed) {
      return TextButton(
        onPressed: _retry,
        child: const FittedBox(
          fit: BoxFit.scaleDown,
          child: Text('تعذر تحميل زر Google. أعد المحاولة'),
        ),
      );
    }
    return Stack(
      fit: StackFit.expand,
      children: [
        _button,
        if (_state == _LoadState.loading)
          const ColoredBox(color: Colors.white, child: _Progress()),
      ],
    );
  }
}
