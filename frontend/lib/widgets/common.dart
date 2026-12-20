import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

// Shared building blocks for every Campusly screen.
// Owned by Member 1. Everyone else imports this file and does not edit it.
//
// Measurements in the design are for a 393 px wide frame. A text's top edge in
// the measurements equals the top of its line box here, because Inter's line
// box is 1.21 x the font size.

/// Inter's natural line height, as a multiple of the font size.
const double interLineBox = 2478 / 2048;

/// Inter text style. [lineHeight] is the distance between lines in pixels,
/// for paragraphs (the difference between two `y` values in the measurements).
TextStyle appText(
  double size,
  FontWeight weight,
  Color color, {
  double? lineHeight,
}) {
  return TextStyle(
    fontFamily: 'Inter',
    fontSize: size,
    fontWeight: weight,
    color: color,
    letterSpacing: 0,
    // Without a height, Text inherits Material 3's 1.43 line height. Inter's
    // own line box is (1984 + 494) / 2048 = 1.21 of the font size, as in Figma.
    height: lineHeight == null ? interLineBox : lineHeight / size,
    leadingDistribution: TextLeadingDistribution.even,
    decoration: TextDecoration.none,
  );
}

/// Short form of a [Text] with an [appText] style.
class AppText extends StatelessWidget {
  const AppText(
    this.text,
    this.size,
    this.weight,
    this.color, {
    super.key,
    this.lineHeight,
    this.align,
    this.maxLines,
    this.overflow,
  });

  final String text;
  final double size;
  final FontWeight weight;
  final Color color;
  final double? lineHeight;
  final TextAlign? align;
  final int? maxLines;
  final TextOverflow? overflow;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      textAlign: align,
      maxLines: maxLines,
      overflow: overflow,
      style: appText(size, weight, color, lineHeight: lineHeight),
    );
  }
}

/// Pops back to [route] if it is in the stack, otherwise replaces the current
/// screen with it.
void navigateBackTo(BuildContext context, String route) {
  var found = false;
  Navigator.popUntil(context, (r) {
    if (r.settings.name == route) {
      found = true;
      return true;
    }
    return r.isFirst;
  });
  if (!found) Navigator.pushReplacementNamed(context, route);
}

/// Draws `assets/icons/<name>.svg` tinted with [color]. [size] is the width.
class AppIcon extends StatelessWidget {
  const AppIcon(
    this.name, {
    super.key,
    required this.size,
    required this.color,
    this.height,
  });

  final String name;
  final double size;
  final double? height;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return SvgPicture.asset(
      'assets/icons/$name.svg',
      width: size,
      height: height,
      fit: BoxFit.contain,
      colorFilter: ColorFilter.mode(color, BlendMode.srcIn),
    );
  }
}

/// Page frame: header row (back chevron + title + optional trailing widget),
/// then [child] with a 25 px side margin. Header and body scroll together.
/// Content is at most 393 wide and centered on wider windows.
///
/// With no [title] and `showBack: false` there is no header and [child]
/// starts right under the status bar.
///
/// The header is 39 px tall, so on pages with a header the body starts at
/// y = 83 in the measurements.
class AppPage extends StatelessWidget {
  const AppPage({
    super.key,
    this.title,
    this.titleColor,
    this.trailing,
    this.showBack = true,
    required this.child,
    this.bottomBar,
    this.titleX = 59,
    this.padding = const EdgeInsets.fromLTRB(25, 0, 25, 24),
    this.backgroundColor,
  });

  final String? title;
  final Color? titleColor;
  final Widget? trailing;
  final bool showBack;
  final Widget child;
  final Widget? bottomBar;

  /// The title's `x` in the measurements (57 or 59).
  final double titleX;
  final EdgeInsets padding;
  final Color? backgroundColor;

