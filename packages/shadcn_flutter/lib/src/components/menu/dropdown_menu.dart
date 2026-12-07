import 'package:flutter/foundation.dart' show listEquals;
import 'package:tf_shadcn_flutter/shadcn_flutter.dart';

/// Shows a dropdown menu overlay at a specified position or anchored to a widget.
///
/// Creates and displays a dropdown menu as an overlay, with full control over
/// positioning, alignment, sizing, and behavior. Returns an [OverlayCompleter]
/// that resolves when the menu is dismissed, optionally with a selected value.
///
/// This is a low-level function typically used by higher-level dropdown components.
/// For most use cases, prefer using [DropdownMenu] or similar widgets.
///
/// Key Features:
/// - **Flexible Positioning**: Anchor to widget or absolute position
/// - **Auto-sizing**: Constraint-based width/height
/// - **Smart Alignment**: Auto-inverts to stay on screen
/// - **Following**: Menu follows anchor when it moves
/// - **Modal/Non-modal**: Configurable interaction blocking
///
/// Parameters:
/// - [context]: Build context for overlay insertion (required)
/// - [builder]: Widget builder for menu content (required)
/// - [position]: Absolute position override
/// - [anchorAlignment]: Alignment on the anchor widget
/// - [widthConstraint]: Width sizing behavior (defaults to flexible)
/// - [heightConstraint]: Height sizing behavior (defaults to flexible)
/// - [key]: Key for the overlay widget
/// - [rootOverlay]: Use root overlay vs nearest (defaults to `true`)
/// - [modal]: Block interactions outside menu (defaults to `true`)
/// - [clipBehavior]: How to clip overflow (defaults to [Clip.none])
/// - [regionGroupId]: Grouping ID for related overlays
/// - [offset]: Additional offset from anchor
/// - [transitionAlignment]: Alignment for show/hide transitions
/// - [alignment]: Menu alignment relative to anchor
/// - [margin]: Outer margin around menu
/// - [follow]: Track anchor movement (defaults to `true`)
/// - [consumeOutsideTaps]: Dismiss on outside taps (defaults to `false`)
/// - [onTickFollow]: Callback during follow updates
/// - [allowInvertHorizontal]: Allow horizontal flip to stay on screen (defaults to `true`)
/// - [allowInvertVertical]: Allow vertical flip to stay on screen (defaults to `true`)
/// - [dismissBackdropFocus]: Dismiss when clicking backdrop (defaults to `true`)
/// - [showDuration]: Custom show animation duration
/// - [dismissDuration]: Custom dismiss animation duration
///
/// Returns an [OverlayCompleter] that resolves to the selected value when dismissed.
///
/// Example:
/// ```dart
/// final result = showDropdown<String>(
///   context: context,
///   builder: (context) => DropdownMenu(
///     children: [
///       MenuItem(title: Text('Option 1'), onTap: () => Navigator.pop(context, 'opt1')),
///       MenuItem(title: Text('Option 2'), onTap: () => Navigator.pop(context, 'opt2')),
///     ],
///   ),
/// );
/// final selected = await result.future;
/// print('Selected: $selected');
/// ```
OverlayCompleter<T?> showDropdown<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  Offset? position,
  AlignmentGeometry? anchorAlignment,
  PopoverConstraint widthConstraint = PopoverConstraint.flexible,
  PopoverConstraint heightConstraint = PopoverConstraint.flexible,
  Key? key,
  bool rootOverlay = true,
  bool modal = true,
  Clip clipBehavior = Clip.none,
  Object? regionGroupId,
  Offset? offset,
  AlignmentGeometry? transitionAlignment,
  AlignmentGeometry? alignment,
  EdgeInsetsGeometry? margin,
  bool follow = true,
  bool consumeOutsideTaps = false,
  ValueChanged<PopoverOverlayWidgetState>? onTickFollow,
  bool allowInvertHorizontal = true,
  bool allowInvertVertical = true,
  bool dismissBackdropFocus = true,
  Duration? showDuration,
  Duration? dismissDuration,
}) {
  final theme = Theme.of(context);
  final scaling = theme.scaling;
  final GlobalKey key = GlobalKey();
  return showOverlay<T>(
    context,
    MenuConfiguration(
      alignment: alignment ?? Alignment.topCenter,
      offset: offset ?? (const Offset(0, 4) * scaling),
      follow: follow,
      clipBehavior: clipBehavior,
      margin: margin,
      transitionAlignment: transitionAlignment,
      onTickFollow: onTickFollow,
      allowInvertHorizontal: allowInvertHorizontal,
      allowInvertVertical: allowInvertVertical,
      showDuration: showDuration,
      dismissDuration: dismissDuration,
      widthConstraint: widthConstraint,
      heightConstraint: heightConstraint,
      position: position,
      anchorAlignment: anchorAlignment,
      consumeOutsideTaps: consumeOutsideTaps,
      regionGroupId: key,
      modal: modal,
      dismissBackdropFocus: dismissBackdropFocus,
      overlayBarrier: OverlayBarrier(
        borderRadius: BorderRadius.circular(theme.radiusMd),
      ),
    ),
    builder: (context) {
      return Data.inherit(data: DropdownMenuData(key), child: builder(context));
    },
  );
}

