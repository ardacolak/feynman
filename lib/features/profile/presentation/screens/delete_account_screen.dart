import 'package:flutter/material.dart';
import 'package:ogrenme_ui_clone/app/app_environment.dart';
import 'package:ogrenme_ui_clone/features/auth/application/account_deletion_service.dart';
import 'package:ogrenme_ui_clone/localization/l10n.dart';
import 'package:ogrenme_ui_clone/support/external_actions.dart';

class DeleteAccountScreen extends StatefulWidget {
  const DeleteAccountScreen({super.key});

  @override
  State<DeleteAccountScreen> createState() => _DeleteAccountScreenState();
}

class _DeleteAccountScreenState extends State<DeleteAccountScreen> {
  final TextEditingController _controller = TextEditingController();
  bool _isDeleting = false;

  bool get _canDelete => _controller.text.trim().toUpperCase() == 'DELETE';

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _confirmDelete() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
          title: Text(context.l10n.cannotBeUndone),
          content: Text(context.l10n.deleteAccountWarning),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text(context.l10n.cancel),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: Text(
                context.l10n.delete,
                style: const TextStyle(color: Color(0xFFE25E62)),
              ),
            ),
          ],
        );
      },
    );

    if (!mounted || confirmed != true) return;
    setState(() => _isDeleting = true);
    try {
      final result =
          await AccountDeletionService.instance.deleteCurrentAccount();
      if (!mounted) return;

      if (result.message != null && result.message!.trim().isNotEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(result.message!)),
        );
      }

      if (result.requiresManualFollowUp) {
        await ExternalActions.requestAccountDeletion(context);
      }
      if (!mounted) return;
      Navigator.of(context).pop();
    } finally {
      if (mounted) {
        setState(() => _isDeleting = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF6F6F8),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF6F6F8),
        elevation: 0,
        title: Text(
          context.l10n.deleteAccount,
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
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF3F4),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: const Color(0xFFF5C8CB)),
                ),
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(
                          Icons.warning_amber_rounded,
                          color: Color(0xFFE2686E),
                          size: 30,
                        ),
                        const SizedBox(width: 10),
                        Text(
                          context.l10n.dangerZone,
                          style: const TextStyle(
                            color: Color(0xFFE2686E),
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Text(
                      context.l10n.deletingRemovesTitle,
                      style: const TextStyle(
                        color: Color(0xFF5D3A3D),
                        fontSize: 14.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 8),
                    _DangerItem(text: context.l10n.dangerItemNotes),
                    _DangerItem(text: context.l10n.dangerItemProgress),
                    _DangerItem(text: context.l10n.dangerItemSubscription),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: const Color(0xFFE0E5EF)),
                ),
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Public deletion page',
                      style: TextStyle(
                        fontSize: 15.5,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF202433),
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'If the in-app deletion flow needs a manual follow-up, you can complete the request on the public account deletion page below.',
                      style: TextStyle(
                        fontSize: 13.8,
                        height: 1.35,
                        color: Color(0xFF5E6574),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      AppEnvironment.accountDeletionUri.toString(),
                      style: const TextStyle(
                        fontSize: 12.8,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF687286),
                      ),
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      height: 48,
                      child: OutlinedButton(
                        key: const Key('openAccountDeletionPortalButton'),
                        onPressed: () async {
                          await ExternalActions.requestAccountDeletion(context);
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
              const SizedBox(height: 16),
              Text(
                context.l10n.typeDeleteToContinue,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF2B2F3C),
                ),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _controller,
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(
                  hintText: 'DELETE',
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: Color(0xFFD9DDE8)),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: Color(0xFFD9DDE8)),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  onPressed: _canDelete && !_isDeleting ? _confirmDelete : null,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFE2686E),
                    disabledBackgroundColor: const Color(0xFFF0C8CB),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                    elevation: 0,
                  ),
                  child: Text(
                    _isDeleting ? 'Deleting...' : context.l10n.deleteAccount,
                    style: const TextStyle(
                      fontSize: 16.5,
                      fontWeight: FontWeight.w800,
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
}

class _DangerItem extends StatelessWidget {
  final String text;
  const _DangerItem({required this.text});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            '\u2022',
            style: TextStyle(
              color: Color(0xFFE2686E),
              fontSize: 16,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                color: Color(0xFF6B4A4D),
                fontSize: 14.2,
                height: 1.3,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
