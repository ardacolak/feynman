import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ogrenme_ui_clone/features/feynman/application/feynman_coach_service.dart';
import 'package:ogrenme_ui_clone/features/feynman/domain/feynman_models.dart';
import 'package:ogrenme_ui_clone/features/feynman/data/live_feynman_coach_service.dart';

class _StubFallbackCoach implements FeynmanCoachService {
  const _StubFallbackCoach();

  @override
  Future<FeynmanAnalysis> analyzeFirstExplanation({
    required FeynmanTopic topic,
    required String explanation,
  }) async {
    return const FeynmanAnalysis(
      simplicityScore: 55,
      clarityScore: 58,
      technicalTermCount: 2,
      hardSentenceCount: 1,
      missingPointCount: 1,
      hasTechnicalWarning: false,
      hasHardSentenceWarning: true,
      hasExample: false,
      hasCauseEffect: false,
      coachMessage: 'Fallback analysis',
      wins: <String>['Fallback win'],
      detectedGaps: <FeynmanGap>[
        FeynmanGap(
          id: 'fallback_gap',
          title: 'Need an example',
          detail: 'Add a simple example.',
          actionLabel: 'Rewrite',
          rewriteHint: 'Use one everyday example.',
        ),
      ],
    );
  }

  @override
  FeynmanTopic buildTopic(
    String rawTopic, {
    bool sourcedFromNotes = false,
  }) {
    return FeynmanTopic(
      id: 'fallback_topic',
      title: rawTopic,
      description: 'Fallback topic description',
      difficulty: FeynmanTopicDifficulty.starter,
      estimatedDuration: const Duration(minutes: 8),
      sourcedFromNotes: sourcedFromNotes,
    );
  }

  @override
  Future<FeynmanSessionRecord> finalizeSession({
    required FeynmanTopic topic,
    required String firstExplanation,
    required String rewrittenExplanation,
    required FeynmanAnalysis initialAnalysis,
  }) async {
    return FeynmanSessionRecord(
      topicId: topic.id,
      topicTitle: topic.title,
      userFirstExplanation: firstExplanation,
      detectedGaps: initialAnalysis.detectedGaps,
      clarityScore: 60,
      simplicityScore: 62,
      technicalTermCount: 1,
      rewrittenExplanation: rewrittenExplanation,
      finalSummary: 'Fallback final summary',
      completedAt: DateTime.utc(2026, 3, 22),
      streakImpact: 1,
      reviewDueDate: DateTime.utc(2026, 3, 24),
      strengths: const <String>['Fallback strength'],
      finalImprovementAreas: const <String>['Fallback improvement'],
      gamification: const FeynmanGamificationSnapshot(
        streakDays: 3,
        weeklyGoalProgress: 2,
        weeklyGoalTarget: 4,
        achievements: <FeynmanAchievement>[
          FeynmanAchievement(
            id: 'fallback',
            title: 'Fallback',
            detail: 'Fallback achievement',
            icon: Icons.auto_awesome_rounded,
          ),
        ],
        reviewSuggestion: 'Fallback review suggestion',
      ),
    );
  }

  @override
  String rewriteHintForGap(FeynmanGap gap) => gap.rewriteHint;

  @override
  List<FeynmanTopic> suggestedTopics() {
    return <FeynmanTopic>[
      buildTopic('Fallback topic'),
    ];
  }
}

