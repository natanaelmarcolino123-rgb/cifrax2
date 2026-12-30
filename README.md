# CifraX

Aplicativo Flutter de cifras e ferramentas para violão, com identidade visual escura e detalhes em ciano.

## Recursos

- Tela inicial com atalhos e navegação inferior.
- Busca local nas músicas de demonstração e nas cifras criadas pelo usuário.
- Criação de cifras próprias com título, artista, tom original, letra e acordes.
- Cifras próprias salvas localmente no aparelho.
- Visualização de cifras com transposição de tons e acordes, incluindo extensões entre parênteses como `B(add11)`.
- Seletor de capotraste e rolagem automática.
- Cópia rápida da cifra já com a transposição aplicada.
- Favoritos salvos no aparelho.
- Criação de repertórios com músicas de demonstração e cifras próprias.
- Metrônomo ajustável de 40 a 240 BPM, com clique do sistema e vibração.
- Biblioteca visual de acordes abertos comuns.
- Testes automatizados iniciais.
- GitHub Actions para analisar, testar e compilar um APK Android.

## Tecnologias

- Flutter e Dart
- Material 3
- shared_preferences para armazenamento local
- GitHub Actions para CI e build Android

## Executar localmente

Com Flutter 3.11 ou superior instalado:

```bash
flutter pub get
flutter analyze
flutter test
flutter run
```

## Gerar APK

O workflow **CifraX Flutter CI** roda automaticamente a cada envio para a branch `main`. Quando terminar com sucesso, abra **Actions > CifraX Flutter CI > execução concluída > Artifacts** e baixe `cifrax-android-apk`.

## Limites atuais

- A busca utiliza as músicas de demonstração e as cifras criadas manualmente no aparelho; ainda não existe catálogo online de cifras.
- Cifras próprias, favoritos e repertórios ficam no armazenamento local e ainda não sincronizam entre dispositivos.
- O afinador por microfone ainda não foi implementado.
- O metrônomo usa o clique e a vibração do sistema; o som pode variar conforme o aparelho.
- Os diagramas de acordes são uma referência inicial; revise as digitações antes de uma apresentação.
- O aplicativo ainda é um protótipo e precisa de testes em aparelhos reais antes de distribuição.

## Próximas etapas

- Afinador real com permissão de microfone e detecção de frequência.
- Catálogo de cifras com fonte de dados autorizada.
- Edição, exclusão, importação e compartilhamento de cifras próprias.
- Repertórios com ordenação e compartilhamento.
- Ajustes de acessibilidade e testes em diferentes tamanhos de tela.
