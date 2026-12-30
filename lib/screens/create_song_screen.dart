import 'package:flutter/material.dart';
import '../models/song.dart';

class CreateSongScreen extends StatefulWidget {
  const CreateSongScreen({super.key, this.initialSong});

  final Song? initialSong;

  @override
  State<CreateSongScreen> createState() => _CreateSongScreenState();
}

class _CreateSongScreenState extends State<CreateSongScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _artistController = TextEditingController();
  final _contentController = TextEditingController();

  static const _keys = <String>[
    'C', 'Cm', 'C#', 'C#m', 'D', 'Dm', 'Eb', 'Ebm',
    'E', 'Em', 'F', 'Fm', 'F#', 'F#m', 'G', 'Gm',
    'Ab', 'Abm', 'A', 'Am', 'Bb', 'Bbm', 'B', 'Bm',
  ];

  String _key = 'G';
  bool get _isEditing => widget.initialSong != null;

  @override
  void initState() {
    super.initState();
    final song = widget.initialSong;
    if (song != null) {
      _titleController.text = song.title;
      _artistController.text = song.artist == 'Minha cifra' ? '' : song.artist;
      _contentController.text = song.content;
      _key = _keys.contains(song.key) ? song.key : 'C';
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _artistController.dispose();
    _contentController.dispose();
    super.dispose();
  }

  void _saveSong() {
    if (!_formKey.currentState!.validate()) return;

    final previous = widget.initialSong;
    final title = _titleController.text.trim();
    final artist = _artistController.text.trim();
    final song = Song(
      id: previous?.id ??
          'custom-' + DateTime.now().microsecondsSinceEpoch.toString(),
      title: title,
      artist: artist.isEmpty ? 'Minha cifra' : artist,
      key: _key,
      content: _contentController.text.trim(),
      isCustom: true,
    );

    Navigator.of(context).pop(song);
  }

  @override
  Widget build(BuildContext context) {
    final accent = Theme.of(context).colorScheme.primary;

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Editar minha cifra' : 'Criar minha cifra'),
        actions: [
          TextButton.icon(
            key: const Key('save-custom-song'),
            onPressed: _saveSong,
            icon: const Icon(Icons.check),
            label: Text(_isEditing ? 'Atualizar' : 'Salvar'),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
          children: [
            Text(
              _isEditing ? 'Ajuste sua cifra.' : 'Sua música, do seu jeito.',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 8),
            Text(
              'Organize letra e acordes. A cifra ficará salva neste aparelho.',
              style: TextStyle(color: Colors.white.withValues(alpha: 0.68)),
            ),
            const SizedBox(height: 24),
            TextFormField(
              key: const Key('song-title'),
              controller: _titleController,
              textCapitalization: TextCapitalization.sentences,
              maxLength: 70,
              decoration: const InputDecoration(
                labelText: 'Nome da música',
                hintText: 'Ex.: Minha canção',
                prefixIcon: Icon(Icons.music_note),
                border: OutlineInputBorder(),
              ),
              validator: (value) =>
                  value == null || value.trim().isEmpty
                      ? 'Informe o nome da música.'
                      : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              key: const Key('song-artist'),
              controller: _artistController,
              textCapitalization: TextCapitalization.words,
              maxLength: 70,
              decoration: const InputDecoration(
                labelText: 'Artista (opcional)',
                hintText: 'Ex.: Nome do artista',
                prefixIcon: Icon(Icons.person_outline),
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 8),
            InputDecorator(
              decoration: const InputDecoration(
                labelText: 'Tom original',
                prefixIcon: Icon(Icons.music_note_outlined),
                border: OutlineInputBorder(),
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  value: _key,
                  isExpanded: true,
                  items: _keys
                      .map((key) => DropdownMenuItem(
                            value: key,
                            child: Text(key),
                          ))
                      .toList(),
                  onChanged: (value) =>
                      setState(() => _key = value ?? _key),
                ),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              'Letra e acordes',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
            ),
            const SizedBox(height: 8),
            TextFormField(
              key: const Key('song-content'),
              controller: _contentController,
              minLines: 12,
              maxLines: 24,
              maxLength: 6000,
              keyboardType: TextInputType.multiline,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                hintText: '[Intro]\nG  D  Em  C\n\n[Verso]\nG                 D\nEscreva sua letra aqui',
                helperText: 'Coloque os acordes em linhas próprias, acima da letra.',
                alignLabelWithHint: true,
                border: OutlineInputBorder(),
              ),
              validator: (value) =>
                  value == null || value.trim().isEmpty
                      ? 'Adicione a letra ou a sequência de acordes.'
                      : null,
            ),
            const SizedBox(height: 18),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.lightbulb_outline, color: accent),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Use espaços para organizar os acordes. Exemplo: G  D  Em  C. Depois, você poderá mudar o tom, escolher o capotraste e ativar a rolagem automática.',
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.68),
                      height: 1.4,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: _saveSong,
              icon: Icon(_isEditing ? Icons.save_as_outlined : Icons.save_outlined),
              label: Text(_isEditing ? 'Salvar alterações' : 'Salvar cifra'),
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(54),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
