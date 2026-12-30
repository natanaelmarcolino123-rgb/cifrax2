# CifraX

Aplicativo Flutter de cifras e ferramentas para violao, com identidade visual escura e detalhes em ciano.

## Recursos deste prototipo

- Tela inicial com atalhos e navegacao inferior.
- Busca local em um catalogo demonstrativo.
- Visualizacao de cifras com transposicao de tons e acordes.
- Seletor de capotraste e rolagem automatica.
- Favoritos salvos no aparelho.
- Criacao de repertorios e organizacao de musicas salvas localmente.
- Metronomo ajustavel de 40 a 240 BPM, com clique do sistema e vibracao.
- Biblioteca visual de acordes abertos comuns.
- Testes automatizados iniciais.
- GitHub Actions para analisar, testar e compilar um APK Android.

## Tecnologias

- Flutter e Dart
- Material 3
- shared_preferences para armazenamento local
- GitHub Actions para CI e build Android

## Executar localmente

Com Flutter 3.50 ou superior instalado:

```bash
flutter pub get
flutter analyze
flutter test
flutter run
```

## Gerar APK

O workflow **CifraX Flutter CI** roda automaticamente a cada envio para a branch `main`. Quando terminar com sucesso, abra **Actions > CifraX Flutter CI > execucao concluida > Artifacts** e baixe `cifrax-android-apk`.

## Limites atuais

- A busca utiliza apenas musicas de demonstracao incluídas no projeto; ainda nao existe catalogo online.
- Favoritos e repertorios ficam no armazenamento local do aparelho e ainda nao sincronizam entre dispositivos.
- O afinador por microfone ainda nao foi implementado.
- O metronomo usa o clique e a vibracao do sistema; o som pode variar conforme o aparelho.
- Os diagramas de acordes sao uma referencia inicial; revise digitacoes antes de uma apresentacao.
- O aplicativo ainda e um prototipo e precisa de testes em aparelhos reais antes de distribuicao.

## Proximas etapas

- Afinador real com permissao de microfone e deteccao de frequencia.
- Catalogo de cifras com fonte de dados autorizada.
- Importacao e edicao de cifras proprias.
- Repertorios com ordenacao e compartilhamento.
- Ajustes de acessibilidade e testes em diferentes tamanhos de tela.
