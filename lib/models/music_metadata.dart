class MusicArtist {
  const MusicArtist({
    required this.id,
    required this.name,
    this.type = '',
    this.country = '',
    this.disambiguation = '',
  });

  final String id;
  final String name;
  final String type;
  final String country;
  final String disambiguation;

  Uri get sourceUri => Uri.https('musicbrainz.org', '/artist/' + id);

  factory MusicArtist.fromJson(Map<String, dynamic> json) {
    String value(String key) => json[key] is String ? json[key] as String : '';
    return MusicArtist(
      id: value('id'),
      name: value('name'),
      type: value('type'),
      country: value('country'),
      disambiguation: value('disambiguation'),
    );
  }
}

class MusicRecording {
  const MusicRecording({
    required this.id,
    required this.title,
    required this.artist,
    this.releaseDate = '',
    this.releaseTitle = '',
    this.disambiguation = '',
  });

  final String id;
  final String title;
  final String artist;
  final String releaseDate;
  final String releaseTitle;
  final String disambiguation;

  Uri get sourceUri => Uri.https('musicbrainz.org', '/recording/' + id);

  factory MusicRecording.fromJson(Map<String, dynamic> json) {
    final credits = json['artist-credit'];
    final artistParts = <String>[];
    if (credits is List) {
      for (final item in credits) {
        if (item is! Map) continue;
        final credit = Map<String, dynamic>.from(item);
        final artistValue = credit['artist'];
        final artist = artistValue is Map
            ? Map<String, dynamic>.from(artistValue)
            : <String, dynamic>{};
        final name = credit['name'] is String
            ? credit['name'] as String
            : artist['name'] is String
                ? artist['name'] as String
                : '';
        final joinPhrase =
            credit['joinphrase'] is String ? credit['joinphrase'] as String : '';
        if (name.isNotEmpty) artistParts.add(name + joinPhrase);
      }
    }

    final releases = json['releases'];
    var releaseTitle = '';
    if (releases is List && releases.isNotEmpty && releases.first is Map) {
      final first = Map<String, dynamic>.from(releases.first as Map);
      if (first['title'] is String) releaseTitle = first['title'] as String;
    }

    String value(String key) => json[key] is String ? json[key] as String : '';
    return MusicRecording(
      id: value('id'),
      title: value('title'),
      artist: artistParts.join().trim(),
      releaseDate: value('first-release-date'),
      releaseTitle: releaseTitle,
      disambiguation: value('disambiguation'),
    );
  }
}


class MusicReleaseGroup {
  const MusicReleaseGroup({
    required this.id,
    required this.title,
    this.primaryType = '',
    this.firstReleaseDate = '',
    this.secondaryTypes = const <String>[],
  });

  final String id;
  final String title;
  final String primaryType;
  final String firstReleaseDate;
  final List<String> secondaryTypes;

  Uri get sourceUri =>
      Uri.https('musicbrainz.org', '/release-group/' + id);

  factory MusicReleaseGroup.fromJson(Map<String, dynamic> json) {
    String value(String key) =>
        json[key] is String ? json[key] as String : '';
    final types = json['secondary-types'];
    return MusicReleaseGroup(
      id: value('id'),
      title: value('title'),
      primaryType: value('primary-type'),
      firstReleaseDate: value('first-release-date'),
      secondaryTypes: types is List
          ? types.whereType<String>().toList(growable: false)
          : const <String>[],
    );
  }
}
