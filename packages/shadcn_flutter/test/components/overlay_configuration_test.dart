import 'package:flutter_test/flutter_test.dart';
import 'package:tf_shadcn_flutter/shadcn_flutter.dart';

Widget _appWithPlatform(TargetPlatform platform, Widget child) {
  return ShadcnApp(
    theme: ThemeData(platform: platform),
    home: Scaffold(child: child),
  );
}

void main() {
  group('showOverlay / PopoverConfiguration', () {
    testWidgets('shows a real popover on desktop platforms', (tester) async {
      await tester.pumpWidget(
        _appWithPlatform(
          TargetPlatform.macOS,
          Builder(
            builder: (context) => Button.primary(
              onPressed: () {
                showOverlay(
                  context,
                  PopoverConfiguration(alignment: Alignment.bottomCenter),
                  builder: (context) => const Text('Popover Content'),
                );
              },
              child: const Text('Show'),
            ),
          ),
        ),
      );

      expect(find.text('Popover Content'), findsNothing);

      await tester.tap(find.text('Show'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));

      expect(find.text('Popover Content'), findsOneWidget);
      expect(find.byType(DrawerWrapper), findsNothing);
    });

    testWidgets('adapts to a bottom drawer on mobile platforms', (
      tester,
    ) async {
      await tester.pumpWidget(
        _appWithPlatform(
          TargetPlatform.android,
          Builder(
            builder: (context) => Button.primary(
              onPressed: () {
                showOverlay(
                  context,
                  PopoverConfiguration(alignment: Alignment.bottomCenter),
                  builder: (context) => const Text('Popover Content'),
                );
              },
              child: const Text('Show'),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Show'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));

      expect(find.text('Popover Content'), findsOneWidget);
      expect(find.byType(DrawerWrapper), findsOneWidget);
    });

    testWidgets('adaptive: false keeps a real popover on mobile platforms', (
      tester,
    ) async {
      await tester.pumpWidget(
        _appWithPlatform(
          TargetPlatform.android,
          Builder(
            builder: (context) => Button.primary(
              onPressed: () {
                showOverlay(
                  context,
                  PopoverConfiguration(alignment: Alignment.bottomCenter),
                  builder: (context) => const Text('Popover Content'),
                  adaptive: false,
                );
              },
              child: const Text('Show'),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Show'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));

      expect(find.text('Popover Content'), findsOneWidget);
      expect(find.byType(DrawerWrapper), findsNothing);
    });

    testWidgets(
      'immediate close followed by anchor unmount does not complete twice',
      (tester) async {
        final visible = ValueNotifier<bool>(true);
        await tester.pumpWidget(
          _appWithPlatform(
            TargetPlatform.macOS,
            ValueListenableBuilder<bool>(
              valueListenable: visible,
              builder: (context, show, _) {
                if (!show) return const SizedBox.shrink();
                return _ContextAnchoredPopoverHost();
              },
            ),
          ),
        );

        await tester.tap(find.text('Open'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 500));
        expect(find.text('Anchored Content'), findsOneWidget);

        // 模拟锚点 widget 在帧内被销毁：dispose 里走 immediate close，
        // OverlayEntry 的摘除延后到下一帧，此时上下文锚点的 ticker 仍会
        // 通知监听者，触发 onClose 二次完成 completer。
        visible.value = false;
        await tester.pump();
        await tester.pump();

        expect(tester.takeException(), isNull);
        expect(find.text('Anchored Content'), findsNothing);
      },
    );
  });

  group('showOverlay / DialogConfiguration', () {
    testWidgets('resolves .future with the popped result', (tester) async {
      String? result;
      await tester.pumpWidget(
        _appWithPlatform(
          TargetPlatform.macOS,
          Builder(
            builder: (context) => Button.primary(
              onPressed: () {
                showOverlay<String>(
                  context,
                  const DialogConfiguration(),
                  builder: (context) => Button.primary(
                    onPressed: () => Navigator.of(context).pop('confirmed'),
                    child: const Text('Confirm'),
                  ),
                ).future.then((value) => result = value);
              },
              child: const Text('Open Dialog'),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Open Dialog'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));

      await tester.tap(find.text('Confirm'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));

      expect(result, 'confirmed');
    });
  });
}

/// 以自身 [BuildContext] 作为锚点打开 popover，并在销毁时立即关闭弹层，
/// 复现上下文锚点 ticker 在 overlay 摘除前触发 onClose 的时序。
class _ContextAnchoredPopoverHost extends StatefulWidget {
  @override
  State<_ContextAnchoredPopoverHost> createState() =>
      _ContextAnchoredPopoverHostState();
}

class _ContextAnchoredPopoverHostState
    extends State<_ContextAnchoredPopoverHost> {
  OverlayCompleter<Object?>? _completer;

  @override
  void dispose() {
    _completer?.close(true);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Builder(
      builder: (anchorContext) => Button.primary(
        onPressed: () {
          _completer = showOverlay<Object?>(
            anchorContext,
            const PopoverConfiguration(alignment: Alignment.bottomCenter),
            builder: (context) => const Text('Anchored Content'),
          );
        },
        child: const Text('Open'),
      ),
    );
  }
}
