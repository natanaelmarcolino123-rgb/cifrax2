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
    return Repertoire(
      id: json['id'] as String,
      name: json['name'] as String,
      songIds: (json['songIds'] as List<dynamic>? ?? const [])
          .whereType<String>()
          .toList(),
    );
  }
}
