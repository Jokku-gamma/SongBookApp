import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/song_provider.dart';
import '../theme/app_theme.dart';
import 'song_list_screen.dart';

class SectionListScreen extends StatelessWidget {
  final String language;

  const SectionListScreen({Key? key, required this.language}) : super(key: key);

  // Get language-specific theme color
  Color _getThemeColor() {
    switch (language) {
      case "Malayalam":
        return const Color(0xFF00897B);
      case "English":
        return const Color(0xFF1E88E5);
      case "Hindi":
        return const Color(0xFFE53935);
      case "Tamil":
        return const Color(0xFF8E24AA);
      default:
        return AppTheme.primaryColor;
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<SongProvider>(context, listen: false);
    final sections = provider.getSections(language);
    final themeColor = _getThemeColor();

    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          // 1. Custom App Bar
          SliverAppBar(
            expandedHeight: 120.0,
            floating: false,
            pinned: true,
            backgroundColor: themeColor,
            elevation: 0,
            flexibleSpace: FlexibleSpaceBar(
              title: Text(language,
                  style: const TextStyle(
                      fontWeight: FontWeight.w800, letterSpacing: 1.1)),
              centerTitle: true,
              background: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topRight,
                    end: Alignment.bottomLeft,
                    colors: [themeColor, themeColor.withOpacity(0.7)],
                  ),
                ),
                child: Align(
                  alignment: Alignment.bottomRight,
                  child: Transform.translate(
                    offset: const Offset(30, 30),
                    child: Icon(Icons.library_music,
                        size: 150, color: Colors.white.withOpacity(0.1)),
                  ),
                ),
              ),
            ),
          ),

          // 2. "All Songs" Quick Access Card
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 20, 16, 10),
              child: Material(
                elevation: 4,
                shadowColor: themeColor.withOpacity(0.2),
                borderRadius: BorderRadius.circular(16),
                color: Colors.white,
                child: InkWell(
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => SongListScreen(
                        baseSongs: provider.getSongsByLanguage(language),
                        title: "All $language Songs",
                      ),
                    ),
                  ),
                  borderRadius: BorderRadius.circular(16),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 20, vertical: 16),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                          color: themeColor.withOpacity(0.1), width: 1),
                    ),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                              color: themeColor.withOpacity(0.1),
                              shape: BoxShape.circle),
                          child: Icon(Icons.all_inclusive,
                              color: themeColor, size: 24),
                        ),
                        const SizedBox(width: 16),
                        Text(
                          "View Complete Collection",
                          style: TextStyle(
                              color: Colors.blueGrey.shade800,
                              fontSize: 16,
                              fontWeight: FontWeight.w700),
                        ),
                        const Spacer(),
                        Icon(Icons.arrow_forward_ios_rounded,
                            color: Colors.blueGrey.shade200, size: 16),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),

          // 3. Section Header
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
              child: Text(
                "CATEGORIES",
                style: AppTheme.bodyMedium.copyWith(
                    color: AppTheme.secondaryText,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.2),
              ),
            ),
          ),

          // 4. --- RESPONSIVE GRID (FIXED OVERFLOW) ---
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            sliver: SliverGrid(
              gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                maxCrossAxisExtent: 180,
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                childAspectRatio: 0.75, // Made cards taller to show more content
              ),
              delegate: SliverChildBuilderDelegate(
                (context, index) {
                  final sectionTitle = sections[index];
                  final sectionSongs =
                      provider.getSongsBySection(language, sectionTitle);
                  final String rangeText = sectionSongs.isNotEmpty
                      ? "Songs ${sectionSongs.first.songNumber} - ${sectionSongs.last.songNumber}"
                      : "";

                  return Material(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    elevation: 1.5,
                    shadowColor: Colors.black.withOpacity(0.05),
                    child: InkWell(
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => SongListScreen(
                            baseSongs: sectionSongs,
                            title: sectionTitle,
                          ),
                        ),
                      ),
                      borderRadius: BorderRadius.circular(16),
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Icon
                            Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: themeColor.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Icon(Icons.folder_open_rounded,
                                  size: 24, color: themeColor),
                            ),
                            const SizedBox(height: 8),
                            // Text Content with Expanded
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  // Title in ScrollView to handle overflow
                                  Expanded(
                                    child: SingleChildScrollView(
                                      physics: const BouncingScrollPhysics(),
                                      child: Text(
                                        sectionTitle,
                                        style: AppTheme.bodyLarge.copyWith(
                                          fontWeight: FontWeight.w600,
                                          fontSize: 13,
                                          height: 1.3,
                                          color: AppTheme.primaryText,
                                        ),
                                      ),
                                    ),
                                  ),
                                  // Song Range at bottom
                                  Container(
                                    margin: const EdgeInsets.only(top: 8),
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 6,
                                      vertical: 2,
                                    ),
                                    decoration: BoxDecoration(
                                      color: themeColor.withOpacity(0.1),
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                    child: Text(
                                      rangeText,
                                      style: AppTheme.bodyMedium.copyWith(
                                        color: themeColor,
                                        fontSize: 10,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
                childCount: sections.length,
              ),
            ),
          ),
          const SliverPadding(padding: EdgeInsets.only(bottom: 40)),
        ],
      ),
    );
  }
}