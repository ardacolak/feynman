import 'package:flutter/material.dart';
import 'package:ogrenme_ui_clone/features/home/presentation/widgets/bottom_nav.dart';
import 'package:ogrenme_ui_clone/localization/app_strings.dart';
import 'package:ogrenme_ui_clone/profile_screen.dart';
import 'package:ogrenme_ui_clone/screens/progress/progress_screen.dart';

enum WorkThumbnailType { book, emoji }

class LibraryWork {
  final String title;
  final DateTime dateTime;
  final WorkThumbnailType thumbnailType;
  final bool playable;

  const LibraryWork({
    required this.title,
    required this.dateTime,
    required this.thumbnailType,
    required this.playable,
  });
}

class LibraryScreen extends StatelessWidget {
  const LibraryScreen({super.key});

  static final List<LibraryWork> _works = [
    LibraryWork(
      title: 'HyperBoard Geli\u015ftirici Rehberi',
      dateTime: DateTime.utc(2026, 3, 5, 1, 55),
      thumbnailType: WorkThumbnailType.book,
      playable: true,
    ),
    LibraryWork(
      title: 'Welcome to Feynman AI: Your S...',
      dateTime: DateTime.utc(2024, 11, 9, 21, 8),
      thumbnailType: WorkThumbnailType.emoji,
      playable: true,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final mq = MediaQuery.of(context);
    return Scaffold(
      backgroundColor: const Color(0xFFFFFEFF),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            children: [
              const SizedBox(height: 14),
              const _HeaderRow(),
              const SizedBox(height: 22),
              const _SearchBar(),
              const SizedBox(height: 18),
              for (int i = 0; i < _works.length; i++) ...[
                _WorkCard(work: _works[i], itemKey: Key('libraryItem$i')),
                if (i != _works.length - 1) const SizedBox(height: 16),
              ],
              const Spacer(),
            ],
          ),
        ),
      ),
      bottomNavigationBar: ThemedBottomDockNav(
        safeBottom: mq.padding.bottom,
        introT: 1,
        initialIndex: 1,
        onTabSelected: (index) {
          if (index == 0) {
            Navigator.of(context).pop();
          } else if (index == 3) {
            Navigator.of(context).pushReplacement(
              PageRouteBuilder(
                transitionDuration: const Duration(milliseconds: 300),
                reverseTransitionDuration: const Duration(milliseconds: 220),
                pageBuilder: (_, __, ___) => const ProgressScreen(),
                transitionsBuilder: (_, animation, __, child) {
                  final curved = CurvedAnimation(
                    parent: animation,
                    curve: Curves.easeOutCubic,
                    reverseCurve: Curves.easeInCubic,
                  );
                  return FadeTransition(
                    opacity: curved,
                    child: SlideTransition(
                      position: Tween<Offset>(
                        begin: const Offset(0, 0.022),
                        end: Offset.zero,
                      ).animate(curved),
                      child: child,
                    ),
                  );
                },
              ),
            );
          } else if (index == 4) {
            Navigator.of(context).pushReplacement(
              PageRouteBuilder(
                transitionDuration: const Duration(milliseconds: 300),
                reverseTransitionDuration: const Duration(milliseconds: 220),
                pageBuilder: (_, __, ___) => const ProfileScreen(),
                transitionsBuilder: (_, animation, __, child) {
                  final curved = CurvedAnimation(
                    parent: animation,
                    curve: Curves.easeOutCubic,
                    reverseCurve: Curves.easeInCubic,
                  );
                  return FadeTransition(
                    opacity: curved,
                    child: SlideTransition(
                      position: Tween<Offset>(
                        begin: const Offset(0, 0.022),
                        end: Offset.zero,
                      ).animate(curved),
                      child: child,
                    ),
                  );
                },
              ),
            );
          }
        },
      ),
    );
  }
}

class _HeaderRow extends StatelessWidget {
  const _HeaderRow();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            AppStrings.of(context, 'my_library'),
            style: const TextStyle(
              fontSize: 42,
              fontWeight: FontWeight.w900,
              color: Color(0xFF0F1116),
              height: 1.02,
            ),
          ),
        ),
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const Icon(Icons.folder, size: 30, color: Color(0xFF6466E9)),
            const SizedBox(width: 6),
            Text(
              AppStrings.of(context, 'all_notes'),
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w700,
                color: Color(0xFF20232B),
                height: 1.05,
              ),
            ),
            const SizedBox(width: 4),
            const Icon(Icons.keyboard_arrow_down_rounded,
                size: 28, color: Color(0xFF20232B)),
          ],
        ),
      ],
    );
  }
}

class _SearchBar extends StatelessWidget {
  const _SearchBar();

  @override
  Widget build(BuildContext context) {
    return Container(
      key: const Key('librarySearch'),
      height: 62,
      padding: const EdgeInsets.symmetric(horizontal: 18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFFA7ADBB), width: 2.6),
      ),
      child: const Row(
        children: [
          Icon(Icons.search_rounded, color: Color(0xFF9CA2AF), size: 38),
          SizedBox(width: 8),
          Expanded(
            child: Text(
              'Search your notes...',
              style: TextStyle(
                color: Color(0xFF9EA4B1),
                fontSize: 20,
                fontWeight: FontWeight.w500,
                height: 1.0,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _WorkCard extends StatelessWidget {
  final LibraryWork work;
  final Key? itemKey;
  const _WorkCard({required this.work, this.itemKey});

  String _formatDate(DateTime date) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    final month = months[date.month - 1];
    final day = date.day.toString().padLeft(2, '0');
    final hour = date.hour.toString().padLeft(2, '0');
    final minute = date.minute.toString().padLeft(2, '0');
    return '$month $day ${date.year}, $hour:$minute';
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      key: itemKey,
      height: 114,
      child: Stack(
        children: [
          Positioned(
            left: 0,
            right: 0,
            top: 5,
            bottom: 0,
            child: Container(
              decoration: BoxDecoration(
                color: const Color(0xFF393C41),
                borderRadius: BorderRadius.circular(22),
              ),
            ),
          ),
          Positioned(
            left: 4,
            right: 0,
            top: 0,
            bottom: 4,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(22),
                border: Border.all(color: const Color(0xFF33353A), width: 2.2),
              ),
              child: Row(
                children: [
                  _WorkThumb(type: work.thumbnailType),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          work.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w800,
                            color: Color(0xFF0E1117),
                            height: 1.04,
                          ),
                        ),
                        const SizedBox(height: 7),
                        Text(
                          _formatDate(work.dateTime),
                          style: const TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w500,
                            color: Color(0xFF666D7A),
                            height: 1.0,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (work.playable) ...[
                    const SizedBox(width: 8),
                    const Icon(
                      Icons.play_arrow_rounded,
                      size: 38,
                      color: Color(0xFF2F3137),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _WorkThumb extends StatelessWidget {
  final WorkThumbnailType type;
  const _WorkThumb({required this.type});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 52,
      height: 52,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFA2A9B6), width: 1.8),
      ),
      child: Center(
        child: type == WorkThumbnailType.book
            ? Container(
                width: 28,
                height: 32,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(6),
                  gradient: const LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Color(0xFF5AD7FF), Color(0xFF2878FF)],
                  ),
                ),
                child: const Icon(
                  Icons.menu_book_rounded,
                  size: 18,
                  color: Colors.white,
                ),
              )
            : const Text(
                '\u{1F914}',
                style: TextStyle(fontSize: 28, height: 1),
              ),
      ),
    );
  }
}
