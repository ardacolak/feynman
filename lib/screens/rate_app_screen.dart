import 'package:flutter/material.dart';
import 'package:ogrenme_ui_clone/localization/l10n.dart';
import 'package:ogrenme_ui_clone/support/external_actions.dart';

class RateAppScreen extends StatefulWidget {
  const RateAppScreen({super.key});

  @override
  State<RateAppScreen> createState() => _RateAppScreenState();
}

class _RateAppScreenState extends State<RateAppScreen> {
  int _rating = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF6F6F8),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF6F6F8),
        elevation: 0,
        title: Text(
          context.l10n.rateFeynmanAi,
          style: const TextStyle(
            color: Color(0xFF12131A),
            fontWeight: FontWeight.w800,
          ),
        ),
        iconTheme: const IconThemeData(color: Color(0xFF252732)),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(18, 8, 18, 24),
          child: Column(
            children: [
              Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: const Color(0xFFE6E8EE)),
                ),
                padding: const EdgeInsets.all(18),
                child: Column(
                  children: [
                    Text(
                      context.l10n.rateExperienceQuestion,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF14161F),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      context.l10n.rateExperienceHelper,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 14.5,
                        color: Color(0xFF6B7180),
                        height: 1.3,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(5, (index) {
                        final active = index < _rating;
                        return IconButton(
                          splashRadius: 26,
                          onPressed: () => setState(() => _rating = index + 1),
                          icon: Icon(
                            active
                                ? Icons.star_rounded
                                : Icons.star_border_rounded,
                            size: 38,
                            color: active
                                ? const Color(0xFFF4BD23)
                                : const Color(0xFFBBC0CC),
                          ),
                        );
                      }),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      _rating == 0
                          ? context.l10n.tapToRate
                          : context.l10n.ratingSelected(_rating),
                      style: const TextStyle(
                        fontSize: 14.5,
                        color: Color(0xFF555B69),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  onPressed: () async {
                    await ExternalActions.openStoreReview(context);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF2F343C),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                    elevation: 0,
                  ),
                  child: Text(
                    context.l10n.rateOnStore,
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              TextButton(
                onPressed: () async {
                  final rating = _rating == 0 ? 'unrated' : '$_rating/5';
                  await ExternalActions.openSupportEmail(
                    context,
                    subject: context.l10n.feedbackSubject(rating),
                    body: context.l10n.feedbackBody,
                  );
                },
                child: Text(
                  context.l10n.sendFeedback,
                  style: const TextStyle(
                    color: Color(0xFF4D6AF0),
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
