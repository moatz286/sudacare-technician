import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sudacare_technician/app.dart';
import 'package:sudacare_technician/core/providers/auth_provider.dart';

/// Never touches secure storage/network — the auth notifier's constructor
/// normally calls bootstrap() itself, so this override replaces it with one
/// that stays on AuthStatus.unknown, keeping the widget tree on the splash
/// screen without any pending platform channel calls.
class _NoopAuthNotifier extends AuthNotifier {
  @override
  Future<void> bootstrap() async {}
}

void main() {
  testWidgets('App boots to the splash screen', (WidgetTester tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [authProvider.overrideWith((ref) => _NoopAuthNotifier())],
        child: const SudaCareTechnicianApp(),
      ),
    );
    await tester.pump();

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
  });
}
