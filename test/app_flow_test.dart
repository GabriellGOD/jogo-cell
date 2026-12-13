import 'package:flutter_test/flutter_test.dart';
import 'package:jogo_cell/app/app.dart';
import 'package:jogo_cell/core/services/services.dart';
import 'package:jogo_cell/core/storage/key_value_store.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('primeiro acesso: escolhe nickname e chega à tela inicial',
      (tester) async {
    // Tela alta de celular, para todas as dificuldades caberem.
    tester.view.physicalSize = const Size(400, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    tester.platformDispatcher.localesTestValue = const [Locale('pt')];
    addTearDown(tester.platformDispatcher.clearLocalesTestValue);
    final services = await Services.local(store: MemoryStore());
    await tester.pumpWidget(HubApp(services: services));
    await tester.pumpAndSettle();

    expect(find.text('Escolha seu nickname'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'admin');
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pumpAndSettle();
    expect(find.text('Este nome é reservado'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'Gabriel');
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Começar a jogar'));
    await tester.pumpAndSettle();

    expect(find.text('Olá, Gabriel'), findsOneWidget);
    expect(find.text('Desafio diário'), findsOneWidget);

    // Abas
    await tester.tap(find.text('Rankings').last);
    await tester.pumpAndSettle();
    // Primeiro a aba de demonstração, marcada como fictícia.
    expect(find.textContaining('jogadores fictícios'), findsOneWidget);
    await tester.tap(find.text('Meus resultados'));
    await tester.pumpAndSettle();
    expect(find.textContaining('ainda não estão disponíveis'), findsOneWidget);

    await tester.tap(find.text('Jogos').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Trama'));
    await tester.pumpAndSettle();
    // Sem escolha de dificuldade: trilha única + infinito e diário livres.
    expect(find.text('Fácil'), findsNothing);
    expect(find.text('Continuar · Fase 1'), findsOneWidget);
    expect(find.text('Desafio QI'), findsOneWidget);
    expect(find.text('Diário'), findsOneWidget);
    await tester.tap(find.text('Todas as fases'));
    await tester.pumpAndSettle();
    expect(find.text('1'), findsOneWidget); // fase 1 aberta
    expect(find.byIcon(Icons.lock_outline), findsWidgets);
  });

  testWidgets('troca de idioma nas configurações vale na hora', (tester) async {
    tester.platformDispatcher.localesTestValue = const [Locale('pt')];
    addTearDown(tester.platformDispatcher.clearLocalesTestValue);
    final services = await Services.local(store: MemoryStore());
    await services.identity.claim('Gabriel');
    await tester.pumpWidget(HubApp(services: services));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Perfil').last);
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.settings_outlined));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Idioma'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('English'));
    await tester.pumpAndSettle();
    expect(find.text('Settings'), findsOneWidget);
    expect(services.settings.locale, const Locale('en'));
  });

  testWidgets('idioma não suportado cai para inglês', (tester) async {
    tester.platformDispatcher.localesTestValue = const [Locale('ru')];
    addTearDown(tester.platformDispatcher.clearLocalesTestValue);
    final services = await Services.local(store: MemoryStore());
    await tester.pumpWidget(HubApp(services: services));
    await tester.pumpAndSettle();
    expect(find.text('Choose your nickname'), findsOneWidget);
  });
}
