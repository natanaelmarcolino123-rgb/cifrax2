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
    String stringValue(String key, String fallback) {
      final value = json[key];
      return value is String ? value : fallback;
    }

    return Song(
      id: stringValue('id', ''),
      title: stringValue('title', 'Sem título'),
      artist: stringValue('artist', 'Minha cifra'),
      key: stringValue('key', 'C'),
      content: stringValue('content', ''),
      isCustom: json['isCustom'] is bool ? json['isCustom'] as bool : true,
    );
  }
}
