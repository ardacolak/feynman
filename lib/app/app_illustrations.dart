class AppIllustrations {
  AppIllustrations._();

  static const String _brandingRoot = 'assets/branding';
  static const String appLogo = '$_brandingRoot/app_logo.png';
}

/// Welcome and first-run education themed art.
class WelcomeIllustrations {
  WelcomeIllustrations._();

  static const String hero =
      '${AppIllustrations._brandingRoot}/education_learning_time_transparent.png';
}

/// Core Feynman AI hero art used for learning-focused surfaces.
class FeynmanIllustrations {
  FeynmanIllustrations._();

  static const String hero =
      '${AppIllustrations._brandingRoot}/feynman_start_hero.png';
}

/// Home-screen card art mapped by the content of each card.
class HomeIllustrations {
  HomeIllustrations._();

  static const String feynmanCard =
      '${AppIllustrations._brandingRoot}/bottom_left_bear_variant (1).png';
  static const String backToSchoolCard =
      '${AppIllustrations._brandingRoot}/back_to_school_bear_school_supplies_optimized.png';
  static const String createNotesCard =
      '${AppIllustrations._brandingRoot}/create_notes_study_scene.png';
}

/// Library and practice screens share a calmer reading mascot.
class LibraryIllustrations {
  LibraryIllustrations._();

  static const String readingMascot =
      '${AppIllustrations._brandingRoot}/Sevimli ay\u0131 kitap okuyor.png';
}

/// Progress-specific art and study room snapshots.
class ProgressIllustrations {
  ProgressIllustrations._();

  static const String headerMascot = FeynmanIllustrations.hero;
  static const String roomCompanionMascot = FeynmanIllustrations.hero;
  static const String studyRoomScene =
      '${AppIllustrations._brandingRoot}/progress_room/scene.png';
  static const String day1Unlock =
      '${AppIllustrations._brandingRoot}/progress_room/day_1.png';
  static const String day3Unlock =
      '${AppIllustrations._brandingRoot}/progress_room/day_3.png';
  static const String day5Unlock =
      '${AppIllustrations._brandingRoot}/progress_room/day_5.png';
  static const String day7Unlock =
      '${AppIllustrations._brandingRoot}/progress_room/day_7.png';
  static const String day10Unlock =
      '${AppIllustrations._brandingRoot}/progress_room/day_10.png';
  static const String day14Unlock =
      '${AppIllustrations._brandingRoot}/progress_room/day_14.png';
}
