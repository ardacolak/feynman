import 'package:flutter/material.dart';
import 'package:ogrenme_ui_clone/localization/l10n.dart';
import 'package:ogrenme_ui_clone/features/library/application/library_folder_service.dart';

class CreateFolderScreen extends StatefulWidget {
  final Set<String> existingNames;

  const CreateFolderScreen({
    super.key,
    required this.existingNames,
  });

  @override
  State<CreateFolderScreen> createState() => _CreateFolderScreenState();
}

class _CreateFolderScreenState extends State<CreateFolderScreen> {
  late final TextEditingController _nameController;
  String? _errorText;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController();
    _nameController.addListener(() {
      if (!mounted) return;
      setState(() => _errorText = null);
    });
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  String get _trimmedName => _nameController.text.trim();

  String? _validateName(String raw) {
    final name = raw.trim();
    if (name.isEmpty) return context.l10n.folderNameRequired;
    if (name.length > 25) return context.l10n.folderNameTooLong;
    if (name.toLowerCase() == 'all notes') {
      return context.l10n.folderNameReserved;
    }
    final lower = name.toLowerCase();
    final exists =
        widget.existingNames.any((entry) => entry.toLowerCase() == lower);
    if (exists) return context.l10n.folderNameExists;
    return null;
  }

  void _submit() {
    final validation = _validateName(_nameController.text);
    if (validation != null) {
      setState(() => _errorText = validation);
      return;
    }
    _createFolder();
  }

  Future<void> _createFolder() async {
    final created = await LibraryFolderService.createFolder(_trimmedName);
    if (!mounted) return;
    if (!created) {
      setState(() => _errorText = context.l10n.folderNameExists);
      return;
    }
    Navigator.of(context).pop(_trimmedName);
  }

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final width = media.size.width;
    final scale = (width / 390).clamp(0.92, 1.02);
    double fs(double base, {double min = 12, double max = 24}) =>
        (base * scale).clamp(min, max);
    final charCount = _nameController.text.length.clamp(0, 25);
    final isEnabled = _validateName(_nameController.text) == null;

    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      child: Scaffold(
        backgroundColor: const Color(0xFFF2F2F4),
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Align(
                  alignment: Alignment.centerLeft,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(18),
                    onTap: () => Navigator.of(context).pop(),
                    child: Ink(
                      width: 32,
                      height: 32,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(color: const Color(0xFFAAAFBC)),
                      ),
                      child: const Icon(Icons.close_rounded, size: 18),
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                Center(
                  child: Container(
                    width: 64,
                    height: 64,
                    decoration: BoxDecoration(
                      color: const Color(0xFFEDEDF8),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.create_new_folder_rounded,
                      color: Color(0xFF7D7EF1),
                      size: 32,
                    ),
                  ),
                ),
                const SizedBox(height: 28),
                Text(
                  context.l10n.folderNameLabel,
                  style: TextStyle(
                    fontSize: fs(18, min: 15, max: 20),
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFF171A21),
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  key: const Key('createFolderNameInput'),
                  controller: _nameController,
                  maxLength: 25,
                  autofocus: true,
                  textInputAction: TextInputAction.done,
                  onSubmitted: (_) => _submit(),
                  style: TextStyle(
                    fontSize: fs(16, min: 14, max: 17),
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF1D2028),
                  ),
                  decoration: InputDecoration(
                    hintText: context.l10n.enterFolderName,
                    hintStyle: TextStyle(
                      fontSize: fs(16, min: 14, max: 17),
                      fontWeight: FontWeight.w600,
                      color: const Color(0xFF6B7280),
                    ),
                    counterText: '',
                    errorText: _errorText,
                    filled: true,
                    fillColor: Colors.white,
                    contentPadding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 14),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: const BorderSide(color: Color(0xFFD0D4DD)),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: const BorderSide(color: Color(0xFFD0D4DD)),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: const BorderSide(
                        color: Color(0xFF8E94E7),
                        width: 1.5,
                      ),
                    ),
                  ),
                ),
                Align(
                  alignment: Alignment.centerRight,
                  child: Text(
                    '$charCount/25',
                    key: const Key('createFolderCharCount'),
                    style: TextStyle(
                      fontSize: fs(13, min: 12, max: 14),
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFF5D6473),
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: Stack(
                    children: [
                      Positioned(
                        left: 0,
                        right: 0,
                        bottom: 0,
                        child: Container(
                          height: 9,
                          decoration: BoxDecoration(
                            color: isEnabled
                                ? const Color(0xFF666B78)
                                : const Color(0xFF8C8F95),
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                      ),
                      Positioned(
                        left: 0,
                        right: 0,
                        top: 0,
                        child: Material(
                          color: Colors.transparent,
                          child: InkWell(
                            key: const Key('createFolderSubmitButton'),
                            borderRadius: BorderRadius.circular(10),
                            onTap: isEnabled ? _submit : null,
                            child: Ink(
                              height: 44,
                              decoration: BoxDecoration(
                                color: isEnabled
                                    ? const Color(0xFF3E4148)
                                    : const Color(0xFFA7A8AA),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Container(
                                    width: 22,
                                    height: 22,
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFA09CFF),
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                    child: const Icon(
                                      Icons.create_new_folder_rounded,
                                      size: 14,
                                      color: Colors.white,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    context.l10n.createFolderCta,
                                    style: TextStyle(
                                      fontSize: fs(16, min: 15, max: 17),
                                      fontWeight: FontWeight.w700,
                                      color: isEnabled
                                          ? Colors.white
                                          : const Color(0xFFD8D9DB),
                                    ),
                                  ),
                                ],
                              ),
                            ),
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
      ),
    );
  }
}
