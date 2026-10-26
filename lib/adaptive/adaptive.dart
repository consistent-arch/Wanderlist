import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

/// True when the app should use iOS-style components.
bool get isCupertino =>
    defaultTargetPlatform == .iOS ||
    defaultTargetPlatform == .macOS;

/// Shows a bottom sheet in the platform's own style: a Cupertino modal popup
/// on iOS, a Material 3 modal bottom sheet elsewhere.
Future<T?> showAdaptiveSheet<T>({
  required BuildContext context,
  required WidgetBuilder builder,
}) {
  if (isCupertino) {
    return showCupertinoModalPopup<T>(
      context: context,
      barrierDismissible: true,
      builder: (context) => _CupertinoSheet(child: builder(context)),
    );
  }
  return showModalBottomSheet<T>(
    context: context,
    showDragHandle: true,
    useSafeArea: true,
    builder: builder,
  );
}

/// iOS-style sheet surface: rounded top corners, grabber, system background.
class _CupertinoSheet extends StatelessWidget {
  const _CupertinoSheet({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return CupertinoPopupSurface(
      isSurfacePainted: false,
      child: Container(
        decoration: BoxDecoration(
          color: CupertinoColors.systemBackground.resolveFrom(context),
          borderRadius: const .vertical(top: .circular(14)),
        ),
        child: SafeArea(
          top: false,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(height: 6),
              Container(
                width: 36,
                height: 5,
                decoration: BoxDecoration(
                  color: CupertinoColors.systemGrey3.resolveFrom(context),
                  borderRadius: .circular(2.5),
                ),
              ),
              const SizedBox(height: 16),
              Material(type: .transparency, child: child),
            ],
          ),
        ),
      ),
    );
  }
}

/// App bar: large-title-less Cupertino navigation bar on iOS, Material AppBar
/// elsewhere. Use as `Scaffold.appBar`.
class AdaptiveAppBar extends StatelessWidget implements PreferredSizeWidget {
  const AdaptiveAppBar({super.key, required this.title});

  final String title;

  @override
  Size get preferredSize => isCupertino
      ? const .fromHeight(kMinInteractiveDimensionCupertino)
      : const .fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    if (isCupertino) {
      return CupertinoNavigationBar(middle: Text(title));
    }
    return AppBar(title: Text(title));
  }
}

/// Primary action button: filled iOS button on iOS, Material FilledButton
/// elsewhere.
class AdaptiveFilledButton extends StatelessWidget {
  const AdaptiveFilledButton({
    super.key,
    required this.onPressed,
    required this.label,
    this.icon
  });

  final VoidCallback onPressed;
  final String label;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    if (isCupertino) {
      return CupertinoButton.filled(
        onPressed: onPressed,
        padding: const .symmetric(vertical: 14),
        child: Text(label),
      );
    }
    return FilledButton.icon(
      icon: icon == null ? null : Icon(icon),
      label: Text(label),
      onPressed: onPressed,
    );
  }
}

/// Secondary action button: tinted iOS button on iOS, OutlinedButton elsewhere.
class AdaptiveSecondaryButton extends StatelessWidget {
  const AdaptiveSecondaryButton({
    super.key,
    required this.onPressed,
    required this.label,
  });

  final VoidCallback onPressed;
  final String label;

  @override
  Widget build(BuildContext context) {
    if (isCupertino) {
      return CupertinoButton.tinted(
        onPressed: onPressed,
        padding: const EdgeInsets.symmetric(vertical: 14),
        child: Text(label),
      );
    }
    return OutlinedButton(onPressed: onPressed, child: Text(label));
  }
}

/// Confirmation toast: SnackBar on Android, a brief Cupertino alert on iOS
/// (iOS has no snackbar).
void showAdaptiveMessage(BuildContext context, String message) {
  if (isCupertino) {
    showCupertinoDialog<void>(
      context: context,
      barrierDismissible: true,
      builder: (context) {
        Future.delayed(const Duration(milliseconds: 1200), () {
          if (context.mounted) Navigator.of(context).maybePop();
        });
        return CupertinoAlertDialog(content: Text(message));
      },
    );
    return;
  }
  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
}
