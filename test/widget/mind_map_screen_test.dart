import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ogrenme_ui_clone/features/create/domain/generation_models.dart';
import 'package:ogrenme_ui_clone/features/library/data/library_store.dart';
import 'package:ogrenme_ui_clone/features/library/presentation/screens/mind_map_screen.dart';
import 'package:ogrenme_ui_clone/features/library/presentation/screens/note_detail_screen.dart';

import '../support/test_utils.dart';

LibraryWork _mindMapNote() {
  return LibraryWork(
    id: 'mind_map_note',
    title: 'Momentum Basics',
    dateTime: DateTime.utc(2026, 3, 5, 10),
    thumbnailType: WorkThumbnailType.book,
    playable: false,
    folderId: LibraryStore.allNotesId,
    source: 'Physics Lesson',
    transcript:
        'Momentum equals mass times velocity. Force applied over time changes the momentum of an object. Impulse helps explain why the change happens.',
    editableBody:
        'Momentum depends on mass and velocity.\n- Momentum depends on velocity\n- Force over time changes momentum\n- Impulse connects force and momentum',
    summary:
        'Momentum is the product of mass and velocity, and it changes when force acts over time.',
    keyPoints: const <String>[
      'Momentum depends on velocity',
      'Force over time changes momentum',
      'Impulse connects force and momentum',
    ],
    citations: const <SourceCitation>[
      SourceCitation(
        label: 'Physics Lesson',
        snippet: 'Momentum equals mass times velocity.',
      ),
      SourceCitation(
        label: 'Impulse Note',
        snippet: 'A force applied over time changes momentum.',
      ),
    ],
  );
}

LibraryWork _denseMindMapNote() {
  return LibraryWork(
    id: 'dense_mind_map_note',
    title: 'HyperBoard Gelistirici Rehberi',
    dateTime: DateTime.utc(2026, 3, 5, 10),
    thumbnailType: WorkThumbnailType.book,
    playable: false,
    folderId: LibraryStore.allNotesId,
    source: 'Example Library',
    transcript:
        'This guide explains the HyperBoard developer setup, architecture, and usage flow for contributors.',
    editableBody:
        'HyperBoard developer guide covers setup steps, architectural decisions, and common development workflows for contributors.',
    summary: 'A seeded note that explains contributor setup and architecture.',
    keyPoints: const <String>[
      'Project setup steps for contributors',
      'Architecture and workflow overview',
      'Development conventions and usage flow',
    ],
    citations: const <SourceCitation>[
      SourceCitation(
        label: 'Example Library',
        snippet:
            'This guide explains the HyperBoard developer setup, architecture, and usage flow for contributors.',
      ),
    ],
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  installOverflowErrorFilter();

  setUp(() async {
    await prepareTestPrefs();
  });

  testWidgets('mind map screen renders radial layout and switches branches', (
    tester,
  ) async {
    await pumpRoute(
      tester,
      MindMapScreen(note: _mindMapNote()),
      size: const Size(390, 844),
      languageCode: 'en',
    );
    await advance(tester, 600);

    expect(find.byKey(const Key('mindMapScreen')), findsOneWidget);
    expect(find.byKey(const Key('mindMapRootNode')), findsOneWidget);
    expect(find.byKey(const Key('mindMapBranch_key_points')), findsOneWidget);
    expect(find.byKey(const Key('mindMapLeaf_key_points_0')), findsOneWidget);
    expect(find.text('Momentum depends on velocity'), findsWidgets);

    await tester.ensureVisible(find.byKey(const Key('mindMapChip_sources')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('mindMapChip_sources')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('mindMapLeaf_sources_0')), findsOneWidget);
    expect(find.text('Physics Lesson'), findsWidgets);
    expect(drainWidgetExceptions(tester), isEmpty);
  });

  testWidgets('note detail opens the redesigned mind map screen',
      (tester) async {
    await pumpRoute(
      tester,
      NoteDetailScreen(note: _mindMapNote()),
      size: const Size(390, 844),
      languageCode: 'en',
    );
    await advance(tester, 500);

    await tester.ensureVisible(find.byKey(const Key('noteActionMindMap')));
    await tester.tap(find.byKey(const Key('noteActionMindMap')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('mindMapScreen')), findsOneWidget);
    expect(drainWidgetExceptions(tester), isEmpty);
  });

  testWidgets(
      'mind map keeps nodes separated and supports drag on dense mobile layout',
      (
    tester,
  ) async {
    await pumpRoute(
      tester,
      MindMapScreen(note: _denseMindMapNote()),
      size: const Size(390, 844),
      languageCode: 'tr',
    );
    await advance(tester, 600);
    await tester.pumpAndSettle();

    final rootRect = tester.getRect(find.byKey(const Key('mindMapRootNode')));
    final branchRect =
        tester.getRect(find.byKey(const Key('mindMapBranch_key_points')));
    final firstLeafRect =
        tester.getRect(find.byKey(const Key('mindMapLeaf_key_points_0')));
    final secondLeafRect =
        tester.getRect(find.byKey(const Key('mindMapLeaf_key_points_1')));
    final thirdLeafRect =
        tester.getRect(find.byKey(const Key('mindMapLeaf_key_points_2')));
    final viewportSize =
        tester.getSize(find.byKey(const Key('mindMapViewport')));
    final canvasSize = tester.getSize(find.byKey(const Key('mindMapCanvas')));

    expect(rootRect.overlaps(branchRect), isFalse);
    expect(rootRect.overlaps(firstLeafRect), isFalse);
    expect(firstLeafRect.overlaps(secondLeafRect), isFalse);
    expect(secondLeafRect.overlaps(thirdLeafRect), isFalse);
    expect(canvasSize.width, greaterThan(viewportSize.width + 120));
    expect(canvasSize.height, greaterThan(viewportSize.height + 80));

    final centerBefore =
        tester.getCenter(find.byKey(const Key('mindMapRootNode')));
    await tester.drag(
      find.byKey(const Key('mindMapViewport')),
      const Offset(-80, -40),
    );
    await tester.pumpAndSettle();
    final centerAfter =
        tester.getCenter(find.byKey(const Key('mindMapRootNode')));

    expect(centerAfter, isNot(centerBefore));
    expect(drainWidgetExceptions(tester), isEmpty);
  });
}
