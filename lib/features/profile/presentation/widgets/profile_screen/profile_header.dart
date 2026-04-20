part of '../../screens/profile_screen.dart';

class _ProfileHeader extends StatelessWidget {
  final User? user;
  final String displayName;
  final String email;
  final String joinedDate;

  const _ProfileHeader({
    required this.user,
    required this.displayName,
    required this.email,
    required this.joinedDate,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          width: 118,
          height: 118,
          decoration: const BoxDecoration(
            shape: BoxShape.circle,
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFF5F5FEF), Color(0xFFBE62A8)],
            ),
          ),
          child: _ProfileAvatar(user: user),
        ),
        const SizedBox(height: 14),
        Text(
          displayName,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 54 * 0.65,
            fontWeight: FontWeight.w900,
            color: Color(0xFF0E1015),
            height: 1.04,
          ),
        ),
        const SizedBox(height: 8),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Text(
            email,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 21 * 0.75,
              fontWeight: FontWeight.w600,
              color: Color(0xFF727987),
              height: 1.08,
            ),
          ),
        ),
        const SizedBox(height: 9),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.calendar_month_rounded,
              color: Color(0xFF676F7D),
              size: 21,
            ),
            const SizedBox(width: 6),
            Text(
              joinedDate,
              style: const TextStyle(
                fontSize: 20 * 0.75,
                color: Color(0xFF676F7D),
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _ProfileAvatar extends StatelessWidget {
  final User? user;

  const _ProfileAvatar({required this.user});

  @override
  Widget build(BuildContext context) {
    final photo = user?.photoURL;
    if (photo != null && photo.isNotEmpty) {
      return ClipOval(
        child: Image.network(
          photo,
          width: 118,
          height: 118,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => const Icon(
            Icons.person_rounded,
            color: Colors.white,
            size: 68,
          ),
        ),
      );
    }
    return const Icon(
      Icons.person_rounded,
      color: Colors.white,
      size: 68,
    );
  }
}

class _FirebaseConfigWarning extends StatelessWidget {
  final String message;

  const _FirebaseConfigWarning({required this.message});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(18, 14, 18, 0),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF5E8),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFFFD8A8)),
      ),
      child: Row(
        children: [
          const Icon(Icons.info_outline, color: Color(0xFFB56A0D)),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              style: const TextStyle(
                color: Color(0xFFB56A0D),
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _GoogleSignInButton extends StatelessWidget {
  final bool authBusy;
  final VoidCallback? onTap;

  const _GoogleSignInButton({
    required this.authBusy,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 14, 18, 0),
      child: InkWell(
        key: const Key('googleSignInButton'),
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Ink(
          height: 56,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Color(0xFF4776E6),
                Color(0xFF8E54E9),
              ],
            ),
            boxShadow: const [
              BoxShadow(
                color: Color(0x22000000),
                blurRadius: 16,
                offset: Offset(0, 6),
              ),
            ],
          ),
          child: Center(
            child: Text(
              authBusy
                  ? context.l10n.connecting
                  : context.l10n.signInWithGoogle,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
