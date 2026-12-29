import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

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
///
/// The iOS number and phone keypads also get a "Done" bar above them.
class KeyboardDismissOnTap extends StatefulWidget {
  final Widget child;
  const KeyboardDismissOnTap({super.key, required this.child});

  @override
  State<KeyboardDismissOnTap> createState() => _KeyboardDismissOnTapState();
}

class _KeyboardDismissOnTapState extends State<KeyboardDismissOnTap> {
  static const double _barHeight = 44;

  Offset? _downPosition;

  @override
  void initState() {
    super.initState();
    FocusManager.instance.addListener(_onFocusChanged);
  }

  @override
  void dispose() {
    FocusManager.instance.removeListener(_onFocusChanged);
    super.dispose();
  }

  void _onFocusChanged() {
    if (mounted) setState(() {});
  }

  /// Whether the focused field uses a keypad that has no return key.
  bool get _isKeypadFocused {
    final type = FocusManager.instance.primaryFocus?.context
        ?.findAncestorWidgetOfExactType<EditableText>()
        ?.keyboardType;
    return type?.index == TextInputType.number.index ||
        type?.index == TextInputType.phone.index;
  }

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
    final media = MediaQuery.of(context);
    final keyboardHeight = media.viewInsets.bottom;
    final showBar =
        defaultTargetPlatform == TargetPlatform.iOS &&
        keyboardHeight > 0 &&
        _isKeypadFocused;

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
        child: Stack(
          children: [
            // Count the bar as part of the keyboard, so screens and sheets
            // move above it and it never covers the field being typed in.
            MediaQuery(
              data: showBar
                  ? media.copyWith(
                      viewInsets: media.viewInsets.copyWith(
                        bottom: keyboardHeight + _barHeight,
                      ),
                    )
                  : media,
              child: widget.child,
            ),
            if (showBar)
              Positioned(
                left: 0,
                right: 0,
                bottom: keyboardHeight,
                height: _barHeight,
                // Keeps a tap on the bar from counting as "outside the field"
                child: TextFieldTapRegion(
                  child: Material(
                    color: const Color(0xFFF1F1F4),
                    child: Align(
                      alignment: Alignment.centerRight,
                      child: TextButton(
                        onPressed: () =>
                            FocusManager.instance.primaryFocus?.unfocus(),
                        child: Text(
                          'Done'.tr,
                          style: const TextStyle(
                            color: Color(0xFF007AFF),
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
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
