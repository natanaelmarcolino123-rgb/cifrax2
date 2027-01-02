# CifraX 0.9.0

Aplicativo Flutter para violão, com identidade visual em grafite, violeta e ciano. O CifraX combina uma biblioteca local, ferramentas de estudo e um catálogo online controlado por publicação e autorização de conteúdo.

## O que já existe

- Tela inicial reformulada com atalhos de estudo, catálogo em destaque e identidade visual atualizada.
- Afinador em tempo real por microfone para violão/guitarra, ukulele e baixo, com leitura em Hz, cents e detecção de acordes.
- Busca local por título e artista, sem diferenciar acentos.
- Busca no catálogo CifraX e descoberta de músicas/artistas por metadados MusicBrainz.
- Perfil de artista com discografia paginada, lista de gravações, álbuns, EPs, singles e faixas por lançamento.
- Área dedicada à Harpa Cristã, com pesquisa por número ou título dos hinos publicados no catálogo autorizado.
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

## Catálogo, artistas, Harpa Cristã e direitos autorais

A aba **Artistas** pesquisa metadados musicais no MusicBrainz. Ao abrir um artista, o app exibe gravações, discografia, álbuns, EPs, singles e faixas por lançamento, com paginação. Ao tocar em uma faixa, o CifraX procura uma cifra publicada e autorizada em seu próprio catálogo; quando não existe, informa que a cifra ainda não está cadastrada. O MusicBrainz fornece metadados, não letras nem cifras. Consulte a [documentação da API MusicBrainz](https://musicbrainz.org/doc/MusicBrainz_API) e respeite o limite de uma requisição por segundo e os termos do serviço, especialmente antes de qualquer uso comercial.

A aba **Harpa Cristã** é uma coleção separada, pesquisável por número ou título. O registro da coleção já existe no banco; hinos só aparecem quando seus metadados e eventuais letras/cifras forem adicionados com direitos verificados. O app não copia o conteúdo do hinário nem de outros aplicativos. Consulte também o [site oficial da Harpa Cristã](https://www.harpacrista.com.br/).

O catálogo CifraX consulta apenas artistas e músicas publicados no banco. Uma cifra só aparece publicamente quando estiver marcada como autorizada e publicada. Músicas sem cifra aprovada podem aparecer como metadados, sem exibir letra ou cifra protegida. O projeto não deve copiar letras ou cifras de sites sem licença ou autorização.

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

Com Flutter 3.11 ou superior e Android 9 (API 28) ou superior para o afinador:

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

- O catálogo local contém composições originais do CifraX, com letras e cifras demonstrativas. A busca de metadados externos usa MusicBrainz; ela não fornece letras/cifras. A coleção Harpa Cristã está cadastrada, mas ainda depende de registros de hinos com direitos verificados.
- A sincronização é manual e aditiva: exclusões feitas localmente não são propagadas para a nuvem nesta versão. Nesta entrega, repertórios sincronizam associações com músicas do catálogo; cifras pessoais são sincronizadas separadamente.
- A pesquisa online exige internet; apenas resultados consultados anteriormente ficam em cache neste aparelho.
- O afinador usa `pitch_kit` e requer Android 9 (API 28) ou superior; a permissão do microfone é solicitada pelo sistema e a detecção é encerrada ao sair da tela.
- Testes automatizados não substituem validação em aparelhos reais, especialmente para áudio, metrônomo e conectividade.


## Afinador

O afinador usa análise de áudio em tempo real no próprio aparelho. Suporta afinação padrão de violão/guitarra, ukulele e baixo, exibe nota, frequência e desvio em cents, destaca a corda mais próxima e reconhece acordes compatíveis. A tela solicita acesso ao microfone e o componente encerra a captura quando é fechado. Consulte a licença Apache-2.0 e a documentação do [pitch_kit](https://pub.dev/packages/pitch_kit).

## Conteúdo musical e publicação

As composições marcadas como **CifraX Original** foram escritas para a biblioteca de demonstração. Artistas e gravações externas são metadados; isso não significa que suas letras ou cifras estejam disponíveis. Para exibir material de terceiros no catálogo público, o CifraX exige autorização/licença verificada e publicação aprovada. Letras licenciadas e cifras autorizadas são fontes distintas: uma API de letras não concede automaticamente direitos sobre arranjos de acordes.