/// Internal data class for dropdown menu context.
///
/// Holds shared data for dropdown menu implementation, including a unique
/// key for region grouping and overlay coordination.
///
/// This is typically used internally by the dropdown menu system and not
/// intended for direct use in application code.
class DropdownMenuData {
  /// Unique key identifying this dropdown menu instance.
  ///
  /// Used for coordinating overlays and region-based interactions.
  final GlobalKey key;

  /// Creates dropdown menu data with the specified key.
  DropdownMenuData(this.key);
}

/// Theme for [DropdownMenu].
class DropdownMenuTheme extends ComponentThemeData {
  /// Surface opacity for the popup container.
  final double? surfaceOpacity;

  /// Surface blur for the popup container.
  final double? surfaceBlur;

  /// Minimum menu width (before theme scaling).
  ///
  /// Defaults to 112 when unset. Set to 0 to let the menu shrink to its
  /// content, matching Ant Design's shrink-to-fit behavior.
  final double? minWidth;

  /// Maximum menu width (before theme scaling).
  ///
  /// Defaults to 280 when unset. Longer labels ellipsize on a single line.
  final double? maxWidth;

  /// Background color of the popup container.
  ///
  /// If `null`, uses [MenuPopup]'s default (the popover color).
  final Color? fillColor;

  /// Border color of the popup container.
  ///
  /// If `null`, uses [MenuPopup]'s default (the border color).
  final Color? borderColor;

  /// Border width of the popup container, in logical pixels.
  ///
  /// If `null`, uses [MenuPopup]'s default (1 * theme scaling).
  /// A value of `0` collapses the border to a hairline; pair it with a
  /// [borderColor] equal to [fillColor] when the border should be invisible.
  final double? borderWidth;

  /// Drop shadows painted behind the popup container.
  ///
  /// If `null`, no shadow is painted.
  final List<BoxShadow>? boxShadow;

  /// Creates a [DropdownMenuTheme].
  const DropdownMenuTheme({
    this.surfaceOpacity,
    this.surfaceBlur,
    this.minWidth,
    this.maxWidth,
    this.fillColor,
    this.borderColor,
    this.borderWidth,
    this.boxShadow,
  });

