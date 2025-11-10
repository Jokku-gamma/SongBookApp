import 'package:flutter/material.dart';
import '../models/song.dart';
import '../theme/app_theme.dart';
import '../widgets/styled_container.dart';

class LyricsScreen extends StatefulWidget {
  final Song song;

  const LyricsScreen({Key? key, required this.song}) : super(key: key);

  @override
  State<LyricsScreen> createState() => _LyricsScreenState();
}

class _LyricsScreenState extends State<LyricsScreen> {
  bool _showTransliteration = false;

  @override
  Widget build(BuildContext context) {
    // Check if this song HAS transliteration available
    final bool hasTransliteration = widget.song.transliteratedLyrics.isNotEmpty;
    
    // Determine which text to show based on the toggle state
    final String titleToShow = _showTransliteration && widget.song.transliteratedTitle.isNotEmpty
        ? widget.song.transliteratedTitle
        : widget.song.songTitle;
        
    final String lyricsToShow = _showTransliteration && hasTransliteration
        ? widget.song.transliteratedLyrics
        : widget.song.lyrics;

    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: AppBar(
        title: Text("Song ${widget.song.songNumber}"),
        centerTitle: true,
        actions: [
          if (hasTransliteration)
            Center(
              child: Container(
                margin: const EdgeInsets.only(right: 16),
                padding: const EdgeInsets.symmetric(horizontal: 4),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: Colors.white.withOpacity(0.3),
                    width: 1,
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _buildToggleButton("Original", !_showTransliteration),
                    _buildToggleButton("Eng Script", _showTransliteration),
                  ],
                ),
              ),
            ),
        ],
      ),
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                children: [
                  // Title Section
                  StyledContainer(
                    useGradient: true,
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      children: [
                        // AnimatedSwitcher for smooth title transition
                        AnimatedSwitcher(
                          duration: const Duration(milliseconds: 300),
                          child: Text(
                            titleToShow,
                            key: ValueKey<String>(titleToShow), // Important for animation
                            style: AppTheme.headingLarge.copyWith(
                              color: Colors.white,
                              fontSize: 28,
                              height: 1.3,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ),
                        const SizedBox(height: 16),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            widget.song.sectionTitle,
                            style: AppTheme.bodyMedium.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  
                  // Lyrics Section
                  StyledContainer(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.music_note_rounded,
                              color: AppTheme.primaryColor,
                              size: 20,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              "Lyrics",
                              style: AppTheme.headingMedium.copyWith(
                                fontSize: 20,
                                color: AppTheme.primaryColor,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        // AnimatedSwitcher for smooth lyrics transition
                        AnimatedSwitcher(
                          duration: const Duration(milliseconds: 300),
                          layoutBuilder: (currentChild, previousChildren) {
                            return Stack(
                              alignment: Alignment.topCenter,
                              children: <Widget>[
                                ...previousChildren,
                                if (currentChild != null) currentChild,
                              ],
                            );
                          },
                          child: Text(
                            lyricsToShow.replaceAll('\\n', '\n'),
                            key: ValueKey<bool>(_showTransliteration),
                            style: AppTheme.bodyLarge.copyWith(
                              height: 1.8,
                              letterSpacing: 0.3,
                              fontSize: 18, // Slightly larger for better readability
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 40),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildToggleButton(String text, bool isActive) {
    return GestureDetector(
      onTap: () {
        setState(() {
          _showTransliteration = text == "Eng Script";
        });
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: isActive ? Colors.white : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          text,
          style: TextStyle(
            color: isActive ? AppTheme.primaryColor : Colors.white70,
            fontWeight: isActive ? FontWeight.bold : FontWeight.normal,
            fontSize: 13,
          ),
        ),
      ),
    );
  }
}