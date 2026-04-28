import 'package:flutter/foundation.dart';
import 'package:ogrenme_ui_clone/features/auth/application/auth_service.dart';
import 'package:ogrenme_ui_clone/features/progress/data/local_goal_progress_repository.dart';
import 'package:ogrenme_ui_clone/features/progress/domain/goal_progress_models.dart';
import 'package:ogrenme_ui_clone/features/progress/domain/goal_progress_repository.dart';

class WeeklyGoalStatsController extends ChangeNotifier {
  WeeklyGoalStatsController({
    GoalProgressRepository? repository,
    DateTime Function()? now,
  })  : _repository = repository ?? LocalGoalProgressRepository(),
        _now = now ?? DateTime.now,
        _selectedWeek = WeekReference.fromDate((now ?? DateTime.now)());

  final GoalProgressRepository _repository;
  final DateTime Function() _now;

  WeekReference _selectedWeek;
  StatsPeriod _selectedPeriod = StatsPeriod.weekly;
  WeeklyGoalProgress? _progress;
  Object? _error;
  bool _isLoading = true;
  bool _isRefreshing = false;
  int _requestSerial = 0;

  WeekReference get selectedWeek => _selectedWeek;

  StatsPeriod get selectedPeriod => _selectedPeriod;

  WeeklyGoalProgress? get progress => _progress;

  bool get isInitialLoading => _isLoading && _progress == null;

  bool get isRefreshing => _isRefreshing;

  bool get isWeeklyMode => _selectedPeriod == StatsPeriod.weekly;

  String? get errorMessage => _error == null ? null : 'Veriler yüklenemedi';

  Future<void> initialize() => _loadWeek(_selectedWeek);

  Future<void> reload() => _loadWeek(_selectedWeek);

  Future<void> selectPeriod(StatsPeriod period) async {
    if (_selectedPeriod == period) return;
    _selectedPeriod = period;
    _error = null;

    if (period == StatsPeriod.weekly) {
      await _loadWeek(_selectedWeek);
      return;
    }

    _isLoading = false;
    _isRefreshing = false;
    notifyListeners();
  }

  Future<void> goToPreviousWeek() async {
    _selectedWeek = _selectedWeek.previous();
    await _loadWeek(_selectedWeek);
  }

  Future<void> goToNextWeek() async {
    _selectedWeek = _selectedWeek.next();
    await _loadWeek(_selectedWeek);
  }

  Future<void> jumpToCurrentWeek() async {
    _selectedWeek = WeekReference.fromDate(_now());
    await _loadWeek(_selectedWeek);
  }

  Future<void> _loadWeek(WeekReference week) async {
    final requestId = ++_requestSerial;
    final hasExistingProgress = _progress != null;
    _selectedWeek = week;
    _error = null;
    if (hasExistingProgress) {
      _isRefreshing = true;
    } else {
      _isLoading = true;
    }
    notifyListeners();

    try {
      final weeklyProgress = await _repository.getWeeklyProgress(
        userId: AuthService.instance.currentUser?.uid ?? 'guest-local',
        year: week.year,
        weekNumber: week.weekNumber,
      );

      if (requestId != _requestSerial) return;

      _progress = weeklyProgress;
      _error = null;
    } catch (error) {
      if (requestId != _requestSerial) return;
      _error = error;
    } finally {
      if (requestId != _requestSerial) return;
      _isLoading = false;
      _isRefreshing = false;
      notifyListeners();
    }
  }
}
