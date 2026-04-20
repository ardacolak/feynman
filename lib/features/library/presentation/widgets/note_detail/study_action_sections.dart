part of '../../screens/note_detail_screen.dart';

class _SectionActions extends StatelessWidget {
  final String title;
  final List<Widget> children;

  const _SectionActions({
    required this.title,
    required this.children,
  });

  @override
  Widget build(BuildContext context) {
    final heading = _ActionSectionHeading(title: title);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        heading,
        const SizedBox(height: 14),
        if (children.length == 1)
          children.first
        else if (children.length == 2)
          Row(
            children: [
              Expanded(child: children[0]),
              const SizedBox(width: 12),
              Expanded(child: children[1]),
            ],
          )
        else
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: children,
          ),
        const SizedBox(height: 2),
      ],
    );
  }
}

class _ActionSectionHeading extends StatelessWidget {
  final String title;

  const _ActionSectionHeading({required this.title});

  @override
  Widget build(BuildContext context) {
    final compact = MediaQuery.sizeOf(context).width < 360;
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const _HeadingSparkles(alignLeft: true),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Text(
            title,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: compact ? 22 : 24,
              fontWeight: FontWeight.w900,
              height: 1,
              letterSpacing: -0.5,
              color: const Color(0xFF232331),
            ),
          ),
        ),
        const _HeadingSparkles(alignLeft: false),
      ],
    );
  }
}
