import 'package:flutter/material.dart';

import '../theme/theme_context.dart';
import '../theme/tokens.g.dart';

/// Bottom sheet: radius 28, our own drag handle, ink scrim. For quick picks
/// (wallet, category, date) and quick views (transaction detail).
///
/// Always full-height capable: a sheet capped at 9/16 of the screen (the
/// default when not scroll-controlled) hid its fields behind the keyboard.
/// A sheet with fields or a keypad passes [form] so its content scrolls and
/// the focused field stays above the keyboard on small phones too.
Future<T?> showFreevaSheet<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  String? title,
  String? subtitle,
  bool form = false,
  bool centerTitle = false,
  double titleGap = FreevaSheetBody.defaultTitleGap,
  double? topGap,
}) {
  return showModalBottomSheet<T>(
    context: context,
    // Over the whole app, bottom nav included. From a tab root the nearest
    // navigator is the tab's, which sits under the nav and reports the nav's
    // height as bottom padding (the sheet then overflowed).
    useRootNavigator: true,
    isScrollControlled: true,
    useSafeArea: true,
    // FreevaSheetBody paints the surface and its shadow.
    backgroundColor: Colors.transparent,
    elevation: 0,
    constraints: topGap == null
        ? null
        : BoxConstraints(
            maxWidth: 640,
            maxHeight: MediaQuery.sizeOf(context).height - topGap,
          ),
    builder: (context) => FreevaSheetBody(
      title: title,
      subtitle: subtitle,
      titleGap: titleGap,
      centerTitle: centerTitle,
      scrollContent: form,
      child: builder(context),
    ),
  );
}

/// 36×4 grabber at the top of a sheet.
class FreevaSheetHandle extends StatelessWidget {
  const FreevaSheetHandle({super.key});

  @override
  Widget build(BuildContext context) => Center(
    child: Container(
      width: 36,
      height: 4,
      decoration: ShapeDecoration(
        shape: const StadiumBorder(),
        color: context.colors.sheetHandle,
      ),
    ),
  );
}

/// Sheet surface and layout: 10 top, handle, 14, title (+ subtitle), [titleGap],
/// content, 28 + safe area at the bottom.
class FreevaSheetBody extends StatelessWidget {
  const FreevaSheetBody({
    required this.child,
    this.title,
    this.subtitle,
    this.titleGap = defaultTitleGap,
    this.scrollContent = false,
    this.centerTitle = false,
    super.key,
  });

  /// Title → content gap on most sheets (CatParent).
  static const double defaultTitleGap = 14;

  final Widget child;
  final String? title;
  final String? subtitle;

  /// Space between the title block and the content: 14, 16 (TxCategory,
  /// MeTheme) or 20 (TxFilter).
  final double titleGap;

  /// Wraps [child] in a scroll view (sheets with fields; not for a child that
  /// is itself a list).
  final bool scrollContent;

  /// Title and subtitle in the middle (ObBudgetCurrency, MePurpose).
  final bool centerTitle;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final margin = context.screenMargin;
    const radius = BorderRadius.vertical(
      top: Radius.circular(FreevaRadius.sheet),
    );
    // The shadow sits behind a Material so list tiles in the sheet keep
    // their ink.
    return DecoratedBox(
      decoration: const BoxDecoration(
        borderRadius: radius,
        boxShadow: FreevaElevation.sheet,
      ),
      child: Material(
        color: c.sheetBg,
        shape: const RoundedRectangleBorder(borderRadius: radius),
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            margin,
            10,
            margin,
            28 +
                MediaQuery.paddingOf(context).bottom +
                MediaQuery.viewInsetsOf(context).bottom,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const FreevaSheetHandle(),
              const SizedBox(height: 14),
              if (title != null) ...[
                Semantics(
                  header: true,
                  child: Text(
                    title!,
                    textAlign: centerTitle ? TextAlign.center : null,
                    style: FreevaTypography.titleL.copyWith(
                      color: c.textPrimary,
                    ),
                  ),
                ),
                if (subtitle != null)
                  Padding(
                    padding: const EdgeInsets.only(top: FreevaSpace.s1),
                    child: Text(
                      subtitle!,
                      textAlign: centerTitle ? TextAlign.center : null,
                      style: FreevaTypography.bodyM.copyWith(
                        color: c.textSecondary,
                      ),
                    ),
                  ),
                SizedBox(height: titleGap),
              ],
              Flexible(
                child: scrollContent
                    ? SingleChildScrollView(child: child)
                    : child,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
