part of '../../screens/library_screen.dart';

class _EmptyLibraryState extends StatelessWidget {
  final bool isSearchActive;
  final String query;

  const _EmptyLibraryState({
    this.isSearchActive = false,
    this.query = '',
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        width: double.infinity,
        constraints: const BoxConstraints(maxWidth: 460),
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 28),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: const Color(0xFFD8DDE8), width: 2),
          gradient: const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFFFFFFF), Color(0xFFF5F8FF)],
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              isSearchActive
                  ? Icons.search_off_rounded
                  : Icons.library_books_outlined,
              size: 42,
              color: const Color(0xFF6C7391),
            ),
            const SizedBox(height: 12),
            Text(
              isSearchActive
                  ? context.l10n.noMatchesFound
                  : context.l10n.noNotesYet,
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w800,
                color: Color(0xFF1E2333),
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 6),
            Text(
              isSearchActive
                  ? context.l10n.differentKeywordForQuery(query.trim())
                  : context.l10n.createNotesFromPlusHint,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w500,
                color: Color(0xFF6D7486),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
