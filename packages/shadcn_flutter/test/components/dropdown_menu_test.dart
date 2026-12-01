import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tf_shadcn_flutter/shadcn_flutter.dart';

import '../test_helper.dart';

const _longLabel =
    'A very long dropdown menu label that should be truncated with an ellipsis '
    'instead of stretching the menu to the full screen width';

double _scaling(WidgetTester tester) {
  return Theme.of(tester.element(find.byType(DropdownMenu))).scaling;
}

Widget _menu({
  required Widget child,
  double? minWidth,
  double? maxWidth,
  DropdownMenuTheme? theme,
}) {
  return SimpleApp(
    child: Center(
      child: DropdownMenu(
        minWidth: minWidth,
        maxWidth: maxWidth,
        theme: theme,
        children: [MenuButton(child: child)],
      ),
    ),
  );
}

void main() {
  group('DropdownMenu sizing', () {
    testWidgets('uses the 112 logical pixel minimum for short labels', (
      tester,
    ) async {
      await tester.pumpWidget(_menu(child: const Text('TXT')));

      // Width values are logical and multiplied by the theme scaling.
      expect(
        tester.getSize(find.byType(DropdownMenu)).width,
        112 * _scaling(tester),
      );
    });

    testWidgets('clamps long labels to 280 and ellipsizes on one line', (
      tester,
    ) async {
      await tester.pumpWidget(_menu(child: const Text(_longLabel)));

      expect(
        tester.getSize(find.byType(DropdownMenu)).width,
        280 * _scaling(tester),
      );

      final paragraph = tester.renderObject<RenderParagraph>(
        find.text(_longLabel),
      );
      expect(paragraph.maxLines, 1);
      expect(paragraph.softWrap, isFalse);
      expect(paragraph.overflow, TextOverflow.ellipsis);
      expect(paragraph.didExceedMaxLines, isTrue);
    });

    testWidgets('minWidth can be lowered to 0 for content-driven sizing', (
      tester,
    ) async {
      await tester.pumpWidget(_menu(child: const Text('TXT'), minWidth: 0));

      final width = tester.getSize(find.byType(DropdownMenu)).width;
      expect(width, lessThan(112 * _scaling(tester)));
      expect(width, greaterThan(0));
    });

    testWidgets('theme values override the defaults', (tester) async {
      await tester.pumpWidget(
        _menu(
          child: const Text(_longLabel),
          theme: const DropdownMenuTheme(minWidth: 150, maxWidth: 200),
        ),
      );

      expect(
        tester.getSize(find.byType(DropdownMenu)).width,
        200 * _scaling(tester),
      );
    });

    testWidgets('widget values override theme values', (tester) async {
      await tester.pumpWidget(
        _menu(
          child: const Text(_longLabel),
          minWidth: 120,
          maxWidth: 160,
          theme: const DropdownMenuTheme(minWidth: 150, maxWidth: 200),
        ),
      );

      expect(
        tester.getSize(find.byType(DropdownMenu)).width,
        160 * _scaling(tester),
      );
    });
  });
}
