import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

class ExternalActions {
  static const String appUrl = 'https://feynman.ai/app';
  static const String pricingUrl = 'https://feynman.ai/pricing';
  static const String privacyPolicyUrl = 'https://feynman.ai/privacy';
  static const String termsUrl = 'https://feynman.ai/terms';
  static const String playStoreUrl =
      'https://play.google.com/store/apps/details?id=com.example.ogrenme_ui_clone';
  static const String supportEmail = 'support@feynman.ai';
  static const String privacyEmail = 'privacy@feynman.ai';
  static const String legalEmail = 'legal@feynman.ai';

  static Future<bool> shareApp(BuildContext context) {
    return _launchUri(
      context,
      _mailUri(
        supportEmail,
        subject: 'Try Feynman AI',
        body: [
          'I have been using Feynman AI and thought you might like it.',
          '',
          appUrl,
        ].join('\n'),
      ),
      failureMessage: 'Could not open your mail app.',
    );
  }

  static Future<bool> openSupportEmail(
    BuildContext context, {
    String subject = 'Feynman AI Support',
    String body = '',
  }) {
    return _launchUri(
      context,
      _mailUri(supportEmail, subject: subject, body: body),
      failureMessage: 'Could not open your mail app.',
    );
  }

  static Future<bool> openBugReport(
    BuildContext context, {
    required String description,
  }) {
    final trimmed = description.trim();
    return _launchUri(
      context,
      _mailUri(
        supportEmail,
        subject: 'Feynman AI Bug Report',
        body: trimmed.isEmpty
            ? 'Please describe the issue you encountered.'
            : trimmed,
      ),
      failureMessage: 'Could not open your mail app.',
    );
  }

  static Future<bool> openPrivacyPolicy(BuildContext context) {
    return _launchUri(
      context,
      Uri.parse(privacyPolicyUrl),
      failureMessage: 'Could not open the privacy policy.',
    );
  }

  static Future<bool> openTerms(BuildContext context) {
    return _launchUri(
      context,
      Uri.parse(termsUrl),
      failureMessage: 'Could not open the terms page.',
    );
  }

  static Future<bool> openStoreReview(BuildContext context) {
    return _launchUri(
      context,
      Uri.parse(playStoreUrl),
      failureMessage: 'Could not open the store page.',
    );
  }

  static Future<bool> openPricing(BuildContext context) {
    return _launchUri(
      context,
      Uri.parse(pricingUrl),
      failureMessage: 'Could not open the pricing page.',
    );
  }

  static Future<bool> requestPurchaseRestore(BuildContext context) {
    return _launchUri(
      context,
      _mailUri(
        supportEmail,
        subject: 'Feynman AI Purchase Restore Request',
        body: 'Please help me restore my purchases for Feynman AI.',
      ),
      failureMessage: 'Could not open your mail app.',
    );
  }

  static Future<bool> requestAccountDeletion(BuildContext context) {
    return _launchUri(
      context,
      _mailUri(
        privacyEmail,
        subject: 'Feynman AI Account Deletion Request',
        body: [
          'I want to request deletion of my Feynman AI account.',
          '',
          'Please confirm the next steps.',
        ].join('\n'),
      ),
      failureMessage: 'Could not open your mail app.',
    );
  }

  static Uri _mailUri(
    String to, {
    required String subject,
    String body = '',
  }) {
    return Uri(
      scheme: 'mailto',
      path: to,
      queryParameters: <String, String>{
        'subject': subject,
        if (body.trim().isNotEmpty) 'body': body,
      },
    );
  }

  static Future<bool> _launchUri(
    BuildContext context,
    Uri uri, {
    required String failureMessage,
  }) async {
    final messenger = ScaffoldMessenger.maybeOf(context);
    try {
      final launched = await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );
      if (!launched) {
        _showMessage(messenger, failureMessage);
      }
      return launched;
    } catch (_) {
      _showMessage(messenger, failureMessage);
      return false;
    }
  }

  static void _showMessage(
    ScaffoldMessengerState? messenger,
    String message,
  ) {
    messenger?.showSnackBar(
      SnackBar(content: Text(message)),
    );
  }
}
