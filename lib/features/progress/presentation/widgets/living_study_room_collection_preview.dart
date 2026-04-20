import 'package:flutter/material.dart';
import 'package:ogrenme_ui_clone/features/progress/domain/progress_room_model.dart';

class LivingStudyRoomCollectionPreview extends StatelessWidget {
  final String title;
  final String subtitle;
  final String actionLabel;
  final String emptyTitle;
  final String emptySubtitle;
  final List<ProgressRoomCollectionItem> items;
  final VoidCallback onTap;

  const LivingStudyRoomCollectionPreview({
    super.key,
    required this.title,
    required this.subtitle,
    required this.actionLabel,
    required this.emptyTitle,
    required this.emptySubtitle,
    required this.items,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final previewItems = items.take(3).toList(growable: false);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 18),
      decoration: BoxDecoration(
        color: const Color(0xFFFFFCF7).withOpacity(0.94),
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: const Color(0xFFF0E7DA), width: 1.1),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0D000000),
            blurRadius: 16,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w900,
                        color: Color(0xFF272B3E),
                        letterSpacing: -0.3,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF697087),
                        height: 1.25,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              TextButton(
                onPressed: onTap,
                style: TextButton.styleFrom(
                  foregroundColor: const Color(0xFF635A73),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                ),
                child: Text(
                  actionLabel,
                  style: const TextStyle(fontWeight: FontWeight.w800),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          if (previewItems.isEmpty)
            _CollectionEmptyState(
              title: emptyTitle,
              subtitle: emptySubtitle,
            )
          else
            LayoutBuilder(
              builder: (context, constraints) {
                if (constraints.maxWidth < 420) {
                  return SizedBox(
                    height: 158,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: previewItems.length,
                      separatorBuilder: (_, __) => const SizedBox(width: 14),
                      itemBuilder: (context, index) {
                        return SizedBox(
                          width: 152,
                          child: _PreviewPiece(
                            item: previewItems[index],
                            onTap: onTap,
                          ),
                        );
                      },
                    ),
                  );
                }

                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (var index = 0;
                        index < previewItems.length;
                        index++) ...[
                      Expanded(
                        child: _PreviewPiece(
                          item: previewItems[index],
                          onTap: onTap,
                        ),
                      ),
                      if (index != previewItems.length - 1)
                        const SizedBox(width: 14),
                    ],
                  ],
                );
              },
            ),
        ],
      ),
    );
  }
}

class LivingStudyRoomCollectionTile extends StatelessWidget {
  final ProgressRoomCollectionItem item;
  final bool compact;
  final VoidCallback? onTap;

  const LivingStudyRoomCollectionTile({
    super.key,
    required this.item,
    this.compact = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final child = Container(
      padding: EdgeInsets.fromLTRB(
        compact ? 14 : 16,
        compact ? 14 : 16,
        compact ? 14 : 16,
        compact ? 14 : 16,
      ),
      decoration: BoxDecoration(
        color: _surface(item.kind),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: _border(item.kind), width: 1.1),
        boxShadow: [
          BoxShadow(
            color: item.accent.withOpacity(item.isNewlyUnlocked ? 0.16 : 0.08),
            blurRadius: item.isNewlyUnlocked ? 18 : 10,
            spreadRadius: item.isNewlyUnlocked ? 1 : 0,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _LocationChip(
                label: item.locationLabel,
                tint: item.accent,
              ),
              const Spacer(),
              if (item.isNewlyUnlocked)
                Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: item.accent,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: item.accent.withOpacity(0.3),
                        blurRadius: 10,
                        spreadRadius: 1,
                      ),
                    ],
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),
          Expanded(
            child: Align(
              alignment: Alignment.centerLeft,
              child: _PhysicalCollectionFigure(item: item),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            item.title,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: compact ? 13.5 : 14.5,
              fontWeight: FontWeight.w800,
              color: const Color(0xFF2C3142),
              height: 1.1,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            item.subtitle,
            maxLines: compact ? 2 : 3,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: compact ? 12 : 13,
              fontWeight: FontWeight.w600,
              color: const Color(0xFF6C7387),
              height: 1.2,
            ),
          ),
        ],
      ),
    );

    if (onTap == null) return child;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(22),
        child: child,
      ),
    );
  }

  static Color _surface(ProgressCollectionKind kind) {
    switch (kind) {
      case ProgressCollectionKind.book:
        return const Color(0xFFF2F5FC);
      case ProgressCollectionKind.frame:
        return const Color(0xFFFFF5E3);
      case ProgressCollectionKind.object:
        return const Color(0xFFF7F2EA);
    }
  }

  static Color _border(ProgressCollectionKind kind) {
    switch (kind) {
      case ProgressCollectionKind.book:
        return const Color(0xFFD7E1F7);
      case ProgressCollectionKind.frame:
        return const Color(0xFFEFD9AF);
      case ProgressCollectionKind.object:
        return const Color(0xFFE7D8C7);
    }
  }
}

