import 'package:flutter/material.dart';
import 'package:ogrenme_ui_clone/localization/l10n.dart';
import 'package:ogrenme_ui_clone/support/external_actions.dart';

class PrivacyPolicyScreen extends StatelessWidget {
  const PrivacyPolicyScreen({super.key});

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
          context.l10n.privacyPolicy,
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
                  '1. Information We Collect',
                  'We collect account details you provide, such as your name, email address, language preference, and subscription status. We also collect usage data such as feature interactions, session timing, and device metadata to improve reliability and performance.',
                ),
                _section(
                  '2. How We Use Information',
                  'Your information is used to deliver core app functionality, personalize learning recommendations, maintain your account, process subscription events, and provide customer support. Aggregated analytics help us optimize quality and feature prioritization.',
                ),
                _section(
                  '3. Sharing and Disclosure',
                  'We do not sell personal information. Limited data may be processed by trusted infrastructure and analytics providers under contractual safeguards. We may disclose information when required by law or to protect platform integrity and user safety.',
                ),
                _section(
                  '4. Data Retention',
                  'We retain information only as long as needed for service delivery, legal compliance, and fraud prevention. You may request account deletion through the app settings; certain records may be retained for legal obligations.',
                ),
                _section(
                  '5. Security',
                  'We use technical and organizational controls to protect user data, including encryption in transit and access controls. No system can guarantee absolute security, but we continuously monitor and strengthen our defenses.',
                ),
                _section(
                  '6. Your Rights',
                  'Depending on your region, you may have rights to access, correct, export, or delete personal data. You may also object to certain processing activities. Contact support to submit a privacy request.',
                ),
                _section(
                  '7. Children\'s Privacy',
                  'Our service is not directed to children under applicable minimum age without parental consent. If we learn that personal data from an underage user was collected improperly, we will take steps to remove it.',
                ),
                _section(
                  '8. Contact',
                  'For privacy inquiries, contact: privacy@feynman.ai. We aim to respond within a reasonable timeframe based on request type and legal requirements.',
                ),
                const SizedBox(height: 6),
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: OutlinedButton(
                    onPressed: () async {
                      await ExternalActions.openPrivacyPolicy(context);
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
