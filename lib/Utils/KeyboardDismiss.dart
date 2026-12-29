import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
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

/// Tapping outside a text field closes the keyboard.
///
/// The [GestureDetector] covers empty areas. On iOS, a tap on anything else
/// (a card, a button, a list item) closes it too, because there is no system
/// back button and the number / phone keypads have no return key. Scrolling
/// does not close it.
class KeyboardDismissOnTap extends StatefulWidget {
  final Widget child;
  const KeyboardDismissOnTap({super.key, required this.child});

  @override
  State<KeyboardDismissOnTap> createState() => _KeyboardDismissOnTapState();
}

class _KeyboardDismissOnTapState extends State<KeyboardDismissOnTap> {
  Offset? _downPosition;

  void _onDownOutside(EditableTextTapOutsideIntent intent) {
    _downPosition = intent.pointerDownEvent.position;
  }

  void _onUpOutside(EditableTextTapUpOutsideIntent intent) {
    final down = _downPosition;
    _downPosition = null;
    if (down == null || defaultTargetPlatform != TargetPlatform.iOS) return;

    // A finger that moved was scrolling, not tapping
    if ((intent.pointerUpEvent.position - down).distance < kTouchSlop) {
      intent.focusNode.unfocus();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Actions(
      actions: <Type, Action<Intent>>{
        EditableTextTapOutsideIntent:
            CallbackAction<EditableTextTapOutsideIntent>(
              onInvoke: _onDownOutside,
            ),
        EditableTextTapUpOutsideIntent:
            CallbackAction<EditableTextTapUpOutsideIntent>(
              onInvoke: _onUpOutside,
            ),
      },
      child: GestureDetector(
        behavior: HitTestBehavior.translucent,
        onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
        child: widget.child,
      ),
    );
  }
}
