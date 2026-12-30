import 'dart:async';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:zemyora_doctor/config/app_config.dart';

import 'extensions.dart';

Widget buildCachedNetworkImage(
  String? url, {
  double? height,
  BoxFit fit = BoxFit.cover,
  BoxFit? placeholderFit,
  double? width,
  EdgeInsets placeholderPadding = EdgeInsets.zero,
}) {
  placeholderFit ??= fit;
  return CachedNetworkImage(
    imageUrl: url ?? "",
    height: height,
    width: width,
    fit: fit,
    placeholder: (context, url) => Padding(
      padding: placeholderPadding,
      child: const SizedBox(),
    ),
    errorWidget: (
      context,
      url,
      error,
    ) =>
        Padding(
      padding: placeholderPadding,
      child: Image.asset('lock_image.png'.asAssetImg()),
    ),
  );
}

double rssiTosignalStrength([double rssi = 0.0]) {
  double minRssi = -100;
  double maxRssi = 0;
  double minSignalStrength = 0;
  double maxSignalStrength = 1;

  double signalStrength = ((rssi - minRssi) *
          (maxSignalStrength - minSignalStrength) /
          (maxRssi - minRssi)) +
      minSignalStrength;

  return signalStrength;
}

OverlayEntry? _activeToastEntry;
Timer? _activeToastTimer;

void showToast(
  String msg, {
  bool isError = false,
  ToastGravity? gravity,
  Color? backgroundColor,
  Color? textColor,
  double? fontSize,
  Duration duration = const Duration(seconds: 1),
}) {
  final trimmed = msg.trim();
  if (trimmed.isEmpty) return;

  final overlay = AppConfig.navKey.currentState?.overlay;
  if (overlay == null) {
    Fluttertoast.showToast(
      msg: trimmed,
      toastLength: Toast.LENGTH_SHORT,
      gravity: gravity ?? ToastGravity.BOTTOM,
      backgroundColor: backgroundColor ??
          (isError ? const Color(0xFF8C2B2B) : const Color(0xFF284636)),
      textColor: textColor ?? Colors.white,
      fontSize: fontSize ?? 13.5,
    );
    return;
  }

  _activeToastTimer?.cancel();
  _activeToastEntry?.remove();
  _activeToastEntry = null;

  late final OverlayEntry entry;
  entry = OverlayEntry(
    builder: (context) => _PremiumToastBanner(
      message: trimmed,
      isError: isError,
      backgroundColor: backgroundColor,
      textColor: textColor,
      fontSize: fontSize,
      onDismiss: () {
        if (_activeToastEntry == entry) {
          _activeToastTimer?.cancel();
          entry.remove();
          _activeToastEntry = null;
        }
      },
    ),
  );

  _activeToastEntry = entry;
  overlay.insert(entry);

  _activeToastTimer = Timer(duration, () {
    if (_activeToastEntry == entry) {
      entry.remove();
      _activeToastEntry = null;
    }
  });
}

class _PremiumToastBanner extends StatefulWidget {
  final String message;
  final bool isError;
  final Color? backgroundColor;
  final Color? textColor;
  final double? fontSize;
  final VoidCallback onDismiss;

  const _PremiumToastBanner({
    required this.message,
    required this.isError,
    this.backgroundColor,
    this.textColor,
    this.fontSize,
    required this.onDismiss,
  });

  @override
  State<_PremiumToastBanner> createState() => _PremiumToastBannerState();
}

class _PremiumToastBannerState extends State<_PremiumToastBanner>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<Offset> _slideAnimation;
  late final Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 280),
    );
    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.35),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic));
    _fadeAnimation = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOut,
    );
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bgColor = widget.backgroundColor ??
        (widget.isError ? const Color(0xFF7D2626) : const Color(0xFF223C2E));
    final badgeColor = widget.isError
        ? const Color(0xFFA63F39)
        : const Color(0xFF395D49);
    final borderColor = widget.isError
        ? const Color(0xFFD98880).withValues(alpha: 0.35)
        : const Color(0xFFB58E4E).withValues(alpha: 0.45);

    return Positioned(
      bottom: MediaQuery.of(context).viewInsets.bottom +
          MediaQuery.of(context).padding.bottom +
          18,
      left: 18,
      right: 18,
      child: Material(
        color: Colors.transparent,
        child: SlideTransition(
          position: _slideAnimation,
          child: FadeTransition(
            opacity: _fadeAnimation,
            child: GestureDetector(
              onTap: widget.onDismiss,
              onVerticalDragEnd: (_) => widget.onDismiss(),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  color: bgColor,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: borderColor, width: 1),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.18),
                      blurRadius: 18,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Container(
                      width: 30,
                      height: 30,
                      decoration: BoxDecoration(
                        color: badgeColor,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        widget.isError
                            ? Icons.error_outline_rounded
                            : Icons.check_rounded,
                        color: Colors.white,
                        size: 17,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        widget.message,
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: widget.textColor ?? Colors.white,
                          fontSize: widget.fontSize ?? 13.5,
                          fontWeight: FontWeight.w600,
                          height: 1.3,
                          letterSpacing: -0.1,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

printApiResponse(object, {String? head = "Head"}) {
  String coloredHead = '\x1B[32m $head \x1B[0m \x1B[31m ->>>> \x1B[0m';
  if (kDebugMode) {
    debugPrint("$coloredHead"
        "${'\x1B[32m $object \x1B[0m'}");
  }
}
