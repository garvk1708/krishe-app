import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:krishe_mrv_courier/core/theme/app_theme.dart';
import 'package:krishe_mrv_courier/features/courier/domain/models/courier_visual_state.dart';

/// Animated icon + label for each of the four courier visual states.
class CourierStateDisplay extends StatelessWidget {
  const CourierStateDisplay({
    super.key,
    required this.state,
    this.syncProgress,
    this.subtitle,
    this.bufferedCount = 0,
  });

  final CourierVisualState state;
  final double? syncProgress;
  final String? subtitle;
  final int bufferedCount;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        SizedBox(
          width: 160,
          height: 160,
          child: _StateIcon(
            state: state,
            syncProgress: syncProgress,
          ),
        ),
        const SizedBox(height: 32),
        Text(
          _title,
          style: Theme.of(context).textTheme.headlineMedium,
          textAlign: TextAlign.center,
        ),
        if (subtitle != null) ...[
          const SizedBox(height: 12),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 32),
            child: Text(
              subtitle!,
              style: Theme.of(context).textTheme.bodyMedium,
              textAlign: TextAlign.center,
            ),
          ),
        ],
      ],
    );
  }

  String get _title => switch (state) {
        CourierVisualState.scanning => 'Scanning',
        CourierVisualState.syncing => 'Syncing',
        CourierVisualState.buffered => 'Buffered',
        CourierVisualState.uploading => 'Uploading',
      };
}

class _StateIcon extends StatefulWidget {
  const _StateIcon({
    required this.state,
    this.syncProgress,
  });

  final CourierVisualState state;
  final double? syncProgress;

  @override
  State<_StateIcon> createState() => _StateIconState();
}

class _StateIconState extends State<_StateIcon>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return switch (widget.state) {
      CourierVisualState.scanning => AnimatedBuilder(
          animation: _controller,
          builder: (context, child) {
            return CustomPaint(
              painter: _RadarPainter(sweepAngle: _controller.value * 2 * math.pi),
              child: const Center(
                child: Icon(
                  Icons.radar,
                  size: 48,
                  color: AppColors.neonCyan,
                ),
              ),
            );
          },
        ),
      CourierVisualState.syncing => Stack(
          alignment: Alignment.center,
          children: [
            SizedBox(
              width: 120,
              height: 120,
              child: CircularProgressIndicator(
                value: widget.syncProgress,
                strokeWidth: 6,
                backgroundColor: AppColors.surfaceElevated,
                valueColor:
                    const AlwaysStoppedAnimation<Color>(AppColors.neonCyan),
              ),
            ),
            Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  widget.syncProgress != null ? Icons.downloading : Icons.sync,
                  size: 32,
                  color: AppColors.neonCyan.withValues(alpha: 0.9),
                ),
                if (widget.syncProgress != null) ...[
                  const SizedBox(height: 4),
                  Text(
                    '${(widget.syncProgress! * 100).toStringAsFixed(0)}%',
                    style: const TextStyle(
                      color: AppColors.neonCyan,
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      fontFeatures: [FontFeature.tabularFigures()],
                    ),
                  ),
                ],
              ],
            ),
          ],
        ),
      CourierVisualState.buffered => Container(
          width: 120,
          height: 120,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: AppColors.electricGreen.withValues(alpha: 0.12),
            border: Border.all(
              color: AppColors.electricGreen.withValues(alpha: 0.6),
              width: 2,
            ),
            boxShadow: [
              BoxShadow(
                color: AppColors.electricGreen.withValues(alpha: 0.25),
                blurRadius: 24,
                spreadRadius: 4,
              ),
            ],
          ),
          child: const Icon(
            Icons.verified_user,
            size: 72,
            color: AppColors.electricGreen,
          ),
        ),
      CourierVisualState.uploading => Stack(
          alignment: Alignment.center,
          children: [
            const SizedBox(
              width: 120,
              height: 120,
              child: CircularProgressIndicator(
                strokeWidth: 5,
                backgroundColor: AppColors.surfaceElevated,
                valueColor:
                    AlwaysStoppedAnimation<Color>(AppColors.neonCyan),
              ),
            ),
            AnimatedBuilder(
              animation: _controller,
              builder: (context, child) {
                return Transform.translate(
                  offset: Offset(0, math.sin(_controller.value * 2 * math.pi) * 6),
                  child: Container(
                    width: 88,
                    height: 88,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppColors.neonCyan.withValues(alpha: 0.1),
                      border: Border.all(
                        color: AppColors.neonCyan.withValues(alpha: 0.5),
                        width: 2,
                      ),
                    ),
                    child: const Icon(
                      Icons.cloud_upload,
                      size: 44,
                      color: AppColors.neonCyan,
                    ),
                  ),
                );
              },
            ),
          ],
        ),
    };
  }
}

/// Rotating radar sweep painted behind the scan icon.
class _RadarPainter extends CustomPainter {
  _RadarPainter({required this.sweepAngle});

  final double sweepAngle;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;

    final ringPaint = Paint()
      ..color = AppColors.neonCyan.withValues(alpha: 0.15)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;

    for (var i = 1; i <= 3; i++) {
      canvas.drawCircle(center, radius * i / 3, ringPaint);
    }

    final sweepPaint = Paint()
      ..shader = SweepGradient(
        startAngle: sweepAngle,
        endAngle: sweepAngle + math.pi / 3,
        colors: [
          AppColors.neonCyan.withValues(alpha: 0.0),
          AppColors.neonCyan.withValues(alpha: 0.35),
        ],
      ).createShader(Rect.fromCircle(center: center, radius: radius));

    canvas.drawCircle(center, radius, sweepPaint);
  }

  @override
  bool shouldRepaint(covariant _RadarPainter oldDelegate) {
    return oldDelegate.sweepAngle != sweepAngle;
  }
}
