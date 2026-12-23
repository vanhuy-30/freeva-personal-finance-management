import 'package:flutter/material.dart';
import 'package:mobile/core/theme/lucide_icons.g.dart';

import '../../../../core/l10n/generated/app_localizations.dart';
import '../../../../core/theme/theme_context.dart';
import '../../../../core/theme/tokens.g.dart';
import '../../../../core/widgets/freeva_button_style.dart';
import '../../../../core/widgets/press_scale.dart';
import '../../../../core/widgets/freeva_icon_button.dart';

/// Frame of the two first-run screens: back button, progress bar with "1/2",
/// a left-aligned title, content, and "Thiết lập sau" with "Tiếp tục" at the
/// foot.
class OnboardingFrame extends StatelessWidget {
  const OnboardingFrame({
    required this.step,
    required this.title,
    required this.children,
    required this.onSkip,
    required this.onNext,
    this.onBack,
    this.loading = false,
    this.titleGap = FreevaSpace.s8,
    super.key,
  });

  static const total = 2;

  final int step;
  final String title;
  final List<Widget> children;
  final VoidCallback? onSkip;

  /// Null greys "Tiếp tục" out.
  final VoidCallback? onNext;
  final VoidCallback? onBack;

  /// "Tiếp tục" shows a spinner.
  final bool loading;

  /// Space between the progress row and the title: 32, or 22 under the taller
  /// row with a back button.
  final double titleGap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final s = S.of(context);
    final margin = context.screenMargin;
    // Boards keep the footer 40 above the screen edge, home indicator
    // included; SafeArea covers the indicator.
    final bottom = (40 - MediaQuery.viewPaddingOf(context).bottom)
        .clamp(FreevaSpace.s2, 40)
        .toDouble();
    return Scaffold(
      backgroundColor: c.bgCanvas,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: FreevaLayout.maxContentWidth,
            ),
            child: CustomScrollView(
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              slivers: [
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(
                      margin,
                      FreevaSpace.s2,
                      margin,
                      bottom,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _ProgressRow(step: step, onBack: onBack),
                        SizedBox(height: titleGap),
                        Semantics(
                          header: true,
                          child: Text(
                            title,
                            style: FreevaTypography.titleXl.copyWith(
                              color: c.textPrimary,
                            ),
                          ),
                        ),
                        ...children,
                        const Spacer(),
                        const SizedBox(height: FreevaSpace.s3),
                        Row(
                          children: [
                            Expanded(
                              child: Align(
                                alignment: Alignment.centerLeft,
                                child: OnboardingSkipLink(
                                  label: s.onbSetupLater,
                                  onPressed: onSkip,
                                ),
                              ),
                            ),
                            _NextButton(
                              label: s.authContinue,
                              onPressed: onNext,
                              loading: loading,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ProgressRow extends StatelessWidget {
  const _ProgressRow({required this.step, this.onBack});

  final int step;
  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final s = S.of(context);
    final row = Row(
      children: [
        if (onBack != null) ...[
          FreevaIconButton(
            icon: LucideIcons.chevronLeft,
            label: s.authBack,
            iconSize: 18,
            onPressed: onBack,
          ),
          const SizedBox(width: 14),
        ],
        Expanded(
          child: Semantics(
            label: s.onbProgress(step, OnboardingFrame.total),
            child: ExcludeSemantics(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(FreevaRadius.full),
                child: LinearProgressIndicator(
                  value: step / OnboardingFrame.total,
                  minHeight: 6,
                  color: c.actionPrimary,
                  backgroundColor: c.borderDefault,
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: 14),
        ExcludeSemantics(
          child: Text(
            s.onbProgress(step, OnboardingFrame.total),
            style: FreevaTypography.bodyS.copyWith(
              fontWeight: FontWeight.w600,
              color: c.textSecondary,
            ),
          ),
        ),
      ],
    );
    // Without a back button the row is only as tall as the bar and "1/2".
    return onBack == null
        ? row
        : SizedBox(height: FreevaSize.iconButton, child: row);
  }
}

/// "Thiết lập sau" / "Bỏ qua" text link of the setup screens: 15/600 secondary,
/// 4 px side padding, 44 touch height.
class OnboardingSkipLink extends StatelessWidget {
  const OnboardingSkipLink({
    required this.label,
    required this.onPressed,
    super.key,
  });

  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return TextButton(
      onPressed: onPressed,
      style: TextButton.styleFrom(
        padding: const EdgeInsets.symmetric(horizontal: FreevaSpace.s1),
        minimumSize: const Size(FreevaSize.touch, FreevaSize.touch),
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        foregroundColor: c.textSecondary,
      ),
      child: Text(
        label,
        style: FreevaTypography.titleM.copyWith(color: c.textSecondary),
      ),
    );
  }
}

/// Ink "Tiếp tục": 52 high, 16/600, 32 side padding.
class _NextButton extends StatelessWidget {
  const _NextButton({
    required this.label,
    required this.onPressed,
    required this.loading,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool loading;

  @override
  Widget build(BuildContext context) {
    final base = freevaButtonStyle(
      context.colors,
      FreevaButtonVariant.ink,
      FreevaButtonSize.m,
    );
    final style = base.copyWith(
      padding: const WidgetStatePropertyAll(
        EdgeInsets.symmetric(horizontal: FreevaSpace.s8),
      ),
      textStyle: WidgetStatePropertyAll(
        FreevaTypography.bodyL.copyWith(fontWeight: FontWeight.w600),
      ),
    );
    return PressScale(
      enabled: onPressed != null,
      child: TextButton(
        onPressed: loading ? () {} : onPressed,
        style: style,
        child: Stack(
          alignment: Alignment.center,
          children: [
            // Keeps the button's width while it saves.
            Visibility.maintain(
              visible: !loading,
              child: Text(label, maxLines: 1),
            ),
            if (loading)
              SizedBox.square(
                dimension: FreevaSize.iconSm,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: base.foregroundColor?.resolve({}),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
