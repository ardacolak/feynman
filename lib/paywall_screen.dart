import 'package:flutter/material.dart';
import 'package:ogrenme_ui_clone/localization/app_strings.dart';

class PaywallScreen extends StatefulWidget {
  const PaywallScreen({super.key});

  @override
  State<PaywallScreen> createState() => _PaywallScreenState();
}

enum _PlanType { weekly, yearly, monthly }

class _PlanData {
  final _PlanType type;
  final String title;
  final String discount;
  final String oldPrice;
  final String newPrice;
  final Color accent;
  final String? badge;

  const _PlanData({
    required this.type,
    required this.title,
    required this.discount,
    required this.oldPrice,
    required this.newPrice,
    required this.accent,
    this.badge,
  });
}

class _PaywallScreenState extends State<PaywallScreen>
    with SingleTickerProviderStateMixin {
  static const _plans = [
    _PlanData(
      type: _PlanType.weekly,
      title: 'Weekly',
      discount: '30% off first week',
      oldPrice: '409.99\u20ba/week',
      newPrice: 'TRY 286.99/week',
      accent: Color(0xFF22BDE9),
    ),
    _PlanData(
      type: _PlanType.yearly,
      title: 'Yearly',
      discount: '50% off first year',
      oldPrice: '19,679.52\u20ba/year',
      newPrice: 'TRY 1,975.00/year',
      accent: Color(0xFFF26360),
      badge: 'BEST OFFER',
    ),
    _PlanData(
      type: _PlanType.monthly,
      title: 'Monthly',
      discount: '50% off first month',
      oldPrice: '1,639.96\u20ba/month',
      newPrice: 'TRY 390.00/month',
      accent: Color(0xFF1EBBE8),
      badge: 'POPULAR',
    ),
  ];

  _PlanType _selected = _PlanType.yearly;
  late final AnimationController _sheetController;

  @override
  void initState() {
    super.initState();
    _sheetController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 480),
    )..forward();
  }

  @override
  void dispose() {
    _sheetController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFF86D74), Color(0xFFF4C4C8)],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                child: Row(
                  children: [
                    SizedBox(
                      width: 44,
                      height: 44,
                      child: IconButton(
                        key: const Key('paywallClose'),
                        padding: EdgeInsets.zero,
                        onPressed: () => Navigator.pop(context),
                        icon: const Icon(Icons.close_rounded,
                            color: Colors.white, size: 40),
                      ),
                    ),
                    const Spacer(),
                    InkWell(
                      key: const Key('paywallRestore'),
                      borderRadius: BorderRadius.circular(20),
                      onTap: () {},
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 6, vertical: 8),
                        child: Row(
                          children: [
                            const Icon(Icons.restart_alt_rounded,
                                color: Colors.white, size: 30),
                            const SizedBox(width: 5),
                            Text(
                              AppStrings.of(context, 'restore'),
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 20,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),
                    )
                  ],
                ),
              ),
              const SizedBox(height: 6),
              const Expanded(
                child: _PaywallIllustration(),
              ),
              FadeTransition(
                opacity: CurvedAnimation(
                  parent: _sheetController,
                  curve: const Interval(0.2, 1, curve: Curves.easeOut),
                ),
                child: SlideTransition(
                  position: Tween<Offset>(
                    begin: const Offset(0, 0.1),
                    end: Offset.zero,
                  ).animate(CurvedAnimation(
                    parent: _sheetController,
                    curve: Curves.easeOutCubic,
                  )),
                  child: Container(
                    margin: const EdgeInsets.fromLTRB(16, 0, 16, 10),
                    padding: const EdgeInsets.fromLTRB(14, 14, 14, 10),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(26),
                      boxShadow: const [
                        BoxShadow(
                          color: Color(0x1A000000),
                          blurRadius: 20,
                          spreadRadius: -8,
                          offset: Offset(0, 8),
                        )
                      ],
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        for (int i = 0; i < _plans.length; i++) ...[
                          _PlanOptionTile(
                            key: _planKey(_plans[i].type),
                            plan: _plans[i],
                            selected: _selected == _plans[i].type,
                            onTap: () =>
                                setState(() => _selected = _plans[i].type),
                          ),
                          if (i != _plans.length - 1)
                            const SizedBox(height: 10),
                        ],
                        const SizedBox(height: 14),
                        Container(
                          key: const Key('paywallCTA'),
                          height: 62,
                          width: double.infinity,
                          decoration: BoxDecoration(
                            color: const Color(0xFF33353C),
                            borderRadius: BorderRadius.circular(18),
                          ),
                          child: const Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                'Get Unlimited Now',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 19,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: -0.2,
                                ),
                              ),
                              SizedBox(width: 8),
                              Icon(Icons.card_giftcard_rounded,
                                  color: Colors.white, size: 31),
                            ],
                          ),
                        ),
                        const SizedBox(height: 12),
                        const Row(
                          children: [
                            Text(
                              'Privacy | Terms',
                              style: TextStyle(
                                  color: Color(0xFF2F3139),
                                  fontSize: 17,
                                  fontWeight: FontWeight.w500),
                            ),
                            Spacer(),
                            Text(
                              'Cancel Anytime',
                              style: TextStyle(
                                  color: Color(0xFF2F3139),
                                  fontSize: 17,
                                  fontWeight: FontWeight.w500),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Key _planKey(_PlanType type) {
    switch (type) {
      case _PlanType.weekly:
        return const Key('planWeekly');
      case _PlanType.yearly:
        return const Key('planYearly');
      case _PlanType.monthly:
        return const Key('planMonthly');
    }
  }
}

class _PlanOptionTile extends StatelessWidget {
  final _PlanData plan;
  final bool selected;
  final VoidCallback onTap;

  const _PlanOptionTile({
    super.key,
    required this.plan,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedScale(
      scale: selected ? 1 : 0.996,
      duration: const Duration(milliseconds: 140),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: selected
                  ? (plan.type == _PlanType.yearly
                      ? const Color(0xFFF26360)
                      : plan.accent)
                  : const Color(0xFFE6E8ED),
              width: selected ? 2.0 : 1.2,
            ),
          ),
          child: Row(
            children: [
              _PlanRadio(selected: selected, color: plan.accent),
              const SizedBox(width: 12),
              Expanded(
                flex: 6,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: 8,
                      runSpacing: 4,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          plan.title,
                          style: const TextStyle(
                            color: Color(0xFF101218),
                            fontSize: 21,
                            fontWeight: FontWeight.w800,
                            height: 1,
                          ),
                        ),
                        if (plan.badge != null)
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 11, vertical: 7),
                            decoration: BoxDecoration(
                              color: plan.accent,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              plan.badge!,
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w800,
                                fontSize: 12.5,
                                height: 1,
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 7),
                    Row(
                      children: [
                        Icon(Icons.card_giftcard_rounded,
                            color: plan.accent, size: 20),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            plan.discount,
                            style: TextStyle(
                              color: plan.accent,
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              height: 1,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                flex: 5,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    FittedBox(
                      child: Text(
                        plan.oldPrice,
                        style: const TextStyle(
                          color: Color(0xFF464C59),
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          decoration: TextDecoration.lineThrough,
                          decorationThickness: 2,
                          height: 1,
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    FittedBox(
                      child: Text(
                        plan.newPrice,
                        style: TextStyle(
                          color: plan.type == _PlanType.weekly
                              ? const Color(0xFF101218)
                              : plan.accent,
                          fontSize: 20.5,
                          fontWeight: FontWeight.w900,
                          height: 1,
                          letterSpacing: -0.2,
                        ),
                      ),
                    )
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PlanRadio extends StatelessWidget {
  final bool selected;
  final Color color;

  const _PlanRadio({required this.selected, required this.color});

  @override
  Widget build(BuildContext context) {
    if (selected) {
      return Container(
        width: 34,
        height: 34,
        decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        child: const Icon(Icons.check_rounded, color: Colors.white, size: 22),
      );
    }

    return Container(
      width: 34,
      height: 34,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: const Color(0xFF171A22), width: 3),
      ),
    );
  }
}

class _PaywallIllustration extends StatelessWidget {
  const _PaywallIllustration();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: Column(
        children: [
          const SizedBox(height: 16),
          SizedBox(
            width: 330,
            height: 320,
            child: Stack(
              children: [
                Positioned(
                  left: 20,
                  top: 120,
                  child: _blob(110, 82),
                ),
                Positioned(
                  right: 16,
                  top: 128,
                  child: _blob(106, 80),
                ),
                Positioned(
                  left: 78,
                  top: 86,
                  child: _blob(172, 108),
                ),
                const Positioned(
                  left: 72,
                  top: 62,
                  child: RotatedBox(
                    quarterTurns: 3,
                    child: Icon(Icons.content_cut_rounded,
                        size: 54, color: Color(0xFF15BBC3)),
                  ),
                ),
                Positioned(
                  left: 118,
                  top: 98,
                  child: Transform.rotate(
                    angle: -0.3,
                    child: Container(
                      width: 106,
                      height: 26,
                      decoration: BoxDecoration(
                        color: const Color(0xFF5A69C7),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                            color: const Color(0xFF2F2F4F), width: 2),
                      ),
                    ),
                  ),
                ),
                Positioned(
                  left: 54,
                  top: 116,
                  child: _bag(),
                ),
                const Positioned(
                  left: 0,
                  right: 0,
                  bottom: 0,
                  child: Column(
                    children: [
                      Text(
                        'BACK TO',
                        style: TextStyle(
                          color: Color(0xFFEA6258),
                          fontSize: 18,
                          fontWeight: FontWeight.w500,
                          letterSpacing: 3.2,
                          height: 1,
                        ),
                      ),
                      SizedBox(height: 2),
                      Text(
                        'SCHOOL',
                        style: TextStyle(
                          color: Color(0xFFEA6258),
                          fontSize: 42,
                          fontWeight: FontWeight.w900,
                          letterSpacing: -0.4,
                          height: 1,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _blob(double w, double h) => Container(
        width: w,
        height: h,
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.85),
          borderRadius: BorderRadius.circular(100),
        ),
      );

  Widget _bag() {
    return SizedBox(
      width: 224,
      height: 184,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                color: const Color(0xFFF15B44),
                borderRadius: BorderRadius.circular(54),
                border: Border.all(color: const Color(0xFF371D1C), width: 4),
              ),
            ),
          ),
          Positioned(
            left: 24,
            right: 24,
            top: 34,
            child: Container(
              height: 15,
              decoration: BoxDecoration(
                color: const Color(0xFF2A1716),
                borderRadius: BorderRadius.circular(10),
              ),
            ),
          ),
          Positioned(
            left: 28,
            right: 28,
            bottom: 18,
            child: Container(
              height: 92,
              decoration: BoxDecoration(
                color: const Color(0xFFF8A22E),
                borderRadius: BorderRadius.circular(40),
                border: Border.all(color: const Color(0xFF371D1C), width: 3),
              ),
            ),
          ),
          const Positioned(left: 66, bottom: 74, child: _Eye()),
          const Positioned(right: 66, bottom: 74, child: _Eye()),
          Positioned(
            left: 90,
            bottom: 50,
            child: Container(
              width: 44,
              height: 24,
              decoration: BoxDecoration(
                color: const Color(0xFF4A1C17),
                borderRadius: BorderRadius.circular(14),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Eye extends StatelessWidget {
  const _Eye();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 20,
      height: 10,
      decoration: BoxDecoration(
        border:
            const Border(top: BorderSide(color: Color(0xFF4A1C17), width: 3)),
        borderRadius: BorderRadius.circular(16),
      ),
    );
  }
}
