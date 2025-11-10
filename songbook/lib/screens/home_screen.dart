import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;
// Platform check
import 'package:flutter/foundation.dart' show kIsWeb;
// Plugins
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:provider/provider.dart';
// Web-specific (safe to import on mobile too if using universal_html)
import 'package:universal_html/html.dart' as html;

import '../providers/song_provider.dart';
import 'song_list_screen.dart';
import 'section_list_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({Key? key}) : super(key: key);

  // ====================================================
  // 🔧 PDF DOWNLOAD / EXPORT LOGIC
  // ====================================================
  Future<void> _downloadPdf(BuildContext context) async {
    const String pdfFileName = 'uesisongbook.pdf';
    const String assetPath = 'assets/$pdfFileName';

    try {
      ScaffoldMessenger.of(context).hideCurrentSnackBar();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Row(
            children: [
              SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                      strokeWidth: 2, color: Colors.white)),
              SizedBox(width: 16),
              Text("Preparing PDF for export..."),
            ],
          ),
          duration: Duration(seconds: 2),
        ),
      );

      final ByteData data = await rootBundle.load(assetPath);
      final Uint8List bytes = data.buffer.asUint8List();

      if (kIsWeb) {
        final blob = html.Blob([bytes], 'application/pdf');
        final url = html.Url.createObjectUrlFromBlob(blob);
        final anchor = html.document.createElement('a') as html.AnchorElement
          ..href = url
          ..style.display = 'none'
          ..download = pdfFileName;

        html.document.body!.children.add(anchor);
        anchor.click();
        html.document.body!.children.remove(anchor);
        html.Url.revokeObjectUrl(url);
      } else {
        final Directory tempDir = await getTemporaryDirectory();
        final String tempFilePath = '${tempDir.path}/$pdfFileName';
        final File tempFile = File(tempFilePath);
        await tempFile.writeAsBytes(bytes, flush: true);

        await Share.shareXFiles(
          [XFile(tempFilePath)],
          text: 'Here is the UESI Songbook PDF',
          subject: 'UESI Songbook',
        );
      }
    } catch (e) {
      debugPrint("ERROR EXPORTING PDF: $e");
      if (context.mounted) {
        ScaffoldMessenger.of(context).hideCurrentSnackBar();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("Could not export PDF.\nError: $e"),
            backgroundColor: Colors.redAccent,
            duration: const Duration(seconds: 4),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<SongProvider>(context);

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FC),
      body: SafeArea(
        child: provider.isLoading
            ? const Center(child: CircularProgressIndicator())
            : CustomScrollView(
                physics: const BouncingScrollPhysics(),
                slivers: [
                  // --- HEADER SECTION ---
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.all(24.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SizedBox(height: 10),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    "UESI",
                                    style: TextStyle(
                                      fontSize: 28,
                                      fontWeight: FontWeight.w900,
                                      color: Colors.indigo.shade900,
                                      letterSpacing: 1.1,
                                    ),
                                  ),
                                  Text(
                                    "Songbook",
                                    style: TextStyle(
                                      fontSize: 28,
                                      fontWeight: FontWeight.w300,
                                      color: Colors.blueGrey.shade800,
                                    ),
                                  ),
                                ],
                              ),
                              CircleAvatar(
                                radius: 24,
                                backgroundColor: Colors.indigo.shade50,
                                child: Icon(Icons.library_music_rounded,
                                    color: Colors.indigo.shade400),
                              )
                            ],
                          ),
                          const SizedBox(height: 32),
                          _buildSearchBar(context, provider),
                          const SizedBox(height: 32),
                          _buildAllSongsBanner(context, provider),
                          const SizedBox(height: 32),
                          Text(
                            "BROWSE BY LANGUAGE",
                            style: TextStyle(
                              color: Colors.blueGrey.shade400,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 1.2,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  // --- RESPONSIVE LANGUAGE TILES GRID ---
                  SliverPadding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    sliver: SliverGrid(
                      gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                        maxCrossAxisExtent: 200, // Adjust for desired tile width
                        mainAxisSpacing: 16,
                        crossAxisSpacing: 16,
                        childAspectRatio: 1.3, // Adjust for height
                      ),
                      delegate: SliverChildListDelegate(
                        [
                          _buildLanguageTile(context, provider, "Malayalam",
                              Icons.auto_stories, Colors.teal),
                          _buildLanguageTile(context, provider, "English",
                              Icons.menu_book_rounded, Colors.orange.shade800),
                          _buildLanguageTile(context, provider, "Hindi",
                              Icons.translate_rounded, Colors.pink.shade700),
                          _buildLanguageTile(context, provider, "Tamil",
                              Icons.record_voice_over, Colors.purple.shade700),
                        ],
                      ),
                    ),
                  ),

                  // --- EXTRAS FOOTER ---
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.all(24.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SizedBox(height: 24),
                          Text(
                            "EXTRAS",
                            style: TextStyle(
                              color: Colors.blueGrey.shade400,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 1.2,
                              fontSize: 12,
                            ),
                          ),
                          const SizedBox(height: 16),
                          _buildPdfDownloadCard(context),
                          const SizedBox(height: 24),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
      ),
    );
  }

  // ====================================================
  // 🧩 WIDGET BUILDERS
  // ====================================================

  Widget _buildSearchBar(BuildContext context, SongProvider provider) {
    return Material(
      elevation: 8,
      shadowColor: Colors.black.withOpacity(0.1),
      borderRadius: BorderRadius.circular(16),
      color: Colors.white,
      child: InkWell(
        onTap: () {
          Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => SongListScreen(
                  baseSongs: provider.getAllSongs(),
                  title: "Global Search",
                  autoFocusSearch: true,
                ),
              ));
        },
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
          child: Row(
            children: [
              Icon(Icons.search_rounded,
                  color: Colors.indigo.shade400, size: 26),
              const SizedBox(width: 16),
              Text(
                "Search by number or title...",
                style: TextStyle(color: Colors.blueGrey.shade300, fontSize: 16),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAllSongsBanner(BuildContext context, SongProvider provider) {
    return Material(
      elevation: 4,
      borderRadius: BorderRadius.circular(20),
      color: Colors.indigo,
      child: InkWell(
        onTap: () => _navTo(
            context,
            SongListScreen(
              baseSongs: provider.getAllSongs(),
              title: "All Songs",
            )),
        borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            gradient: LinearGradient(
              colors: [Colors.indigo.shade500, Colors.indigo.shade800],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.all_inclusive_rounded,
                    color: Colors.white, size: 28),
              ),
              const SizedBox(width: 20),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "ALL SONGS",
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.0,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    "Full Collection",
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              const Spacer(),
              Icon(Icons.arrow_forward_rounded,
                  color: Colors.white.withOpacity(0.5)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLanguageTile(BuildContext context, SongProvider provider,
      String language, IconData icon, Color color) {
    final int count = provider.getSongsByLanguage(language).length;

    return Material(
      color: color,
      elevation: 4,
      shadowColor: color.withOpacity(0.4),
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        onTap: () => _handleLanguageTap(context, provider, language),
        borderRadius: BorderRadius.circular(20),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [color.withOpacity(0.8), color],
            ),
          ),
          child: Stack(
            children: [
              Positioned(
                right: -15,
                bottom: -15,
                child: Icon(
                  icon,
                  size: 80,
                  color: Colors.white.withOpacity(0.15),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(icon, color: Colors.white, size: 24),
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          language,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          "$count songs",
                          style: TextStyle(
                            color: Colors.white.withOpacity(0.8),
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPdfDownloadCard(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.blueGrey.withOpacity(0.1),
            blurRadius: 15,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.red.shade50,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(Icons.picture_as_pdf_rounded,
                color: Colors.red.shade400, size: 28),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  "Original Songbook",
                  style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                      color: Color(0xFF2D3142)),
                ),
                const SizedBox(height: 4),
                Text(
                  "Download PDF version",
                  style: TextStyle(color: Colors.grey.shade600, fontSize: 14),
                ),
              ],
            ),
          ),
          Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: () => _downloadPdf(context),
              borderRadius: BorderRadius.circular(50),
              child: Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey.shade200),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.download_rounded,
                    color: Colors.indigo, size: 22),
              ),
            ),
          )
        ],
      ),
    );
  }

  void _handleLanguageTap(
      BuildContext context, SongProvider provider, String language) {
    final sections = provider.getSections(language);
    if (sections.length > 1) {
      _navTo(context, SectionListScreen(language: language));
    } else {
      _navTo(
          context,
          SongListScreen(
            baseSongs: provider.getSongsByLanguage(language),
            title: "$language Songs",
          ));
    }
  }

  void _navTo(BuildContext context, Widget page) {
    Navigator.push(context, MaterialPageRoute(builder: (context) => page));
  }
}