class Song {
  final int songNumber;
  final String language;
  final String sectionTitle;
  final String songTitle;
  final String lyrics;
  // New fields for transliteration (Manglish, Tanglish, etc.)
  final String transliteratedTitle;
  final String transliteratedLyrics;

  Song({
    required this.songNumber,
    required this.language,
    required this.sectionTitle,
    required this.songTitle,
    required this.lyrics,
    required this.transliteratedTitle,
    required this.transliteratedLyrics,
  });

  factory Song.fromJson(Map<String, dynamic> json) {
    return Song(
      songNumber: json['song_number'] as int? ?? 0,
      language: json['language'] as String? ?? 'Unknown',
      sectionTitle: json['section_title'] as String? ?? 'General',
      songTitle: json['song_title'] as String? ?? 'Untitled',
      lyrics: json['lyrics'] as String? ?? '',
      // Map specific JSON keys to generic model fields
      transliteratedTitle: json['manglish_title'] as String? ?? 
                           json['tanglish_title'] as String? ?? '', 
      transliteratedLyrics: json['manglish_lyrics'] as String? ?? 
                            json['tanglish_lyrics'] as String? ?? '',
    );
  }
}