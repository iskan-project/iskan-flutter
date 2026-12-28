import 'package:flutter/material.dart';
import 'package:google_sign_in_web/web_only.dart' as gis;

/// Google owns the web click handler and returns credentials through
/// onCurrentUserChanged. The native callback is used only to signal availability.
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
      child: Center(
        child: isLoading
            ? const SizedBox.square(
                dimension: 22,
                child: CircularProgressIndicator(strokeWidth: 2.4),
              )
            : onPressed == null
            ? const SizedBox.shrink()
            : const _GoogleButton(),
      ),
    );
  }
}

class _GoogleButton extends StatelessWidget {
  const _GoogleButton();

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth.clamp(1.0, 400.0).toDouble();
        return gis.renderButton(
          configuration: gis.GSIButtonConfiguration(
            locale: 'ar',
            theme: gis.GSIButtonTheme.outline,
            size: gis.GSIButtonSize.large,
            minimumWidth: width,
          ),
        );
      },
    );
  }
}
