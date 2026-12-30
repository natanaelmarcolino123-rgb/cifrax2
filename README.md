# CifraX 0.6.1

Aplicativo Flutter para violão, com identidade visual em grafite, violeta e ciano. O CifraX combina uma biblioteca local, ferramentas de estudo e um catálogo online controlado por publicação e autorização de conteúdo.

## O que já existe

- Tela inicial editorial e navegação Material 3.
- Busca local por título e artista, sem diferenciar acentos.
- Busca online por título de música e nome de artista no catálogo publicado.
- Conta com cadastro por e-mail, entrada e encerramento de sessão via Supabase Auth.
- Biblioteca offline com cache de músicas online já consultadas.
- Sincronização manual de cifras pessoais, favoritos, repertórios e músicas online salvas.
- Mesclagem de dados da nuvem sem apagar a biblioteca local.
- Criação, edição e exclusão de cifras próprias.
- Favoritos e repertórios locais.
- Leitor de cifras com acordes destacados, fonte monoespaçada e quebras de linha preservadas.
- Transposição de acordes e baixos de inversões, incluindo extensões como `B(add11)`.
- Capotraste: separa o tom que soa das formas que devem ser tocadas.
- Ajuste de fonte, rolagem automática e cópia da cifra.
- Biblioteca de acordes com filtros, diagramas, pestanas e instruções passo a passo.
- Metrônomo de 40 a 240 BPM, compassos de 2/4 a 7/4, presets e toque para marcar BPM.
- Persistência local tolerante a dados inválidos e salvamento enfileirado.
- Testes automatizados e GitHub Actions para análise, testes e APK Android.

## Login, confirmação e recuperação de senha

O app usa o Supabase Auth. No Android, os links de confirmação de e-mail e de recuperação de senha retornam ao CifraX pelo endereço `cifrax://login-callback/`.

**Configuração obrigatória no Supabase:** abra **Authentication > URL Configuration > Redirect URLs** e adicione exatamente:

```text
cifrax://login-callback/
```

O workflow Android configura a permissão de internet e o filtro de deep link. O app envia esse endereço nos pedidos de cadastro, reenvio de confirmação e recuperação de senha. Links antigos enviados antes dessa configuração podem continuar apontando para o endereço anterior; nesse caso, solicite um novo e-mail pelo app.

## Catálogo e direitos autorais

O CifraX consulta apenas artistas e músicas publicados no banco. Uma cifra só aparece publicamente quando estiver marcada como autorizada e publicada. Músicas sem cifra aprovada podem aparecer como metadados, sem exibir letra ou cifra protegida. O projeto não deve copiar letras ou cifras de sites sem licença ou autorização.

## Sincronização

A sincronização exige uma conta CifraX. A primeira sincronização envia cifras pessoais, favoritos de músicas do catálogo e repertórios; depois mescla os dados encontrados na conta. Os registros que ainda não são do catálogo online permanecem apenas neste aparelho. A biblioteca local continua disponível ao sair da conta.

## Tecnologias

- Flutter / Dart
- Material 3
- Supabase Flutter, Auth e PostgreSQL com Row Level Security
- `shared_preferences` para cache offline
- `CustomPainter` para diagramas
- GitHub Actions para análise, testes e build Android

## Executar localmente

Com Flutter 3.11 ou superior:

```bash
flutter pub get
flutter analyze
flutter test
flutter run \
  --dart-define=SUPABASE_URL=https://jjzwagzctpnzcgvxvdzq.supabase.co \
  --dart-define=SUPABASE_PUBLISHABLE_KEY=YOUR_PUBLISHABLE_KEY
```

A chave publishable é própria para aplicações cliente. Nunca use uma chave `service_role` ou secret no app.

## Gerar APK

O workflow **CifraX Flutter CI** roda em cada envio para `main`. Quando a execução termina com sucesso, abra **Actions > CifraX Flutter CI > Artifacts** e baixe `cifrax-android-apk`.

## Limites conhecidos

- O catálogo de demonstração já contém o artista CifraX Original, o álbum Sessão de Estudo e três canções originais com cifras autorizadas. Artistas externos e cifras de terceiros só devem ser publicados com licença ou autorização.
- A sincronização é manual e aditiva: exclusões feitas localmente não são propagadas para a nuvem nesta versão. Nesta entrega, repertórios sincronizam associações com músicas do catálogo; cifras pessoais são sincronizadas separadamente.
- A pesquisa online exige internet; apenas resultados consultados anteriormente ficam em cache neste aparelho.
- O afinador por microfone ainda não está implementado.
- Testes automatizados não substituem validação em aparelhos reais, especialmente para áudio, metrônomo e conectividade.
