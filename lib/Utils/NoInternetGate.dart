import 'dart:async';
import 'dart:io';
import 'dart:math';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:get/get.dart';
import 'package:mommilk_user/theme/app_theme.dart';

/// Global internet listener. Wraps the whole app and covers it with
/// [NoInternetScreen] while there is no connection. The app stays mounted
/// underneath, so the user returns to exactly where they were.
class NoInternetGate extends StatefulWidget {
  final Widget child;

  
  final Future<bool> Function()? probe;
  final Stream<Object?>? changes;

  const NoInternetGate({
    super.key,
    required this.child,
    this.probe,
    this.changes,
  });

  @override
  State<NoInternetGate> createState() => _NoInternetGateState();
}

class _NoInternetGateState extends State<NoInternetGate>
    with WidgetsBindingObserver {
  bool _offline = false;
  StreamSubscription<Object?>? _subscription;
  Timer? _timer;
  Future<void>? _running;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    // Fires as soon as Wi-Fi / mobile data is switched on or off.
    _subscription = (widget.changes ?? Connectivity().onConnectivityChanged)
        .listen((_) => _check(), onError: (_) {});
    _check();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _subscription?.cancel();
    _timer?.cancel();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _check();
    } else if (state == AppLifecycleState.paused) {
      _timer?.cancel(); // no polling in the background
    }
  }

  /// Only one check runs at a time; callers share the one in progress.
  Future<void> _check() =>
      _running ??= _runCheck().whenComplete(() => _running = null);

  Future<void> _runCheck() async {
    _timer?.cancel();
    final probe = widget.probe ?? _hasInternet;
    var online = await probe();
    // One slow request must not throw up the screen, so confirm a failure.
    if (!online && !_offline) {
      await Future.delayed(const Duration(seconds: 1));
      online = await probe();
    }
    if (!mounted) return;
    if (online == _offline) {
      if (!online) FocusManager.instance.primaryFocus?.unfocus();
      setState(() => _offline = !online);
    }
    // Wi-Fi can stay connected while the internet drops, which raises no
    // event, so keep checking. Faster while offline to recover quickly.
    final state = WidgetsBinding.instance.lifecycleState;
    if (state != AppLifecycleState.paused) {
      _timer = Timer(Duration(seconds: _offline ? 3 : 10), _check);
    }
  }

  /// Being on a network is not the same as having internet, so try to
  /// actually reach a server.
  static Future<bool> _hasInternet() async {
    try {
      final network = await Connectivity().checkConnectivity();
      if (network.every((n) => n == ConnectivityResult.none)) return false;
    } catch (_) {
      // Plugin unavailable: rely on the reachability test below.
    }
    final result = Completer<bool>();
    var failed = 0;
    const hosts = ['google.com', 'cloudflare.com'];
    for (final host in hosts) {
      Socket.connect(host, 443, timeout: const Duration(seconds: 5)).then(
        (socket) {
          socket.destroy();
          if (!result.isCompleted) result.complete(true);
        },
        onError: (_) {
          if (++failed == hosts.length && !result.isCompleted) {
            result.complete(false);
          }
        },
      );
    }
    return result.future;
  }

  Future<void> _retry() async {
    // Short minimum wait so the button visibly does something.
    await Future.wait([
      _check(),
      Future.delayed(const Duration(milliseconds: 900)),
    ]);
    if (mounted && _offline) {
      Fluttertoast.showToast(msg: 'Still no connection'.tr);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        ExcludeFocus(excluding: _offline, child: widget.child),
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 450),
          switchInCurve: Curves.easeOut,
          switchOutCurve: Curves.easeIn,
          child: _offline
              ? BlockSemantics(child: NoInternetScreen(onRetry: _retry))
              : const SizedBox.shrink(),
        ),
      ],
    );
  }
}

/// Animated "no internet" page: signal ripples around a floating Wi-Fi icon.
class NoInternetScreen extends StatefulWidget {
  final Future<void> Function() onRetry;

  const NoInternetScreen({super.key, required this.onRetry});

  @override
  State<NoInternetScreen> createState() => _NoInternetScreenState();
}

