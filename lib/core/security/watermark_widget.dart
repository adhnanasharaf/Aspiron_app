import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Dynamic Forensic Anti-Piracy Watermark Engine
/// Repositions every 5 seconds with animated Cartesian coordinates across bounds.
class ForensicWatermarkOverlay extends StatefulWidget {
  final String studentName;
  final String phoneNumber;
  final String batchCode;
  final double opacity;
  final Widget? child; // Optional wrapped child

  const ForensicWatermarkOverlay({
    Key? key,
    required this.studentName,
    required this.phoneNumber,
    required this.batchCode,
    this.opacity = 0.20, // 18% - 22% optimal range
    this.child,
  }) : super(key: key);

  @override
  State<ForensicWatermarkOverlay> createState() => _ForensicWatermarkOverlayState();
}

class _ForensicWatermarkOverlayState extends State<ForensicWatermarkOverlay> {
  Timer? _repositionTimer;
  final Random _random = Random();

  // Normalized alignment coordinates between -0.85 and 0.85 to stay within video frame
  double _alignmentX = 0.0;
  double _alignmentY = 0.0;

  // Secondary subtle anchor coordinate
  double _secondaryX = -0.5;
  double _secondaryY = 0.5;

  @override
  void initState() {
    super.initState();
    _randomizePosition();
    // Reposition watermark coordinates dynamically every 5 seconds
    _repositionTimer = Timer.periodic(const Duration(seconds: 5), (_) {
      if (mounted) {
        setState(() {
          _randomizePosition();
        });
      }
    });
  }

  void _randomizePosition() {
    // Generate new random positions bounded in [-0.8, 0.8]
    _alignmentX = (_random.nextDouble() * 1.6) - 0.8;
    _alignmentY = (_random.nextDouble() * 1.6) - 0.8;

    _secondaryX = (_random.nextDouble() * 1.6) - 0.8;
    _secondaryY = (_random.nextDouble() * 1.6) - 0.8;
  }

  /// Mask phone number for student privacy while retaining forensic proof
  String _maskPhoneNumber(String phone) {
    final clean = phone.replaceAll(RegExp(r'\D'), '');
    if (clean.length < 6) return '98****1234';
    final prefix = clean.substring(0, 2);
    final suffix = clean.substring(clean.length - 4);
    return '$prefix****$suffix';
  }

  @override
  void dispose() {
    _repositionTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final maskedPhone = _maskPhoneNumber(widget.phoneNumber);
    final watermarkText =
        '${widget.studentName} | $maskedPhone | ${widget.batchCode}';

    final watermarkWidget = IgnorePointer(
      child: Stack(
        fit: StackFit.expand,
        children: [
          // 1. Primary Dynamic Wandering Watermark (Every 5s repositioned)
          AnimatedAlign(
            duration: const Duration(milliseconds: 900),
            curve: Curves.easeInOutCubic,
            alignment: Alignment(_alignmentX, _alignmentY),
            child: _buildWatermarkBadge(watermarkText, widget.opacity),
          ),

          // 2. Secondary Inverted Corner Micro-Watermark for extra cam-rip deterrence
          AnimatedAlign(
            duration: const Duration(milliseconds: 900),
            curve: Curves.easeInOutCubic,
            alignment: Alignment(_secondaryX, _secondaryY),
            child: _buildWatermarkBadge(
              'ASPIRON ID: ${widget.batchCode} • $maskedPhone',
              widget.opacity * 0.7,
            ),
          ),
        ],
      ),
    );

    if (widget.child == null) {
      return watermarkWidget;
    }

    return Stack(
      fit: StackFit.passthrough,
      children: [
        widget.child!,
        watermarkWidget,
      ],
    );
  }

  Widget _buildWatermarkBadge(String text, double opacity) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(opacity * 0.4),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        text,
        style: GoogleFonts.robotoMono(
          color: Colors.white.withOpacity(opacity),
          fontSize: 11,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.8,
          shadows: [
            Shadow(
              color: Colors.black.withOpacity(opacity),
              blurRadius: 2,
              offset: const Offset(1, 1),
            ),
          ],
        ),
      ),
    );
  }
}
