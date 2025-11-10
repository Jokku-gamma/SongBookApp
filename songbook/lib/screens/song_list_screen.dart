import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/song.dart';
import '../providers/song_provider.dart';
import '../theme/app_theme.dart';
import 'lyrics_screen.dart';

class SongListScreen extends StatefulWidget {
  final List<Song> baseSongs;
  final String title;
  final bool autoFocusSearch;

  const SongListScreen({
    Key? key,
    required this.baseSongs,
    required this.title,
    this.autoFocusSearch = false,
  }) : super(key: key);

  @override
  State<SongListScreen> createState() => _SongListScreenState();
}

class _SongListScreenState extends State<SongListScreen> {
  String _searchQuery = "";
  final TextEditingController _searchController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<SongProvider>(context, listen: false);
    final displayList = provider.searchSongs(widget.baseSongs, _searchQuery);

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            // 1. Custom Minimal Header & Search
            Container(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
              decoration: BoxDecoration(
                color: Colors.white,
                boxShadow: [
                  BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 15, offset: const Offset(0, 5)),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Back button and Title row
                  Row(
                    children: [
                      IconButton(
                        onPressed: () => Navigator.pop(context),
                        icon: const Icon(Icons.arrow_back_ios_new_rounded, color: AppTheme.primaryText, size: 20),
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Text(
                          widget.title,
                          style: AppTheme.headingMedium.copyWith(fontSize: 22),
                          maxLines: 1, overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      Text(
                        "${displayList.length} songs",
                        style: AppTheme.bodyMedium.copyWith(color: AppTheme.subtleText),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  // Floating-style Search Bar
                  TextField(
                    controller: _searchController,
                    autofocus: widget.autoFocusSearch,
                    style: AppTheme.bodyLarge,
                    decoration: InputDecoration(
                      filled: true,
                      fillColor: const Color(0xFFF5F7FA),
                      hintText: "Search by number or title...",
                      hintStyle: TextStyle(color: Colors.grey.shade500),
                      prefixIcon: const Icon(Icons.search_rounded, color: AppTheme.primaryColor),
                      suffixIcon: _searchQuery.isNotEmpty
                          ? IconButton(
                              icon: const Icon(Icons.cancel_rounded, color: Colors.grey),
                              onPressed: () => setState(() { _searchController.clear(); _searchQuery = ""; }),
                            )
                          : null,
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                      contentPadding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                    onChanged: (val) => setState(() => _searchQuery = val),
                  ),
                ],
              ),
            ),

            // 2. The Song List (Clean Playlist Style)
            Expanded(
              child: displayList.isEmpty
                  ? _buildEmptyState()
                  : ListView.builder(
                      controller: _scrollController,
                      physics: const BouncingScrollPhysics(),
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      itemCount: displayList.length,
                      itemBuilder: (context, index) {
                        final song = displayList[index];
                        return _buildSongTile(song, context);
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSongTile(Song song, BuildContext context) {
    return InkWell(
      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => LyricsScreen(song: song))),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        child: Row(
          children: [
            // Distinctive Number Design
            Container(
              width: 40,
              height: 40,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: AppTheme.primaryColor.withOpacity(0.08),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                "${song.songNumber}",
                style: TextStyle(color: AppTheme.primaryColor, fontWeight: FontWeight.w800, fontSize: 16),
              ),
            ),
            const SizedBox(width: 16),
            // Title and Section
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    song.songTitle,
                    style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 16, color: AppTheme.primaryText),
                    maxLines: 1, overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    song.sectionTitle.toUpperCase(),
                    style: TextStyle(color: AppTheme.secondaryText, fontSize: 11, fontWeight: FontWeight.bold, letterSpacing: 0.5),
                    maxLines: 1, overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            Icon(Icons.chevron_right_rounded, color: Colors.grey.shade300, size: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.music_off_rounded, size: 80, color: Colors.grey.shade300),
          const SizedBox(height: 16),
          Text("No songs match your search", style: TextStyle(color: Colors.grey.shade600, fontSize: 16)),
        ],
      ),
    );
  }
}