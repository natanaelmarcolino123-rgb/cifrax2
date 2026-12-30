# CifraX

Aplicativo Flutter de cifras e ferramentas para violao, com interface escura e detalhes em ciano.

## Objetivo

Ajudar musicistas a encontrar, visualizar e organizar cifras para estudo, ensaios e apresentacoes.

## Tecnologias

- Flutter e Dart
- Material 3
- GitHub Actions para analise, testes e compilacao Android

## Recursos presentes nesta base

- Tela inicial e navegacao inferior.
- Busca local em um pequeno catalogo demonstrativo.
- Visualizacao de cifras de exemplo.
- Transposicao de acordes e tom.
- Seletor visual de capotraste.
- Rolagem automatica.
- Favoritos em memoria durante a execucao.
- Testes iniciais de interface.
- Workflow para gerar APK Android automaticamente.

## Ainda por implementar

- Catalogo real de musicas e servico de busca.
- Persistencia de favoritos e repertorios entre sessoes.
- Afinador com acesso ao microfone.
- Metronomo com audio.
- Modo igreja e organizacao de repertorios.
- Ajustes de acessibilidade e validacao em dispositivos reais.

## Executar localmente

Com Flutter instalado:

```bash
flutter pub get
flutter analyze
flutter test
flutter run
```

## Gerar APK

O GitHub Actions executa analise, testes e compilacao Android a cada envio para `main` ou manualmente. Quando a execucao terminar, o APK fica disponivel em **Actions > CifraX Flutter CI > Artifacts**.

## Observacao

O catalogo atual e demonstrativo e usa cifras originais de exemplo. O aplicativo ainda e um prototipo em desenvolvimento, nao uma versao final de distribuicao.
