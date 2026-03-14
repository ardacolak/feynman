import 'package:flutter/material.dart';
import 'package:ogrenme_ui_clone/app/app_environment.dart';
import 'package:url_launcher/url_launcher.dart';

class ExternalActions {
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
          AppEnvironment.appUri.toString(),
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
      AppEnvironment.privacyUri,
      failureMessage: 'Could not open the privacy policy.',
    );
  }

  static Future<bool> openTerms(BuildContext context) {
    return _launchUri(
      context,
      AppEnvironment.termsUri,
      failureMessage: 'Could not open the terms page.',
    );
  }

  static Future<bool> openStoreReview(BuildContext context) {
    return _launchUri(
      context,
      AppEnvironment.playStoreUri,
      failureMessage: 'Could not open the store page.',
    );
  }

  static Future<bool> openPricing(BuildContext context) {
    return _launchUri(
      context,
      AppEnvironment.pricingUri,
      failureMessage: 'Could not open the pricing page.',
    );
  }

  static Future<bool> openSupportCenter(BuildContext context) {
    return _launchUri(
      context,
      AppEnvironment.supportUri,
      failureMessage: 'Could not open the support page.',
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
      AppEnvironment.accountDeletionUri,
      failureMessage: 'Could not open the account deletion page.',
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
