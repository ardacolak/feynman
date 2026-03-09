import 'package:flutter/material.dart';
import 'package:ogrenme_ui_clone/localization/l10n.dart';
import 'package:ogrenme_ui_clone/support/external_actions.dart';

class TermsScreen extends StatelessWidget {
  const TermsScreen({super.key});

  Widget _section(String title, String body) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 17.2,
              fontWeight: FontWeight.w800,
              color: Color(0xFF141722),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            body,
            style: const TextStyle(
              fontSize: 14.3,
              color: Color(0xFF4F5564),
              height: 1.42,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF6F6F8),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF6F6F8),
        elevation: 0,
        title: Text(
          context.l10n.termsOfService,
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
          child: Container(
            width: double.infinity,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: const Color(0xFFE6E8EE)),
            ),
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  context.l10n.lastUpdated('March 05, 2026'),
                  style: const TextStyle(
                    fontSize: 13.8,
                    color: Color(0xFF798091),
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 10),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF7F8FC),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFFE1E5EF)),
                  ),
                  child: Text(
                    context.l10n.englishOnlyNotice,
                    style: const TextStyle(
                      fontSize: 13.5,
                      height: 1.35,
                      color: Color(0xFF55607A),
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                _section(
                  '1. Acceptance of Terms',
                  'By using Feynman AI, you agree to these Terms of Service. If you do not agree, you must discontinue use of the service.',
                ),
                _section(
                  '2. Account Responsibilities',
                  'You are responsible for maintaining account security and for all activities performed under your account. Provide accurate information and promptly update changes.',
                ),
                _section(
                  '3. Subscription and Billing',
                  'Paid plans renew automatically unless canceled before the renewal date. Pricing, discounts, and trial offers may vary by region and are subject to change according to applicable law.',
                ),
                _section(
                  '4. Acceptable Use',
                  'You agree not to misuse the service, reverse engineer, attempt unauthorized access, upload harmful content, or violate applicable laws. We may suspend access for policy violations.',
                ),
                _section(
                  '5. Intellectual Property',
                  'All trademarks, software, and visual assets in the app are owned by Feynman AI or licensors. You receive a limited, non-transferable right to use the app for personal or internal purposes.',
                ),
                _section(
                  '6. Service Availability',
                  'We may update, modify, or discontinue features at any time. We strive for reliability but do not guarantee uninterrupted operation.',
                ),
                _section(
                  '7. Limitation of Liability',
                  'To the extent permitted by law, Feynman AI is not liable for indirect, incidental, or consequential damages arising from use or inability to use the service.',
                ),
                _section(
                  '8. Termination',
                  'You may stop using the service at any time. We may suspend or terminate accounts for breaches of these terms or for security and legal reasons.',
                ),
                _section(
                  '9. Contact',
                  'For terms-related questions, contact legal@feynman.ai.',
                ),
                const SizedBox(height: 6),
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: OutlinedButton(
                    onPressed: () async {
                      await ExternalActions.openTerms(context);
                    },
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: Color(0xFFD9DDE8)),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: Text(
                      context.l10n.openInBrowser,
                      style: const TextStyle(
                        color: Color(0xFF2F3442),
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
