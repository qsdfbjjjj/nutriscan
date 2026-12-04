import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nutriscan/core/widgets/state_views.dart';

Widget _wrap(Widget child) => MaterialApp(home: Scaffold(body: child));

void main() {
  testWidgets('LoadingView показывает индикатор', (tester) async {
    await tester.pumpWidget(_wrap(const LoadingView()));
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
  });

  testWidgets('MessageView с кнопкой вызывает onAction', (tester) async {
    var tapped = false;
    await tester.pumpWidget(
      _wrap(
        MessageView(
          icon: Icons.error,
          message: 'Ошибка',
          actionLabel: 'Повторить',
          onAction: () => tapped = true,
        ),
      ),
    );
    expect(find.text('Ошибка'), findsOneWidget);
    await tester.tap(find.text('Повторить'));
    expect(tapped, isTrue);
  });

  testWidgets('MessageView без действия не показывает кнопку', (tester) async {
    await tester.pumpWidget(
      _wrap(const MessageView(icon: Icons.info, message: 'Пусто')),
    );
    expect(find.byType(FilledButton), findsNothing);
  });

  testWidgets('OfflineBanner показывает текст', (tester) async {
    await tester.pumpWidget(_wrap(const OfflineBanner(text: 'Нет сети')));
    expect(find.text('Нет сети'), findsOneWidget);
    expect(find.byIcon(Icons.cloud_off), findsOneWidget);
  });
}
