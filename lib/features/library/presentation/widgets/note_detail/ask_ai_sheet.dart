part of '../../screens/note_detail_screen.dart';

class _AskAiSheet extends StatefulWidget {
  final LibraryWork note;
  final List<LibraryAiChatMessage> initialMessages;
  final LibraryAiService aiService;

  const _AskAiSheet({
    required this.note,
    required this.initialMessages,
    required this.aiService,
  });

  @override
  State<_AskAiSheet> createState() => _AskAiSheetState();
}

class _AskAiSheetState extends State<_AskAiSheet> {
  late final TextEditingController _controller;
  late final ScrollController _scrollController;
  late List<LibraryAiChatMessage> _messages;
  bool _isSending = false;
  String? _errorText;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController();
    _scrollController = ScrollController();
    _messages = List<LibraryAiChatMessage>.from(widget.initialMessages);
  }

  @override
  void dispose() {
    _controller.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final question = _controller.text.trim();
    if (question.isEmpty || _isSending) return;
    final history = List<LibraryAiChatMessage>.from(_messages);
    setState(() {
      _messages = <LibraryAiChatMessage>[
        ..._messages,
        LibraryAiChatMessage(
          role: LibraryAiChatRole.user,
          text: question,
        ),
      ];
      _controller.clear();
      _isSending = true;
      _errorText = null;
    });
    _scrollToBottom();

    try {
      final result = await widget.aiService.askNoteQuestion(
        note: widget.note,
        question: question,
        history: history,
      );
      if (!mounted) return;
      setState(() {
        _messages = <LibraryAiChatMessage>[
          ..._messages,
          LibraryAiChatMessage(
            role: LibraryAiChatRole.assistant,
            text: result.answer,
          ),
        ];
      });
      _scrollToBottom();
    } on GenerationFailureException catch (error) {
      if (!mounted) return;
      setState(() => _errorText = error.message);
    } catch (error) {
      if (!mounted) return;
      setState(() => _errorText = error.toString());
    } finally {
      if (mounted) {
        setState(() => _isSending = false);
      }
    }
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scrollController.hasClients) return;
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent + 72,
        duration: const Duration(milliseconds: 240),
        curve: Curves.easeOut,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return FractionallySizedBox(
      heightFactor: 0.9,
      child: Container(
        decoration: const BoxDecoration(
          color: Color(0xFFF7F8FC),
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: SafeArea(
          top: false,
          child: Column(
            children: [
              const SizedBox(height: 10),
              Container(
                width: 44,
                height: 4,
                decoration: BoxDecoration(
                  color: const Color(0xFFD4D7E1),
                  borderRadius: BorderRadius.circular(99),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 14, 8, 10),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        context.l10n.askAiFeatureLabel,
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.of(context).pop(_messages),
                      icon: const Icon(Icons.close_rounded),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: ListView.builder(
                  controller: _scrollController,
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                  itemCount: _messages.length + (_isSending ? 1 : 0),
                  itemBuilder: (context, index) {
                    if (_isSending && index == _messages.length) {
                      return const Align(
                        alignment: Alignment.centerLeft,
                        child: Padding(
                          padding: EdgeInsets.only(top: 8),
                          child: CircularProgressIndicator(strokeWidth: 2),
                        ),
                      );
                    }
                    final message = _messages[index];
                    final isUser = message.role == LibraryAiChatRole.user;
                    return Align(
                      alignment:
                          isUser ? Alignment.centerRight : Alignment.centerLeft,
                      child: Container(
                        key: Key('askAiMessage_$index'),
                        margin: const EdgeInsets.only(top: 10),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 12,
                        ),
                        constraints: BoxConstraints(
                          maxWidth: MediaQuery.sizeOf(context).width * 0.78,
                        ),
                        decoration: BoxDecoration(
                          color:
                              isUser ? const Color(0xFF2F3542) : Colors.white,
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(
                            color: isUser
                                ? const Color(0xFF2F3542)
                                : const Color(0xFFD9DEEA),
                          ),
                        ),
                        child: Text(
                          message.text,
                          style: TextStyle(
                            height: 1.4,
                            color:
                                isUser ? Colors.white : const Color(0xFF222733),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
              if (_errorText != null)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      _errorText!,
                      style: const TextStyle(
                        color: Color(0xFFB3261E),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              Padding(
                padding: EdgeInsets.fromLTRB(
                  16,
                  0,
                  16,
                  MediaQuery.of(context).viewInsets.bottom + 16,
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        key: const Key('askAiInput'),
                        controller: _controller,
                        minLines: 1,
                        maxLines: 4,
                        decoration: InputDecoration(
                          hintText: context.l10n.askAiPromptHint,
                          border: const OutlineInputBorder(),
                        ),
                        onSubmitted: (_) => _submit(),
                      ),
                    ),
                    const SizedBox(width: 10),
                    FilledButton(
                      key: const Key('askAiSendButton'),
                      onPressed: _isSending ? null : _submit,
                      child: Text(context.l10n.sendPromptLabel),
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
