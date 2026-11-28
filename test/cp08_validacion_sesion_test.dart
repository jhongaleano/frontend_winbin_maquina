import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:front_winbin/screens/login_screen.dart';
import 'package:front_winbin/poviders/AuthProvider.dart';

class FakeAuthProvider extends ChangeNotifier implements AuthProvider {
  bool llamado = false;

  @override
  Future<bool> iniciarSesion(String documento, String contrasenna) async {
    llamado = true;
    return true;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  testWidgets('CP-08: LoginScreen real valida campos vacíos y credenciales cortas antes de autenticar',
      (WidgetTester tester) async {
    final fakeAuth = FakeAuthProvider();

    await tester.pumpWidget(
      ChangeNotifierProvider<AuthProvider>.value(
        value: fakeAuth,
        child: const MaterialApp(
          home: LoginScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // 1. Tocar el botón real 'INGRESAR' con campos vacíos
    await tester.tap(find.text('INGRESAR'));
    await tester.pump();

    expect(find.text('Por favor ingresa tu documento'), findsOneWidget);
    expect(find.text('Por favor ingresa tu contraseña'), findsOneWidget);
    expect(fakeAuth.llamado, isFalse);

    // 2. Ingresar documento muy corto (< 4 dígitos) y contraseña corta (< 6 caracteres)
    final campos = find.byType(TextFormField);
    await tester.enterText(campos.at(0), '12');
    await tester.enterText(campos.at(1), '123');
    await tester.tap(find.text('INGRESAR'));
    await tester.pump();

    expect(find.text('El documento debe tener al menos 4 digitos'), findsOneWidget);
    expect(find.text('La contraseña debe tener al menos 6 caracteres'), findsOneWidget);
    expect(fakeAuth.llamado, isFalse);

    debugPrint('CP-08 OK | LoginScreen real bloquea envío y muestra validaciones de documento y contraseña');
  });
}