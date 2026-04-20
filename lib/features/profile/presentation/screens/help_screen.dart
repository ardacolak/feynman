import 'package:flutter/material.dart';
import 'package:ogrenme_ui_clone/localization/l10n.dart';
import 'package:ogrenme_ui_clone/support/external_actions.dart';

class HelpScreen extends StatefulWidget {
  const HelpScreen({super.key});

  @override
  State<HelpScreen> createState() => _HelpScreenState();
}

class _HelpScreenState extends State<HelpScreen> {
  final TextEditingController _bugController = TextEditingController();

  @override
  void dispose() {
    _bugController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF6F6F8),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF6F6F8),
        elevation: 0,
        title: Text(
          context.l10n.getHelp,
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
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: const Color(0xFFE6E8EE)),
                ),
                child: Column(
                  children: [
                    _FaqTile(
                      question: context.l10n.faqCreateNoteQuestion,
                      answer: context.l10n.faqCreateNoteAnswer,
                    ),
                    const Divider(
                        height: 1, thickness: 1, color: Color(0xFFEDEEF2)),
                    _FaqTile(
                      question: context.l10n.faqRestoreQuestion,
                      answer: context.l10n.faqRestoreAnswer,
                    ),
                    const Divider(
                        height: 1, thickness: 1, color: Color(0xFFEDEEF2)),
                    _FaqTile(
                      question: context.l10n.faqChangeLanguageQuestion,
                      answer: context.l10n.faqChangeLanguageAnswer,
                    ),
                    const Divider(
                        height: 1, thickness: 1, color: Color(0xFFEDEEF2)),
                    _FaqTile(
                      question: context.l10n.faqContactSupportQuestion,
                      answer: context.l10n.faqContactSupportAnswer,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Container(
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
                      context.l10n.contactSupport,
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF171923),
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'support@feynman.ai',
                      style: TextStyle(
                        fontSize: 14.5,
                        color: Color(0xFF6A7180),
                      ),
                    ),
                    const SizedBox(height: 10),
                    SizedBox(
                      height: 46,
                      child: ElevatedButton(
                        onPressed: () async {
                          await ExternalActions.openSupportEmail(context);
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF2F343C),
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          elevation: 0,
                        ),
                        child: Text(
                          context.l10n.sendEmail,
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Container(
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
                      context.l10n.reportBug,
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF171923),
                      ),
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: _bugController,
                      minLines: 4,
                      maxLines: 6,
                      decoration: InputDecoration(
                        hintText: context.l10n.bugDescriptionHint,
                        hintStyle: const TextStyle(color: Color(0xFF9AA0AC)),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide:
                              const BorderSide(color: Color(0xFFD8DCE7)),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide:
                              const BorderSide(color: Color(0xFFD8DCE7)),
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    SizedBox(
                      height: 46,
                      child: ElevatedButton(
                        onPressed: () async {
                          final messenger = ScaffoldMessenger.of(context);
                          final bugReportDraftOpened =
                              context.l10n.bugReportDraftOpened;
                          final sent = await ExternalActions.openBugReport(
                            context,
                            description: _bugController.text,
                          );
                          if (!mounted || !sent) return;
                          _bugController.clear();
                          messenger.showSnackBar(
                            SnackBar(
                              content: Text(bugReportDraftOpened),
                            ),
                          );
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF2F343C),
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          elevation: 0,
                        ),
                        child: Text(
                          context.l10n.submit,
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                      ),
                    ),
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

class _FaqTile extends StatelessWidget {
  final String question;
  final String answer;
  const _FaqTile({required this.question, required this.answer});

  @override
  Widget build(BuildContext context) {
    return ExpansionTile(
      tilePadding: const EdgeInsets.symmetric(horizontal: 14),
      childrenPadding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
      iconColor: const Color(0xFF616978),
      collapsedIconColor: const Color(0xFF616978),
      title: Text(
        question,
        style: const TextStyle(
          fontSize: 15.8,
          fontWeight: FontWeight.w700,
          color: Color(0xFF1D2030),
        ),
      ),
      children: [
        Align(
          alignment: Alignment.centerLeft,
          child: Text(
            answer,
            style: const TextStyle(
              fontSize: 14.2,
              color: Color(0xFF616978),
              height: 1.35,
            ),
          ),
        ),
      ],
    );
  }
}
