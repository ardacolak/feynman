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
      'Collaboration patterns for contributors',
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

  testWidgets('mind map screen renders interactive canvas with controls', (
    tester,
  ) async {
    await pumpRoute(
      tester,
      MindMapScreen(note: _mindMapNote()),
      size: const Size(390, 844),
      languageCode: 'en',
    );
    await advance(tester, 700);

    expect(find.byKey(const Key('mindMapScreen')), findsOneWidget);
    expect(find.byKey(const Key('mindMapViewport')), findsOneWidget);
    expect(find.byKey(const Key('mindMapCanvas')), findsOneWidget);
    expect(find.byKey(const Key('mindMapRootNode')), findsOneWidget);
    expect(find.byKey(const Key('mindMapFitToScreenButton')), findsOneWidget);
    expect(find.byKey(const Key('mindMapZoomInButton')), findsOneWidget);
    expect(find.byKey(const Key('mindMapZoomOutButton')), findsOneWidget);
    expect(find.byKey(const Key('mindMapBackButton')), findsOneWidget);
    expect(find.byKey(const Key('mindMapTopActionButton')), findsOneWidget);
    expect(find.text('Momentum Basics'), findsOneWidget);
    expect(find.byKey(const Key('mindMapSelectedNode_documentation')),
        findsOneWidget);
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
    expect(find.byKey(const Key('mindMapRootNode')), findsOneWidget);

    await tester.tap(find.byKey(const Key('mindMapBackButton')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('mindMapScreen')), findsNothing);
    expect(find.byKey(const Key('noteActionMindMap')), findsOneWidget);
    expect(drainWidgetExceptions(tester), isEmpty);
  });

  testWidgets('mind map supports node drag, canvas pan and fit controls', (
    tester,
  ) async {
    await pumpRoute(
      tester,
      MindMapScreen(note: _denseMindMapNote()),
      size: const Size(390, 844),
      languageCode: 'tr',
    );
    await advance(tester, 700);
    await tester.pumpAndSettle();

    final draggableNode = find.byKey(const Key('mindMapNode_primary_0'));
    final nodeRectBefore = tester.getRect(draggableNode);

    final gesture = await tester.startGesture(tester.getCenter(draggableNode));
    await tester.pump();
    await gesture.moveBy(const Offset(34, -26));
    await tester.pump(const Duration(milliseconds: 50));

    expect(
        find.byKey(const Key('mindMapDraggingNode_primary_0')), findsOneWidget);
    final nodeRectDuringDrag = tester.getRect(draggableNode);
    expect(nodeRectDuringDrag.topLeft, isNot(nodeRectBefore.topLeft));

    await gesture.up();
    await tester.pumpAndSettle();

    final rootRectBeforePan =
        tester.getRect(find.byKey(const Key('mindMapRootNode')));
    await tester.dragFrom(
      tester.getTopLeft(find.byKey(const Key('mindMapViewport'))) +
          const Offset(26, 26),
      const Offset(-90, -60),
    );
    await tester.pumpAndSettle();

    final rootRectAfterPan =
        tester.getRect(find.byKey(const Key('mindMapRootNode')));
    expect(rootRectAfterPan.center, isNot(rootRectBeforePan.center));

    final rootWidthBeforeZoom = rootRectAfterPan.width;
    await tester.tap(find.byKey(const Key('mindMapZoomInButton')));
    await tester.pumpAndSettle();
    final rootRectAfterZoomIn =
        tester.getRect(find.byKey(const Key('mindMapRootNode')));
    expect(rootRectAfterZoomIn.width, greaterThan(rootWidthBeforeZoom));

    await tester.tap(find.byKey(const Key('mindMapFitToScreenButton')));
    await tester.pumpAndSettle();
    final rootRectAfterFit =
        tester.getRect(find.byKey(const Key('mindMapRootNode')));
    expect(
      (rootRectAfterFit.center.dx - rootRectBeforePan.center.dx).abs(),
      lessThan(18),
    );
    expect(
      (rootRectAfterFit.center.dy - rootRectBeforePan.center.dy).abs(),
      lessThan(18),
    );
    expect(drainWidgetExceptions(tester), isEmpty);
  });
}
