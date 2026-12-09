import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:muzhiki_report_problem/config/report_problem_config.dart';
import 'package:muzhiki_report_problem/domain/queue/manager/queue_manager.dart';
import 'package:muzhiki_report_problem/presentation/report_problem_dialog.dart';
import 'package:muzhiki_report_problem/presentation/widgets/app_standart_dialog.dart';
import 'package:muzhiki_ui/theme/muzhiki_colors.dart';
import 'package:shake/shake.dart';
import 'package:vibration/vibration.dart';

class ShakeReportListener extends StatefulWidget {
  final ReportProblemConfig config;
  final GlobalKey<NavigatorState> navigatorKey;
  final QueueManager queueManager;
  final Widget child;

  const ShakeReportListener({
    super.key,
    required this.config,
    required this.child,
    required this.queueManager,
    required this.navigatorKey,
  });

  /// Opens the report form using the nearest listener's configuration.
  /// [context] must belong to a descendant of a [ShakeReportListener].
  static Future<void> openReportDialog(BuildContext context) async {
    final listener = context
        .findAncestorStateOfType<_ShakeReportListenerState>();
    if (listener == null) {
      throw FlutterError(
        'ShakeReportListener.openReportDialog не нашел context '
        'попробуй передать ему root context древа.',
      );
    }
    await listener._openDialog();
  }

  @override
  State<ShakeReportListener> createState() => _ShakeReportListenerState();
}

class _ShakeReportListenerState extends State<ShakeReportListener> {
  ShakeDetector? _detector;
  bool _isDialogOpen = false;

  @override
  void initState() {
    super.initState();
    final isIos = Platform.isIOS;
    widget.queueManager.init();
    _detector = ShakeDetector.autoStart(
      minimumShakeCount: 2,
      shakeThresholdGravity: isIos ? 1.7 : 2,
      shakeSlopTimeMS: isIos ? 200 : 400,
      onPhoneShake: (_) => _openDialog(openedByShake: true),
    );
  }

  Future<void> _openDialog({bool openedByShake = false}) async {
    if (_isDialogOpen) return;
    final navigatorContext = widget.navigatorKey.currentContext;
    if (navigatorContext == null) return;
    _isDialogOpen = true;
    try {
      if (openedByShake && await Vibration.hasVibrator()) {
        unawaited(
          Vibration.vibrate(duration: 100, amplitude: 200, sharpness: 0.7),
        );
      }
      if (!mounted || !navigatorContext.mounted) return;
      await AppStandartDialog.open<void>(
        context: navigatorContext,
        backgroundColor: MuzhikiColors.appBackgroud,
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(22.r),
          bottom: Radius.circular(widget.config.dialogBottomRadius.r),
        ),
        outerPadding: EdgeInsets.only(
          left: 8.w,
          right: 8.w,
          top: 8.h,
          bottom: 20.h,
        ),
        child: ReportProblemDialog(
          config: widget.config,
          queueManager: widget.queueManager,
          openedByShake: openedByShake,
        ),
      );
    } finally {
      _isDialogOpen = false;
    }
  }

  @override
  void dispose() {
    _detector?.stopListening();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
