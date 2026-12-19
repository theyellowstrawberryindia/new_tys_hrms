import 'package:flutter_test/flutter_test.dart';
import 'package:hrms_ys/app/shared/packages.dart';
import 'package:hrms_ys/app/shared/widgets/glass_surface.dart';
import 'package:hrms_ys/app/shared/widgets/scroll_aware_app_bar_scaffold.dart';

const verticalList = ValueKey('vertical list');

void main() {
  testWidgets('toolbar follows vertical drags while preserving the safe area', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetDevicePixelRatio);
    tester.view.padding = const FakeViewPadding(top: 24);
    addTearDown(tester.view.resetPadding);
    var active = true;
    late StateSetter changeActivity;
    await tester.pumpWidget(
      MaterialApp(
        home: StatefulBuilder(
          builder: (context, setState) {
            changeActivity = setState;
            return ScrollAppBarActivity(
              active: active,
              child: ScrollAwareAppBarScaffold(
                glassHeader: true,
                appBar: AppBar(title: const Text('Attendance')),
                body: ListView.builder(
                  key: verticalList,
                  itemExtent: 56,
                  itemCount: 35,
                  itemBuilder: (context, index) => Text('Row $index'),
                ),
              ),
            );
          },
        ),
      ),
    );
    final list = find.byKey(verticalList);
    final glass = find.byType(GlassSurface);
    expect(tester.getTopLeft(glass).dy, 0);
    expect(tester.getSize(glass).height, 24 + kToolbarHeight);
    expect(tester.getTopLeft(list).dy, 24 + kToolbarHeight);

    await tester.drag(list, const Offset(0, -230));
    await tester.pumpAndSettle();
    expect(tester.getTopLeft(list).dy, 24);
    expect(tester.getSize(glass).height, 24);

    await tester.drag(list, const Offset(0, 55));
    await tester.pumpAndSettle();
    expect(tester.getTopLeft(list).dy, 24 + kToolbarHeight);
    final scroll = tester.state<ScrollableState>(find.byType(Scrollable));
    expect(scroll.position.pixels, greaterThan(0));

    await tester.drag(list, const Offset(0, -140));
    await tester.pumpAndSettle();
    expect(tester.getTopLeft(list).dy, 24);
    changeActivity(() => active = false);
    await tester.pumpAndSettle();
    changeActivity(() => active = true);
    await tester.pumpAndSettle();
    expect(tester.getTopLeft(list).dy, 24 + kToolbarHeight);
  });

  testWidgets('horizontal swipes and short pages keep the toolbar visible', (
    tester,
  ) async {
    const pages = ValueKey('update pages');
    await tester.pumpWidget(
      MaterialApp(
        home: ScrollAwareAppBarScaffold(
          appBar: AppBar(title: const Text('Updates')),
          body: PageView(
            key: pages,
            children: List.generate(
              2,
              (index) => ListView(
                key: ValueKey(index),
                physics: const AlwaysScrollableScrollPhysics(),
                children: [Text('Short page $index')],
              ),
            ),
          ),
        ),
      ),
    );

    await tester.drag(find.byKey(pages), const Offset(-500, 0));
    await tester.pumpAndSettle();
    expect(find.text('Short page 1'), findsOneWidget);
    expect(tester.getTopLeft(find.byKey(pages)).dy, kToolbarHeight);

    await tester.drag(find.byKey(const ValueKey(1)), const Offset(0, -170));
    await tester.pumpAndSettle();
    expect(tester.getTopLeft(find.byKey(pages)).dy, kToolbarHeight);
  });
}
