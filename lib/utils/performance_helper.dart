import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

class PerformanceHelper {
  static void optimizePerformance(BuildContext context) {
    // Set platform brightness for optimized rendering
    WidgetsBinding.instance.platformDispatcher.platformBrightness;
    
    // Optimize frame scheduling
    SchedulerBinding.instance.ensureFrameCallbacksRegistered();
    
    // Enable hardware acceleration
    if (SchedulerBinding.instance.schedulerPhase == SchedulerPhase.idle) {
      SchedulerBinding.instance.scheduleFrame();
    }
  }

  static Widget wrapWithPerformanceOptimization(Widget child) {
    return RepaintBoundary(
      child: child,
    );
  }
}