class _PreviewPiece extends StatelessWidget {
  final ProgressRoomCollectionItem item;
  final VoidCallback onTap;

  const _PreviewPiece({
    required this.item,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              height: 96,
              decoration: BoxDecoration(
                color: _previewSurface(item.kind),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: _previewBorder(item.kind)),
              ),
              child: Stack(
                children: [
                  Positioned(
                    left: 12,
                    right: 12,
                    bottom: 14,
                    child: Container(
                      height: 8,
                      decoration: BoxDecoration(
                        color: const Color(0xFFD2B292),
                        borderRadius: BorderRadius.circular(999),
                      ),
                    ),
                  ),
                  Positioned(
                    left: 14,
                    top: 12,
                    child: _LocationChip(
                      label: item.locationLabel,
                      tint: item.accent,
                    ),
                  ),
                  Positioned(
                    left: 16,
                    bottom: 22,
                    child: _PhysicalCollectionFigure(item: item),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            Text(
              item.title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.w800,
                color: Color(0xFF2D3344),
              ),
            ),
            const SizedBox(height: 2),
            Text(
              item.subtitle,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 12.2,
                fontWeight: FontWeight.w600,
                color: Color(0xFF71788C),
                height: 1.2,
              ),
            ),
          ],
        ),
      ),
    );
  }

  static Color _previewSurface(ProgressCollectionKind kind) {
    switch (kind) {
      case ProgressCollectionKind.book:
        return const Color(0xFFF3F6FD);
      case ProgressCollectionKind.frame:
        return const Color(0xFFFFF6E8);
      case ProgressCollectionKind.object:
        return const Color(0xFFF8F2EA);
    }
  }

  static Color _previewBorder(ProgressCollectionKind kind) {
    switch (kind) {
      case ProgressCollectionKind.book:
        return const Color(0xFFD9E3F6);
      case ProgressCollectionKind.frame:
        return const Color(0xFFECD9B2);
      case ProgressCollectionKind.object:
        return const Color(0xFFE7D8C7);
    }
  }
}

class _CollectionEmptyState extends StatelessWidget {
  final String title;
  final String subtitle;