void main() {
  group('LiveFeynmanCoachService', () {
    const topic = FeynmanTopic(
      id: 'photosynthesis',
      title: 'Photosynthesis',
      description: 'Explain how plants turn sunlight into energy.',
      difficulty: FeynmanTopicDifficulty.starter,
      estimatedDuration: Duration(minutes: 9),
    );

    test('uses AI response for first-pass analysis when configured', () async {
      FeynmanCoachRequest? capturedRequest;
      final service = LiveFeynmanCoachService(
        enabled: true,
        model: 'gemini-2.5-flash-lite',
        useVertexBackend: false,
        location: 'us-central1',
        requestRunner: (request) async {
          capturedRequest = request;
          return FeynmanCoachResponse(
            text: jsonEncode(
              <String, Object?>{
                'simplicityScore': 82,
                'clarityScore': 85,
                'technicalTermCount': 1,
                'hardSentenceCount': 0,
                'missingPointCount': 1,
                'hasTechnicalWarning': false,
                'hasHardSentenceWarning': false,
                'hasExample': true,
                'hasCauseEffect': true,
                'coachMessage': 'Clear and beginner-friendly.',
                'wins': <String>[
                  'You used a simple explanation.',
                  'The example helps.',
                ],
                'detectedGaps': <Map<String, String>>[
                  <String, String>{
                    'id': 'example_depth',
                    'title': 'Example can go deeper',
                    'detail': 'Add one more concrete example.',
                    'actionLabel': 'Add detail',
                    'rewriteHint': 'Show one more concrete example.',
                  },
                ],
              },
            ),
          );
        },
      );

      final analysis = await service.analyzeFirstExplanation(
        topic: topic,
        explanation:
            'Plants use sunlight like a tiny kitchen to make food for themselves.',
      );

      expect(capturedRequest, isNotNull);
      expect(capturedRequest!.prompt, contains(topic.title));
      expect(analysis.simplicityScore, 82);
      expect(analysis.clarityScore, 85);
      expect(analysis.detectedGaps.single.title, 'Example can go deeper');
      expect(analysis.coachMessage, 'Clear and beginner-friendly.');
    });

    test('falls back to heuristic coach when live path is disabled', () async {
      const fallbackCoach = _StubFallbackCoach();
      final service = LiveFeynmanCoachService(
        enabled: false,
        model: 'gemini-2.5-flash-lite',
        useVertexBackend: false,
        location: 'us-central1',
        fallbackCoach: fallbackCoach,
      );

      final analysis = await service.analyzeFirstExplanation(
        topic: topic,
        explanation: 'Photosynthesis uses sunlight.',
      );

      expect(analysis.coachMessage, 'Fallback analysis');
      expect(service.suggestedTopics().single.title, 'Fallback topic');
    });

    test('finalizeSession builds final summary from live comparison output',
        () async {
      int callCount = 0;
      final service = LiveFeynmanCoachService(
        enabled: true,
        model: 'gemini-2.5-flash-lite',
        useVertexBackend: false,
        location: 'us-central1',
        requestRunner: (_) async {
          callCount++;
          if (callCount == 1) {
            return FeynmanCoachResponse(
              text: jsonEncode(
                <String, Object?>{
                  'simplicityScore': 88,
                  'clarityScore': 90,
                  'technicalTermCount': 0,
                  'hardSentenceCount': 0,
                  'missingPointCount': 0,
                  'hasTechnicalWarning': false,
                  'hasHardSentenceWarning': false,
                  'hasExample': true,
                  'hasCauseEffect': true,
                  'coachMessage': 'The rewrite is very clear.',
                  'wins': <String>[
                    'The rewrite is simpler.',
                    'The example is clearer.',
                  ],
                  'detectedGaps': <Object>[],
                },
              ),
            );
          }
          return FeynmanCoachResponse(
            text: jsonEncode(
              <String, Object?>{
                'finalSummary':
                    'The rewrite explains the idea in simpler language and keeps the main cause-and-effect chain.',
                'strengths': <String>[
                  'The rewrite is easier to follow.',
                  'The example feels concrete.',
                ],
                'finalImprovementAreas': <String>[
                  'Repeat the explanation once more tomorrow.',
                ],
                'reviewSuggestion':
                    'Review this topic again in two days with one short explanation.',
              },
            ),
          );
        },
      );

      const initialAnalysis = FeynmanAnalysis(
        simplicityScore: 60,
        clarityScore: 64,
        technicalTermCount: 2,
        hardSentenceCount: 1,
        missingPointCount: 1,
        hasTechnicalWarning: false,
        hasHardSentenceWarning: true,
        hasExample: false,
        hasCauseEffect: false,
        coachMessage: 'Initial coach message',
        wins: <String>['Initial win'],
        detectedGaps: <FeynmanGap>[
          FeynmanGap(
            id: 'cause_effect',
            title: 'Missing cause and effect',
            detail: 'Explain why the process happens.',
            actionLabel: 'Rewrite',
            rewriteHint: 'Add one cause-and-effect sentence.',
          ),
        ],
      );

      final session = await service.finalizeSession(
        topic: topic,
        firstExplanation: 'Plants use sunlight.',
        rewrittenExplanation:
            'Plants use sunlight to make food, so they can store energy and grow.',
        initialAnalysis: initialAnalysis,
      );

      expect(session.simplicityScore, 88);
      expect(session.clarityScore, 90);
      expect(
        session.finalSummary,
        contains('simpler language'),
      );
      expect(session.strengths, isNotEmpty);
      expect(session.gamification.reviewSuggestion, contains('two days'));
      expect(session.gamification.achievements, isNotEmpty);
    });
  });
}