  /// Returns a copy of this theme with the given fields replaced.
  DropdownMenuTheme copyWith({
    ValueGetter<double?>? surfaceOpacity,
    ValueGetter<double?>? surfaceBlur,
    ValueGetter<double?>? minWidth,
    ValueGetter<double?>? maxWidth,
    ValueGetter<Color?>? fillColor,
    ValueGetter<Color?>? borderColor,
    ValueGetter<double?>? borderWidth,
    ValueGetter<List<BoxShadow>?>? boxShadow,
  }) {
    return DropdownMenuTheme(
      surfaceOpacity: surfaceOpacity == null
          ? this.surfaceOpacity
          : surfaceOpacity(),
      surfaceBlur: surfaceBlur == null ? this.surfaceBlur : surfaceBlur(),
      minWidth: minWidth == null ? this.minWidth : minWidth(),
      maxWidth: maxWidth == null ? this.maxWidth : maxWidth(),
      fillColor: fillColor == null ? this.fillColor : fillColor(),
      borderColor: borderColor == null ? this.borderColor : borderColor(),
      borderWidth: borderWidth == null ? this.borderWidth : borderWidth(),
      boxShadow: boxShadow == null ? this.boxShadow : boxShadow(),
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is DropdownMenuTheme &&
        other.surfaceOpacity == surfaceOpacity &&
        other.surfaceBlur == surfaceBlur &&
        other.minWidth == minWidth &&
        other.maxWidth == maxWidth &&
        other.fillColor == fillColor &&
        other.borderColor == borderColor &&
        other.borderWidth == borderWidth &&
        listEquals(other.boxShadow, boxShadow);
  }

  @override
  int get hashCode => Object.hash(
    surfaceOpacity,
    surfaceBlur,
    minWidth,
    maxWidth,
    fillColor,
    borderColor,
    borderWidth,
    boxShadow == null ? null : Object.hashAll(boxShadow!),
  );
}

/// A dropdown menu widget that displays a list of menu items in a popup.
///
/// Provides a styled dropdown menu with vertical layout, automatic sizing,
/// and theme integration. Wraps menu items in a [MenuPopup] container with
/// appropriate padding and spacing for dropdown contexts.
///
/// Features:
/// - **Vertical Layout**: Displays menu items in a column
/// - **Auto-sizing**: Content-driven width between `minWidth` (default 112)
///   and `maxWidth` (default 280), with single-line ellipsis for long labels
/// - **Surface Effects**: Configurable backdrop blur and opacity
/// - **Nested Menus**: Supports sub-menus with proper offset
/// - **Sheet Adaptation**: Adjusts padding for sheet overlay contexts
/// - **Auto-dismiss**: Closes when items are selected
///
/// Typically used with [showDropdown] function or as part of dropdown
/// button implementations. Menu items are provided as [MenuItem] widgets.
///
/// Example:
/// ```dart
/// DropdownMenu(
///   children: [
///     MenuItem(
///       title: Text('New File'),
///       leading: Icon(LucideIcons.plus),
///       onTap: () => createFile(),
///     ),
///     MenuItem(
///       title: Text('Open'),
///       trailing: Text('Ctrl+O'),
///       onTap: () => openFile(),
///     ),
///     MenuItem.divider(),
///     MenuItem(
///       title: Text('Exit'),
///       onTap: () => exit(),
///     ),
///   ],
/// )
/// ```
///
/// See also:
/// - [MenuItem] for individual menu items
/// - [MenuPopup] for the popup container
/// - [showDropdown] for displaying dropdowns programmatically
class DropdownMenu extends StatefulWidget
    implements Styleable<DropdownMenuTheme> {
  /// Opacity of the surface blur effect.
  ///
  /// If `null`, uses theme default.
  final double? surfaceOpacity;

  /// Amount of blur to apply to the surface.
  ///
  /// If `null`, uses theme default.
  final double? surfaceBlur;

  /// Minimum menu width, before theme scaling.
  ///
  /// If `null`, uses [DropdownMenuTheme.minWidth] or 112. Pass `0` to let the
  /// menu shrink to its content.
  final double? minWidth;

  /// Maximum menu width, before theme scaling.
  ///
  /// If `null`, uses [DropdownMenuTheme.maxWidth] or 280. Labels wider than
  /// this ellipsize on a single line.
  final double? maxWidth;

  /// Background color of the popup container.
  ///
  /// If `null`, uses [DropdownMenuTheme.fillColor] or [MenuPopup]'s default
  /// (the popover color).
  final Color? fillColor;

  /// Border color of the popup container.
  ///
  /// If `null`, uses [DropdownMenuTheme.borderColor] or [MenuPopup]'s default
  /// (the border color).
  final Color? borderColor;

  /// Border width of the popup container, in logical pixels.
  ///
  /// If `null`, uses [DropdownMenuTheme.borderWidth] or [MenuPopup]'s default
  /// (1 * theme scaling). A value of `0` collapses the border to a hairline;
  /// pair it with a [borderColor] equal to [fillColor] to hide it.
  final double? borderWidth;

  /// Drop shadows painted behind the popup container.
  ///
  /// If `null`, uses [DropdownMenuTheme.boxShadow] or no shadow.
  final List<BoxShadow>? boxShadow;

  /// Menu items to display in the dropdown.
  ///
  /// Each item should be a [MenuItem] or similar menu component.
  final List<MenuItem> children;

  /// {@macro shadcn_flutter.Styleable.theme}
  @override
  final DropdownMenuTheme? theme;

  /// Creates a dropdown menu.
  ///
  /// Parameters:
  /// - [children]: Menu items to display (required)
  /// - [surfaceOpacity]: Backdrop blur opacity
  /// - [surfaceBlur]: Amount of surface blur
  /// - [minWidth]: Minimum menu width (default 112)
  /// - [maxWidth]: Maximum menu width (default 280)
  /// - [fillColor]: Popup background color
  /// - [borderColor]: Popup border color
  /// - [borderWidth]: Popup border width in logical pixels (0 collapses it
  ///   to a hairline; use the fill color to hide it)
  /// - [boxShadow]: Drop shadows painted behind the popup
  const DropdownMenu({
    super.key,
    this.surfaceOpacity,
    this.surfaceBlur,
    this.minWidth,
    this.maxWidth,
    this.fillColor,
    this.borderColor,
    this.borderWidth,
    this.boxShadow,
    required this.children,
    this.theme,
  });

  @override
  State<DropdownMenu> createState() => _DropdownMenuState();
}

class _DropdownMenuState extends State<DropdownMenu> {
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final densityGap = theme.density.baseGap * theme.scaling;
    final densityContentPadding =
        theme.density.baseContentPadding * theme.scaling;
    final isSheetOverlay =
        OverlayConfiguration.maybeOf(context) is SheetConfiguration;
    final compTheme =
        widget.theme ?? ComponentTheme.maybeOf<DropdownMenuTheme>(context);
    final minWidth =
        styleValue(
          widgetValue: widget.minWidth,
          themeValue: compTheme?.minWidth,
          defaultValue: 112.0,
        ) *
        theme.scaling;
    final resolvedMaxWidth =
        styleValue(
          widgetValue: widget.maxWidth,
          themeValue: compTheme?.maxWidth,
          defaultValue: 280.0,
        ) *
        theme.scaling;
    final maxWidth = resolvedMaxWidth < minWidth ? minWidth : resolvedMaxWidth;
    return DefaultTextStyle.merge(
      // Single-line labels with ellipsis, matching Ant Design's dropdown.
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      softWrap: false,
      child: ConstrainedBox(
        constraints: BoxConstraints(minWidth: minWidth, maxWidth: maxWidth),
        child: MenuGroup(
          regionGroupId: Data.maybeOf<DropdownMenuData>(context)?.key,
          subMenuOffset: Offset(densityGap, -densityGap * 0.5),
          itemPadding: isSheetOverlay
              ? EdgeInsets.symmetric(horizontal: densityContentPadding * 0.5)
              : EdgeInsets.zero,
          onDismissed: () {
            closeOverlay(context);
          },
          direction: Axis.vertical,
          builder: (context, children) {
            return MenuPopup(
              // does not need to check for theme.surfaceOpacity and theme.surfaceBlur
              // MenuPopup already has default values for these properties
              surfaceOpacity:
                  widget.surfaceOpacity ?? compTheme?.surfaceOpacity,
              theme: MenuPopupTheme(
                surfaceBlur: widget.surfaceBlur ?? compTheme?.surfaceBlur,
                fillColor: widget.fillColor ?? compTheme?.fillColor,
                borderColor: widget.borderColor ?? compTheme?.borderColor,
                borderWidth: widget.borderWidth ?? compTheme?.borderWidth,
                boxShadow: widget.boxShadow ?? compTheme?.boxShadow,
              ),
              children: children,
            );
          },
          children: widget.children,
        ),
      ),
    );
  }
}
