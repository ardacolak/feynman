import 'package:flutter_test/flutter_test.dart';

import 'package:ogrenme_ui_clone/features/ai/data/datasources/ai_cache_datasource.dart';
import 'package:ogrenme_ui_clone/features/ai/domain/entities/ai_action.dart';
import 'package:ogrenme_ui_clone/features/ai/domain/entities/note_context.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('fingerprint changes when note context or history changes', () {
    final datasource = AiCacheDatasource();
    const firstContext = NoteContext(
      noteId: 'note_1',
      title: 'ATP',
      summary: 'ATP stores usable energy.',
      keyPoints: <String>['Energy storage'],
      noteBody: 'ATP helps cells perform work.',
    );
    const secondContext = NoteContext(
      noteId: 'note_2',
      title: 'Mitochondria',
      summary: 'Mitochondria produce ATP.',
      keyPoints: <String>['ATP production'],
      noteBody: 'Mitochondria convert glucose into ATP.',
    );

    final base = datasource.fingerprint(
      action: AiAction.askAboutNote,
      promptVersion: 'v1',
      modelName: 'gemini-2.5-flash-lite',
      input: 'Explain this note',
      noteContext: firstContext,
      history: const <String>['Q: what is ATP?', 'A: usable energy'],
    );
    final differentHistory = datasource.fingerprint(
      action: AiAction.askAboutNote,
      promptVersion: 'v1',
      modelName: 'gemini-2.5-flash-lite',
      input: 'Explain this note',
      noteContext: firstContext,
      history: const <String>['Q: what is ATP?', 'A: stored energy'],
    );
    final differentContext = datasource.fingerprint(
      action: AiAction.askAboutNote,
      promptVersion: 'v1',
      modelName: 'gemini-2.5-flash-lite',
      input: 'Explain this note',
      noteContext: secondContext,
      history: const <String>['Q: what is ATP?', 'A: usable energy'],
    );

    expect(differentHistory, isNot(base));
    expect(differentContext, isNot(base));
  });
}