  const _CollectionEmptyState({
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
      decoration: BoxDecoration(
        color: const Color(0xFFF8F4EE),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: const Color(0xFFEEE2D3)),
      ),
      child: Row(
        children: [
          const SizedBox(
            width: 88,
            height: 52,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Positioned(
                  left: 10,
                  bottom: 0,
                  child: _GhostBook(height: 44, color: Color(0xFFD6DEEE)),
                ),
                Positioned(
                  left: 34,
                  bottom: 0,
                  child: _GhostFrame(),
                ),
                Positioned(
                  left: 62,
                  bottom: 2,
                  child: _GhostObject(),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF2E3344),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: const TextStyle(
                    fontSize: 12.8,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF71788B),
                    height: 1.2,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PhysicalCollectionFigure extends StatelessWidget {
  final ProgressRoomCollectionItem item;

  const _PhysicalCollectionFigure({
    required this.item,
  });

  @override
  Widget build(BuildContext context) {
    switch (item.kind) {
      case ProgressCollectionKind.book:
        return SizedBox(
          width: 52,
          height: 50,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned(
                left: 0,
                bottom: 0,
                child: Container(
                  width: 52,
                  height: 6,
                  decoration: BoxDecoration(
                    color: const Color(0xFFD2B191),
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
              ),
              Positioned(
                left: 6,
                bottom: 6,
                child: _BookSpine(
                  color: item.accent,
                  height: 36,
                  width: 18,
                  glow: item.isNewlyUnlocked,
                ),
              ),
              Positioned(
                left: 28,
                bottom: 6,
                child: _BookSpine(
                  color: item.accent.withOpacity(0.72),
                  height: 30,
                  width: 14,
                  glow: false,
                ),
              ),
            ],
          ),
        );
      case ProgressCollectionKind.frame:
        return SizedBox(
          width: 54,
          height: 50,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned(
                left: 0,
                bottom: 0,
                child: Container(
                  width: 54,
                  height: 6,
                  decoration: BoxDecoration(
                    color: const Color(0xFFD8C1A0),
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
              ),
              Positioned(
                left: 8,
                bottom: 8,
                child: Container(
                  width: 34,
                  height: 28,
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFFBF2),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                        color: item.accent.withOpacity(0.7), width: 2),
                    boxShadow: item.isNewlyUnlocked
                        ? [
                            BoxShadow(
                              color: item.accent.withOpacity(0.18),
                              blurRadius: 12,
                              spreadRadius: 1,
                            ),
                          ]
                        : null,
                  ),
                  child: Icon(
                    item.icon,
                    size: 16,
                    color: item.accent,
                  ),
                ),
              ),
            ],
          ),
        );
      case ProgressCollectionKind.object:
        return SizedBox(
          width: 56,
          height: 50,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned(
                left: 0,
                bottom: 0,
                child: Container(
                  width: 56,
                  height: 6,
                  decoration: BoxDecoration(
                    color: const Color(0xFFD7C6B2),
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
              ),
              Positioned(
                left: 8,
                bottom: 8,
                child: Container(
                  width: 34,
                  height: 26,
                  decoration: BoxDecoration(
                    color: const Color(0xFFF9F6F0),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFFE5D7C5)),
                  ),
                  child: Icon(
                    item.icon,
                    size: 16,
                    color: item.accent,
                  ),
                ),
              ),
            ],
          ),
        );
    }
  }
}

class _LocationChip extends StatelessWidget {
  final String label;
  final Color tint;

  const _LocationChip({
    required this.label,
    required this.tint,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: tint.withOpacity(0.1),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w800,
          color: tint.withOpacity(0.92),
        ),
      ),
    );
  }
}

class _BookSpine extends StatelessWidget {
  final Color color;
  final double height;
  final double width;
  final bool glow;

  const _BookSpine({
    required this.color,
    required this.height,
    required this.width,
    required this.glow,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: color,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(8)),
        boxShadow: glow
            ? [
                BoxShadow(
                  color: color.withOpacity(0.22),
                  blurRadius: 12,
                  spreadRadius: 1,
                ),
              ]
            : null,
      ),
    );
  }
}

class _GhostBook extends StatelessWidget {
  final double height;
  final Color color;

  const _GhostBook({
    required this.height,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 16,
      height: height,
      decoration: BoxDecoration(
        color: color,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(8)),
      ),
    );
  }
}

class _GhostFrame extends StatelessWidget {
  const _GhostFrame();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 24,
      height: 20,
      decoration: BoxDecoration(
        color: const Color(0xFFE9DFCF),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: const Color(0xFFD6C4AB), width: 2),
      ),
    );
  }
}

class _GhostObject extends StatelessWidget {
  const _GhostObject();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 20,
      height: 16,
      decoration: BoxDecoration(
        color: const Color(0xFFE7DDD0),
        borderRadius: BorderRadius.circular(8),
      ),
    );
  }
}
