# CifraX 0.4.1

Aplicativo Flutter de cifras e ferramentas para violão, com identidade visual própria em grafite, violeta e ciano.

## Recursos atuais

- Tela inicial editorial com fotografia de estúdio incluída no aplicativo.
- Busca local nas músicas demonstrativas e nas cifras criadas pelo usuário; pesquisa sem diferenciar acentos.
- Criação, edição e exclusão de cifras próprias.
- Cifras próprias, favoritos e repertórios salvos localmente no aparelho.
- Visualização de cifras com acordes destacados individualmente, espaçamento monoespaçado e leitura mais clara.
- Transposição de acordes e baixos de inversões, incluindo extensões como \`B(add11)\`, preservando o alinhamento dos espaços.
- Capotraste funcional na leitura: separa o tom que soa das formas que devem ser tocadas.
- Ajuste de tamanho de texto, rolagem automática e cópia da cifra no formato selecionado.
- Biblioteca de 22 acordes essenciais com filtros por família.
- Diagramas com seis cordas, casas, dedos numerados, cordas soltas e abafadas.
- Pestanas completas e parciais desenhadas como barras.
- Fichas ampliadas de acordes com instruções passo a passo e indicação individual de cada corda.
- Metrônomo de 40 a 240 BPM, compassos de 2/4 a 7/4, toque para marcar BPM, presets, som e vibração.
- Armazenamento local com recuperação independente dos dados e gravações enfileiradas.
- Testes automatizados para transposição, diagramas, pestanas, biblioteca, criação/edição/exclusão e capotraste.
- GitHub Actions para análise, testes e geração do APK Android.

## Tecnologias

- Flutter e Dart
- Material 3
- shared_preferences para armazenamento local
- CustomPainter para diagramas de acordes
- GitHub Actions para CI e build Android

## Executar localmente

Com Flutter 3.11 ou superior instalado:

\`\`\`bash
flutter pub get
flutter analyze
flutter test
flutter run
\`\`\`

## Gerar APK

O workflow **CifraX Flutter CI** roda automaticamente a cada envio para a branch \`main\`. Quando terminar com sucesso, abra **Actions > CifraX Flutter CI > execução concluída > Artifacts** e baixe \`cifrax-android-apk\`.

## Limites atuais

- A busca ainda usa as músicas demonstrativas e as cifras cadastradas manualmente; não existe catálogo online integrado.
- Cifras próprias, favoritos e repertórios ficam no armazenamento local e ainda não sincronizam entre dispositivos.
- O afinador por microfone ainda não foi implementado.
- O metrônomo usa o clique do sistema Android; a resposta sonora pode variar conforme o aparelho.
- Os acordes cadastrados são formas de referência comuns; confira a sonoridade e a digitação no seu instrumento.
- O projeto continua em desenvolvimento e precisa de testes em aparelhos reais antes de distribuição ampla.

## Próximas etapas planejadas

- Afinador por microfone com detecção de frequência.
- Catálogo de cifras com fonte de dados autorizada.
- Importação e compartilhamento de cifras e repertórios.
- Backup e sincronização em nuvem.
- Ajustes adicionais de acessibilidade e testes em diferentes aparelhos.
