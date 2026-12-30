class Song {
  const Song({
    required this.id,
    required this.title,
    required this.artist,
    required this.key,
    required this.content,
    this.isCustom = false,
  });

  final String id;
  final String title;
  final String artist;
  final String key;
  final String content;
  final bool isCustom;

  Map<String, Object?> toJson() => {
        'id': id,
        'title': title,
        'artist': artist,
        'key': key,
        'content': content,
        'isCustom': isCustom,
      };

  factory Song.fromJson(Map<String, dynamic> json) {
    return Song(
      id: json['id'] as String,
      title: json['title'] as String,
      artist: json['artist'] as String? ?? 'Minha cifra',
      key: json['key'] as String? ?? 'C',
      content: json['content'] as String? ?? '',
      isCustom: json['isCustom'] as bool? ?? true,
    );
  }
}
