import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:flutter/material.dart';
import 'package:fuzzy/fuzzy.dart'; // Import the fuzzy package
import '../models/song.dart';

class SongProvider with ChangeNotifier {
  List<Song> _allSongs = [];
  bool _isLoading = true;

  bool get isLoading => _isLoading;

  SongProvider() {
    loadSongs();
  }

  Future<void> loadSongs() async {
    try {
      final String response = await rootBundle.loadString('assets/uesi_songs.json');
      final data = json.decode(response);
      _allSongs = (data['songs'] as List).map((i) => Song.fromJson(i)).toList();
      _allSongs.sort((a, b) => a.songNumber.compareTo(b.songNumber));
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      debugPrint("Error loading songs: $e");
      _isLoading = false;
      notifyListeners();
    }
  }

  List<Song> getAllSongs() => _allSongs;

  List<String> getSections(String language) {
    return _allSongs
        .where((s) => s.language.toLowerCase() == language.toLowerCase())
        .map((s) => s.sectionTitle)
        .toSet()
        .toList()
        ..sort();
  }

  List<Song> getSongsByLanguage(String language) {
    return _allSongs
        .where((s) => s.language.toLowerCase() == language.toLowerCase())
        .toList();
  }

  List<Song> getSongsBySection(String language, String section) {
    return _allSongs.where((s) =>
        s.language.toLowerCase() == language.toLowerCase() &&
        s.sectionTitle.toLowerCase() == section.toLowerCase()
    ).toList();
  }

  // --- SMARTER, TYPO-TOLERANT SEARCH ---
  List<Song> searchSongs(List<Song> sourceList, String query) {
    if (query.isEmpty) return sourceList;
    final lowerQuery = query.toLowerCase().trim();

    // 1. FAST PATH: Number Search (Exact start match)
    if (RegExp(r'^\d+').hasMatch(lowerQuery)) {
       return sourceList.where((s) => s.songNumber.toString().startsWith(lowerQuery)).toList();
    }

    // 2. SMART TITLE SEARCH (Starts-with & Word-starts-with)
    // This is much better than just '.contains()'.
    final directMatches = sourceList.where((song) {
      final title = song.songTitle.toLowerCase();
      final transTitle = song.transliteratedTitle.toLowerCase();

      // Check if title STARTS with query (Highest Priority)
      if (title.startsWith(lowerQuery) || transTitle.startsWith(lowerQuery)) {
        return true;
      }

      // Check if ANY WORD in the title starts with query
      // e.g., query "yeshu" matches "Ente Yeshu Nallavan"
      bool wordMatch(String text) {
        return text.split(' ').any((word) => word.startsWith(lowerQuery));
      }

      if (wordMatch(title) || wordMatch(transTitle)) {
        return true;
      }

      return false;
    }).toList();

    // If we found good direct matches, return them immediately.
    if (directMatches.isNotEmpty) {
      return directMatches;
    }

    // 3. FUZZY SEARCH (Fallback for typos)
    // If direct matches failed, maybe they made a typo?
    // We use the 'fuzzy' package to find close matches.
    final fuse = Fuzzy<Song>(
      sourceList,
      options: FuzzyOptions(
        keys: [
          WeightedKey(name: 'songTitle', getter: (s) => s.songTitle, weight: 1.0),
          WeightedKey(name: 'transliteratedTitle', getter: (s) => s.transliteratedTitle, weight: 1.0),
        ],
        threshold: 0.4, // Adjust tolerance (0.0 is exact match, 1.0 matches everything)
      ),
    );

    final result = fuse.search(query);
    return result.map((r) => r.item).toList();
  }
}