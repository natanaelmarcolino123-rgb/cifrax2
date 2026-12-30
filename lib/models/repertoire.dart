class Repertoire {
  const Repertoire({
    required this.id,
    required this.name,
    required this.songIds,
  });

  final String id;
  final String name;
  final List<String> songIds;

  Repertoire copyWith({String? name, List<String>? songIds}) {
    return Repertoire(
      id: id,
      name: name ?? this.name,
      songIds: songIds ?? this.songIds,
    );
  }

  Map<String, Object?> toJson() => {
        'id': id,
        'name': name,
        'songIds': songIds,
      };

  factory Repertoire.fromJson(Map<String, dynamic> json) {
    final rawSongIds = json['songIds'];
    final songIds = rawSongIds is List
        ? rawSongIds.whereType<String>().toList()
        : <String>[];
    final id = json['id'];
    final name = json['name'];
    return Repertoire(
      id: id is String ? id : '',
      name: name is String ? name : 'Repertório sem nome',
      songIds: songIds,
    );
  }
}
