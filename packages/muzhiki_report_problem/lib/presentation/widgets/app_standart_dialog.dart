import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:muzhiki_ui/theme/muzhiki_colors.dart';

class AppStandartDialog {
  static Future<T?> open<T>({
    required BuildContext context,
    required Widget child,
    double? height,
    bool isDismissible = true,
    bool enableDrag = true,
    bool canPop = true,
    Color? backgroundColor,
    BorderRadius? borderRadius,
    EdgeInsetsGeometry? outerPadding,
  }) async {
    return await showModalBottomSheet(
      useSafeArea: false,
      context: context,
      isScrollControlled: true,
      enableDrag: enableDrag,
      isDismissible: isDismissible,
      backgroundColor: Colors.transparent,
      sheetAnimationStyle: AnimationStyle(
        curve: Curves.ease,
        reverseCurve: Curves.easeIn,
        duration: const Duration(milliseconds: 350),
        reverseDuration: const Duration(milliseconds: 250),
      ),
      builder: (sheetContext) {
        final sheetColor = backgroundColor ?? MuzhikiColors.white;

        if (height != null) {
          return SafeArea(
            top: false,
            bottom: Platform.isAndroid,
            child: PopScope(
              canPop: false,
              child: FractionallySizedBox(
                heightFactor: height,
                child: Container(
                  padding: EdgeInsets.only(
                    left: 20.w,
                    right: 20.w,
                    top: 20.h,
                    bottom: 20.h,
                  ),
                  decoration: BoxDecoration(
                    color: sheetColor,
                    borderRadius: BorderRadius.vertical(
                      top: Radius.circular(32.r),
                    ),
                  ),
                  child: child,
                ),
              ),
            ),
          );
        } else {
          return SafeArea(
            top: false,
            bottom: Platform.isAndroid,
            child: PopScope(
              canPop: canPop,
              child:
                  Padding(
                        padding: (outerPadding ?? EdgeInsets.all(8.r)).add(
                          EdgeInsets.only(
                            bottom: MediaQuery.viewInsetsOf(sheetContext).bottom,
                          ),
                        ),
                        child: Container(
                          width: double.infinity,
                          padding: EdgeInsets.all(20.w),
                          decoration: BoxDecoration(
                            color: sheetColor,
                            borderRadius:
                                borderRadius ?? BorderRadius.circular(40.r),
                          ),
                          child: child,
                        ),
                      )
                      .animate()
                      .fade(duration: 250.ms, curve: Curves.easeOut)
                      .moveY(
                        begin: 20,
                        end: 0,
                        duration: 350.ms,
                        curve: Curves.easeOutCubic,
                      )
                      .scale(
                        begin: const Offset(0.97, 0.97),
                        end: const Offset(1, 1),
                        duration: 350.ms,
                        curve: Curves.easeOutCubic,
                      ),
            ),
          );
        }
      },
    );
  }
}
