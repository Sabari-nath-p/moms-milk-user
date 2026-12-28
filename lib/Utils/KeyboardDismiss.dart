import 'package:flutter/material.dart';

/// Closes the keyboard whenever a screen / sheet / dialog is opened or closed.
/// Fixes the iOS case where the keyboard stays open on the next screen, or
/// pops up again when coming back.
class KeyboardDismissObserver extends NavigatorObserver {
  void _dismiss() => FocusManager.instance.primaryFocus?.unfocus();

  @override
  void didPush(Route route, Route? previousRoute) => _dismiss();

  @override
  void didPop(Route route, Route? previousRoute) => _dismiss();

  @override
  void didReplace({Route? newRoute, Route? oldRoute}) => _dismiss();
}

/// Tapping any empty area of any screen closes the keyboard.
class KeyboardDismissOnTap extends StatelessWidget {
  final Widget child;
  const KeyboardDismissOnTap({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.translucent,
      onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
      child: child,
    );
  }
}