  @override
  Widget build(BuildContext context) {
    final hasHeader = title != null || showBack;
    return Scaffold(
      backgroundColor: backgroundColor ?? AppColors.background,
      bottomNavigationBar: bottomBar,
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 393),
            child: SizedBox(
              width: double.infinity,
              height: double.infinity,
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (hasHeader) _header(context),
                    Padding(padding: padding, child: child),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _header(BuildContext context) {
    return SizedBox(
      height: 39,
      child: Padding(
        padding: const EdgeInsets.only(top: 15, left: 30, right: 25),
        child: Align(
          alignment: Alignment.topLeft,
          child: SizedBox(
            height: 24.2,
            child: Row(
              children: [
                if (showBack)
                  GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => Navigator.maybePop(context),
                    child: const AppIcon(
                      'chevron_left',
                      size: 10,
                      height: 17,
                      color: AppColors.text,
                    ),
                  )
                else
                  const SizedBox(width: 10),
                SizedBox(width: titleX - 40),
                Expanded(
                  child: AppText(
                    title ?? '',
                    20,
                    FontWeight.w700,
                    titleColor ?? AppColors.text,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                ?trailing,
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// The purple text link on the right of a page header ("Edit", "Reset"...).
class AppHeaderAction extends StatelessWidget {
  const AppHeaderAction(this.label, {super.key, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: AppText(label, 12, FontWeight.w600, AppColors.primary),
    );
  }
}

enum AppButtonStyle { primary, secondary, dangerOutline }

/// Full-width button. Filled: 48 high. Outlined: 50 high with a 1 px border.
class AppButton extends StatelessWidget {
  const AppButton(
    this.label, {
    super.key,
    required this.onPressed,
    this.style = AppButtonStyle.primary,
  });

  final String label;
  final VoidCallback onPressed;
  final AppButtonStyle style;

  @override
  Widget build(BuildContext context) {
    final filled = style == AppButtonStyle.primary;
    final Color textColor = switch (style) {
      AppButtonStyle.primary => AppColors.surface,
      AppButtonStyle.secondary => AppColors.text,
      AppButtonStyle.dangerOutline => AppColors.danger,
    };
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onPressed,
      child: Container(
        height: filled ? 48 : 50,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: filled ? AppColors.primary : AppColors.surface,
          borderRadius: BorderRadius.circular(12),
          border: filled ? null : Border.all(color: AppColors.border),
        ),
        child: AppText(
          label,
          14,
          FontWeight.w600,
          textColor,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ),
    );
  }
}

/// Rounded box with no shadow. White unless [color] is given.
class AppCard extends StatelessWidget {
  const AppCard({
    super.key,
    required this.child,
    this.padding,
    this.color,
    this.height,
    this.radius = 16,
  });

  final Widget child;
  final EdgeInsets? padding;
  final Color? color;
  final double? height;
  final double radius;

  @override
  Widget build(BuildContext context) {
    // [height] is a minimum, so the box grows instead of overflowing when
    // text wraps onto more lines on narrow phones.
    return Container(
      constraints: height == null ? null : BoxConstraints(minHeight: height!),
      width: double.infinity,
      padding: padding,
      decoration: BoxDecoration(
        color: color ?? AppColors.surface,
        borderRadius: BorderRadius.circular(radius),
      ),
      child: child,
    );
  }
}

/// The white input box with a 1 px border. 48 high (radius 12) or, when
/// [compact], 43 high (radius 11).
class AppFieldBox extends StatelessWidget {
  const AppFieldBox({
    super.key,
    required this.child,
    this.compact = false,
    this.height,
    this.multiline = false,
  });

  final Widget child;
  final bool compact;
  final double? height;
  final bool multiline;

  @override
  Widget build(BuildContext context) {
    // The 1 px border also counts as padding, so text starts 13 or 14 px in.
    final side = compact ? 12.0 : 13.0;
    return Container(
      height: height ?? (compact ? 43 : 48),
      padding: multiline
          ? EdgeInsets.fromLTRB(side, 11.8, side, 0)
          : EdgeInsets.symmetric(horizontal: side),
      alignment: multiline ? Alignment.topLeft : Alignment.centerLeft,
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(compact ? 11 : 12),
        border: Border.all(color: AppColors.border),
      ),
      child: child,
    );
  }
}

/// The small black label above a field.
class AppFieldLabel extends StatelessWidget {
  const AppFieldLabel(this.label, {super.key, this.compact = false});

  final String label;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return AppText(label, compact ? 11 : 12, FontWeight.w500, AppColors.text);
  }
}

/// Space between a field label and its box.
double fieldLabelGap(bool compact) => compact ? 7.7 : 8.5;

InputDecoration _bareDecoration(String hint, TextStyle hintStyle) {
  return InputDecoration(
    isCollapsed: true,
    filled: false,
    border: InputBorder.none,
    enabledBorder: InputBorder.none,
    focusedBorder: InputBorder.none,
    hintText: hint,
    hintStyle: hintStyle,
  );
}

/// Label + text box. The grey hint is shown until the user types.
class AppTextField extends StatelessWidget {
  const AppTextField({
    super.key,
    required this.label,
    required this.hint,
    this.initialValue,
    this.suffix,
    this.obscure = false,
    this.compact = false,
    this.maxLines = 1,
    this.controller,
    this.keyboardType,
    this.valueColor,
    this.height,
    this.onChanged,
  });

  final String label;
  final String hint;
  final String? initialValue;
  final Widget? suffix;
  final bool obscure;
  final bool compact;
  final int maxLines;
  final TextEditingController? controller;
  final TextInputType? keyboardType;

  /// Color of typed or pre-filled text. Defaults to the dark text color.
  final Color? valueColor;
  final double? height;
  final ValueChanged<String>? onChanged;

  @override
  Widget build(BuildContext context) {
    final fontSize = compact ? 12.0 : 14.0;
    final multiline = maxLines > 1;
    final lineHeight = multiline ? 17.0 : null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        AppFieldLabel(label, compact: compact),
        SizedBox(height: fieldLabelGap(compact)),
        AppFieldBox(
          compact: compact,
          height: height,
          multiline: multiline,
          child: Row(
            crossAxisAlignment: multiline
                ? CrossAxisAlignment.start
                : CrossAxisAlignment.center,
            children: [
              Expanded(
                child: TextFormField(
                  controller: controller,
                  initialValue: controller == null ? initialValue : null,
                  obscureText: obscure,
                  maxLines: obscure ? 1 : maxLines,
                  keyboardType: keyboardType,
                  onChanged: onChanged,
                  cursorColor: AppColors.primary,
                  style: appText(
                    fontSize,
                    FontWeight.w400,
                    valueColor ?? AppColors.text,
                    lineHeight: lineHeight,
                  ),
                  decoration: _bareDecoration(
                    hint,
                    appText(
                      fontSize,
                      FontWeight.w400,
                      AppColors.textMuted,
                      lineHeight: lineHeight,
                    ),
                  ),
                ),
              ),
              ?suffix,
            ],
          ),
        ),
      ],
    );
  }
}

/// Label + box that opens a menu of [options].
///
/// Without [inlineChevron] a small purple chevron sits at the right edge
/// (sign-up forms). With it, a 5 px chevron in the text color follows the text
/// after an 8 px gap (club and event forms).
class AppDropdown extends StatefulWidget {
  const AppDropdown({
    super.key,
    required this.label,
    required this.hint,
    required this.options,
    this.initialValue,
    this.onChanged,
    this.compact = false,
    this.inlineChevron = false,
    this.valueColor,
  });

  final String label;
  final String hint;
  final List<String> options;
  final String? initialValue;
  final ValueChanged<String>? onChanged;
  final bool compact;
  final bool inlineChevron;
  final Color? valueColor;

  @override
  State<AppDropdown> createState() => _AppDropdownState();
}

class _AppDropdownState extends State<AppDropdown> {
  String? _value;

  @override
  void initState() {
    super.initState();
    _value = widget.initialValue;
  }

  Future<void> _open(BuildContext boxContext) async {
    // Nothing to pick yet, e.g. while the list is still loading.
    if (widget.options.isEmpty) return;
    final box = boxContext.findRenderObject()! as RenderBox;
    final overlay =
        Overlay.of(boxContext).context.findRenderObject()! as RenderBox;
    final topLeft = box.localToGlobal(
      Offset(0, box.size.height + 4),
      ancestor: overlay,
    );
    final position = RelativeRect.fromLTRB(
      topLeft.dx,
      topLeft.dy,
      overlay.size.width - topLeft.dx - box.size.width,
      0,
    );
    final picked = await showMenu<String>(
      context: boxContext,
      position: position,
      color: AppColors.surface,
      elevation: 0,
      constraints: BoxConstraints.tightFor(width: box.size.width),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: const BorderSide(color: AppColors.border),
      ),
      items: [
        for (final option in widget.options)
          PopupMenuItem<String>(
            value: option,
            child: AppText(
              option,
              widget.compact ? 12 : 14,
              FontWeight.w400,
              AppColors.text,
            ),
          ),
      ],
    );
    if (picked == null || !mounted) return;
    setState(() => _value = picked);
    widget.onChanged?.call(picked);
  }

  @override
  Widget build(BuildContext context) {
    final fontSize = widget.compact ? 12.0 : 14.0;
    final color = _value == null
        ? AppColors.textMuted
        : (widget.valueColor ?? AppColors.text);
    final text = AppText(
      _value ?? widget.hint,
      fontSize,
      FontWeight.w400,
      color,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        AppFieldLabel(widget.label, compact: widget.compact),
        SizedBox(height: fieldLabelGap(widget.compact)),
        Builder(
          builder: (boxContext) => GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => _open(boxContext),
            child: AppFieldBox(
              compact: widget.compact,
              child: widget.inlineChevron
                  ? Row(
                      children: [
                        Flexible(child: text),
                        const SizedBox(width: 8),
                        AppIcon('chevron_down', size: 5, color: color),
                      ],
                    )
                  : Row(
                      children: [
                        Expanded(child: text),
                        const AppIcon(
                          'chevron_down',
                          size: 8,
                          height: 7,
                          color: AppColors.primary,
                        ),
                      ],
                    ),
            ),
          ),
        ),
      ],
    );
  }
}

/// White search box with the search icon, and an optional filter icon.
///
/// With [onTap] the box is a button that shows [hint] (Discover). Without it
/// the box is a real text field.
class AppSearchField extends StatelessWidget {
  const AppSearchField({
    super.key,
    required this.hint,
    this.initialValue,
    this.onTap,
    this.onFilterTap,
    this.onChanged,
    this.showFilter = false,
    this.height = 46,
    this.radius = 12,
    this.iconSize = 19,
    this.fontSize = 13,
    this.valueColor,
  });

  final String hint;
  final String? initialValue;
  final VoidCallback? onTap;
  final VoidCallback? onFilterTap;
  final ValueChanged<String>? onChanged;
  final bool showFilter;
  final double height;
  final double radius;
  final double iconSize;
  final double fontSize;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    final hintStyle = appText(fontSize, FontWeight.w400, AppColors.textMuted);
    final Widget field = onTap != null
        ? Text(
            hint,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: hintStyle,
          )
        : TextFormField(
            initialValue: initialValue,
            onChanged: onChanged,
            cursorColor: AppColors.primary,
            style: appText(
              fontSize,
              FontWeight.w400,
              valueColor ?? AppColors.text,
            ),
            decoration: _bareDecoration(hint, hintStyle),
          );
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        height: height,
        padding: const EdgeInsets.only(left: 14, right: 15),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(radius),
        ),
        child: Row(
          children: [
            AppIcon('search', size: iconSize, color: AppColors.textMuted),
            const SizedBox(width: 10),
            Expanded(child: field),
            if (showFilter)
              GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: onFilterTap,
                child: const AppIcon(
                  'filter',
                  size: 17,
                  height: 12,
                  color: AppColors.primary,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Filter chip. Normal: 35 high, radius 10, 12 px text.
/// Small: 25 high, radius 6, 10 px semibold text.
class AppChip extends StatelessWidget {
  const AppChip(
    this.label, {
    super.key,
    required this.selected,
    required this.onTap,
    this.small = false,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final bool small;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        height: small ? 25 : 35,
        padding: EdgeInsets.symmetric(horizontal: small ? 5 : 9),
        decoration: BoxDecoration(
          color: selected ? AppColors.primary : AppColors.surface,
          borderRadius: BorderRadius.circular(small ? 6 : 10),
        ),
        child: Center(
          widthFactor: 1,
          child: AppText(
            label,
            small ? 10 : 12,
            small ? FontWeight.w600 : FontWeight.w500,
            selected ? AppColors.surface : AppColors.textMuted,
          ),
        ),
      ),
    );
  }
}

/// Lilac track with a white pill behind the selected label.
/// Defaults match My events (43 high, pill radius 16, 12 px labels).
class AppSegmented extends StatelessWidget {
  const AppSegmented({
    super.key,
    required this.labels,
    required this.index,
    required this.onChanged,
    this.height = 43,
    this.pillRadius = 16,
    this.fontSize = 12,
    this.selectedWeight = FontWeight.w600,
    this.unselectedWeight = FontWeight.w500,
    this.selectedColor = AppColors.primaryDark,
    this.unselectedColor = AppColors.textMuted,
  });

  final List<String> labels;
  final int index;
  final ValueChanged<int> onChanged;
  final double height;
  final double pillRadius;
  final double fontSize;
  final FontWeight selectedWeight;
  final FontWeight unselectedWeight;
  final Color selectedColor;
  final Color unselectedColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppColors.primaryTint,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          for (var i = 0; i < labels.length; i++) ...[
            if (i > 0) const SizedBox(width: 7),
            Expanded(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => onChanged(i),
                child: Container(
                  alignment: Alignment.center,
                  decoration: i == index
                      ? BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: BorderRadius.circular(pillRadius),
                        )
                      : null,
                  child: AppText(
                    labels[i],
                    fontSize,
                    i == index ? selectedWeight : unselectedWeight,
                    i == index ? selectedColor : unselectedColor,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

enum BannerTone { purple, green, red, white }

/// Tinted box with a title and a body.
///
/// [gap] is the space between the title's line box and the body's first line
/// box. Pass [height] to match the box height in the measurements.
class InfoBanner extends StatelessWidget {
  const InfoBanner({
    super.key,
    required this.title,
    required this.body,
    this.tone = BannerTone.purple,
    this.titleSize = 14,
    this.titleWeight = FontWeight.w600,
    this.bodySize = 12,
    this.bodyLineHeight = 17,
    this.gap = 7.8,
    this.padding = const EdgeInsets.fromLTRB(16, 17, 16, 0),
    this.height,
  });

  final String title;
  final String body;
  final BannerTone tone;
  final double titleSize;
  final FontWeight titleWeight;
  final double bodySize;
  final double bodyLineHeight;
  final double gap;
  final EdgeInsets padding;
  final double? height;

  @override
  Widget build(BuildContext context) {
    final (Color fill, Color titleColor, Color bodyColor) = switch (tone) {
      BannerTone.purple => (
        AppColors.primaryTint,
        AppColors.primaryDark,
        AppColors.primaryDark,
      ),
      BannerTone.green => (
        AppColors.successTint,
        AppColors.success,
        AppColors.success,
      ),
      BannerTone.red => (
        AppColors.dangerTint,
        AppColors.danger,
        AppColors.danger,
      ),
      BannerTone.white => (
        AppColors.surface,
        AppColors.text,
        AppColors.textMuted,
      ),
    };
    // [height] is a minimum (see AppCard). The bottom padding only matters
    // when the text wraps and the banner grows.
    return Container(
      width: double.infinity,
      constraints: height == null ? null : BoxConstraints(minHeight: height!),
      padding: padding.copyWith(bottom: padding.bottom == 0 ? 14 : null),
      decoration: BoxDecoration(
        color: fill,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          AppText(title, titleSize, titleWeight, titleColor),
          SizedBox(height: gap),
          AppText(
            body,
            bodySize,
            FontWeight.w400,
            bodyColor,
            lineHeight: bodyLineHeight,
          ),
        ],
      ),
    );
  }
}

/// Section title on the left, purple link on the right.
class SectionHeader extends StatelessWidget {
  const SectionHeader(
    this.title, {
    super.key,
    this.action,
    this.onAction,
    this.actionSize = 12,
    this.actionWeight = FontWeight.w500,
  });

  final String title;
  final String? action;
  final VoidCallback? onAction;
  final double actionSize;
  final FontWeight actionWeight;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: AppText(
            title,
            17,
            FontWeight.w600,
            AppColors.text,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        if (action != null)
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: onAction,
            child: AppText(
              action!,
              actionSize,
              actionWeight,
              AppColors.primary,
            ),
          ),
      ],
    );
  }
}

/// The 94 px row card with the 76 x 70 photo. [image] is a file name in
/// `assets/images/`, for example `innovation_summit.jpg`.
class EventTile extends StatelessWidget {
  const EventTile({
    super.key,
    required this.image,
    required this.date,
    required this.title,
    required this.subtitle,
    this.onTap,
  });

  final String image;
  final String date;
  final String title;
  final String subtitle;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        height: 94,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: Image.asset(
                'assets/images/$image',
                width: 76,
                height: 70,
                fit: BoxFit.cover,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 6),
                  AppText(
                    date,
                    10,
                    FontWeight.w600,
                    AppColors.primary,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 7),
                  AppText(
                    title,
                    14,
                    FontWeight.w600,
                    AppColors.text,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 7),
                  AppText(
                    subtitle,
                    11,
                    FontWeight.w400,
                    AppColors.textMuted,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// White number card. 108 high with a [change] line, 89 high without.
class StatCard extends StatelessWidget {
  const StatCard({
    super.key,
    required this.label,
    required this.value,
    this.change,
  });

  final String label;
  final String value;
  final String? change;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: change == null ? 89 : 108,
      padding: const EdgeInsets.fromLTRB(15, 16, 10, 0),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppText(
            label,
            11,
            FontWeight.w500,
            AppColors.textMuted,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 7.7),
          AppText(value, 27, FontWeight.w700, AppColors.text, maxLines: 1),
          if (change != null) ...[
            const SizedBox(height: 9.3),
            AppText(
              change!,
              10,
              FontWeight.w500,
              AppColors.primaryDark,
              maxLines: 1,
            ),
          ],
        ],
      ),
    );
  }
}

class _NavItem {
  const _NavItem(this.icon, this.width, this.height, this.label, this.route);

  final String icon;
  final double width;
  final double height;
  final String label;
  final String route;
}

class _NavBar extends StatelessWidget {
  const _NavBar({required this.items, required this.index});

  final List<_NavItem> items;
  final int index;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.surface,
      child: SafeArea(
        top: false,
        child: Center(
          heightFactor: 1,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 393),
            child: SizedBox(
              height: 70,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (var i = 0; i < items.length; i++)
                      Expanded(child: _item(context, items[i], i == index)),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _item(BuildContext context, _NavItem item, bool active) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: active
          ? null
          : () => Navigator.pushReplacementNamed(context, item.route),
      child: Column(
        children: [
          const SizedBox(height: 11),
          SizedBox(
            height: 21,
            child: Center(
              child: AppIcon(
                item.icon,
                size: item.width,
                height: item.height,
                color: active ? AppColors.primary : AppColors.iconMuted,
              ),
            ),
          ),
          const SizedBox(height: 5),
          AppText(
            item.label,
            10,
            active ? FontWeight.w600 : FontWeight.w500,
            active ? AppColors.primary : AppColors.textMuted,
            maxLines: 1,
          ),
        ],
      ),
    );
  }
}

/// Discover, My events, Clubs, Profile.
class StudentNavBar extends StatelessWidget {
  const StudentNavBar({super.key, required this.index});

  final int index;

  static const _items = [
    _NavItem('home', 20, 19, 'Discover', '/discover'),
    _NavItem('ticket_nav', 20, 16, 'My events', '/my-events'),
    _NavItem('users', 22, 20, 'Clubs', '/clubs'),
    _NavItem('user', 18, 20, 'Profile', '/profile'),
  ];

  @override
  Widget build(BuildContext context) => _NavBar(items: _items, index: index);
}

/// Overview, Events, Reports, Club.
class ClubNavBar extends StatelessWidget {
  const ClubNavBar({super.key, required this.index});

  final int index;

  static const _items = [
    _NavItem('home', 20, 19, 'Overview', '/club/overview'),
    _NavItem('ticket_nav', 20, 16, 'Events', '/club/events'),
    _NavItem('chart', 20, 20, 'Reports', '/club/reports'),
    _NavItem('users', 22, 20, 'Club', '/club/profile'),
  ];

  @override
  Widget build(BuildContext context) => _NavBar(items: _items, index: index);
}