class _NoInternetScreenState extends State<NoInternetScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _loop = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2400),
  )..repeat();
  bool _retrying = false;

  @override
  void dispose() {
    _loop.dispose();
    super.dispose();
  }

  Future<void> _onRetry() async {
    setState(() => _retrying = true);
    await widget.onRetry();
    if (mounted) setState(() => _retrying = false);
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      child: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFFFEDEE), Colors.white],
          ),
        ),
        child: SafeArea(
          child: LayoutBuilder(
            builder: (context, box) {
              // Fits small phones, tablets and landscape.
              final art = min(box.maxWidth, box.maxHeight) * 0.62;
              // Scrolls if a short screen or large font needs more room.
              return SingleChildScrollView(
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: box.maxHeight),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 420),
                      child: Padding(
                        padding: const EdgeInsets.all(28),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            _artwork(min(art, 280)),
                            const SizedBox(height: 24),
                            Text(
                              'No internet connection'.tr,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 22.sp,
                                fontWeight: FontWeight.w800,
                                color: const Color(0xFF231B1D),
                              ),
                            ),
                            const SizedBox(height: 10),
                            Text(
                              'Please check your Wi-Fi or mobile data. We will reconnect you automatically.'
                                  .tr,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 13.sp,
                                height: 1.5,
                                color: AppTheme.textSecondaryColor,
                              ),
                            ),
                            const SizedBox(height: 28),
                            _retryButton(),
                            const SizedBox(height: 20),
                            _waiting(),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _artwork(double size) => SizedBox(
    width: size,
    height: size,
    child: AnimatedBuilder(
      animation: _loop,
      builder: (_, __) {
        final wave = sin(_loop.value * 2 * pi);
        return Stack(
          alignment: Alignment.center,
          children: [
            // Three ripples, a third of a cycle apart.
            for (var i = 0; i < 3; i++)
              _ripple(size, (_loop.value + i / 3) % 1),
            Transform.translate(
              offset: Offset(0, wave * size * 0.035),
              child: Container(
                width: size * 0.46,
                height: size * 0.46,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: AppTheme.roundButtonGradient,
                  boxShadow: [
                    BoxShadow(
                      color: AppTheme.primaryColor.withValues(alpha: 0.35),
                      blurRadius: 24,
                      offset: const Offset(0, 12),
                    ),
                  ],
                ),
                child: Icon(
                  Icons.wifi_off_rounded,
                  size: size * 0.23,
                  color: Colors.white,
                ),
              ),
            ),
          ],
        );
      },
    ),
  );

  Widget _ripple(double size, double t) => Container(
    width: size * (0.46 + 0.54 * t),
    height: size * (0.46 + 0.54 * t),
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      color: AppTheme.primaryColor.withValues(alpha: 0.14 * (1 - t)),
      border: Border.all(
        color: AppTheme.primaryColor.withValues(alpha: 0.35 * (1 - t)),
      ),
    ),
  );

  Widget _retryButton() => SizedBox(
    width: double.infinity,
    child: ElevatedButton(
      onPressed: _retrying ? null : _onRetry,
      style: ElevatedButton.styleFrom(
        backgroundColor: AppTheme.primaryColor,
        foregroundColor: Colors.white,
        disabledBackgroundColor: AppTheme.primaryColor.withValues(alpha: 0.6),
        padding: const EdgeInsets.symmetric(vertical: 14),
        shape: const StadiumBorder(),
      ),
      child: _retrying
          ? const SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: Colors.white,
              ),
            )
          : Text(
              'Retry'.tr,
              style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.w700),
            ),
    ),
  );

  // Blinking dots showing that reconnection is being watched for.
  Widget _waiting() => AnimatedBuilder(
    animation: _loop,
    builder: (_, __) => Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        for (var i = 0; i < 3; i++)
          Container(
            width: 7,
            height: 7,
            margin: const EdgeInsets.symmetric(horizontal: 3),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppTheme.primaryColor.withValues(
                alpha: 0.25 + 0.75 * max(0, sin((_loop.value * 2 - i / 6) * pi)),
              ),
            ),
          ),
      ],
    ),
  );
}
