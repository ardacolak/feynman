import 'package:firebase_auth/firebase_auth.dart';
import 'package:ogrenme_ui_clone/features/auth/application/auth_service.dart';
import 'package:ogrenme_ui_clone/features/auth/application/guest_session.dart';
import 'package:ogrenme_ui_clone/features/library/data/library_store.dart';
import 'package:ogrenme_ui_clone/features/progress/application/focus_session_controller.dart';
import 'package:ogrenme_ui_clone/storage/study_database.dart';
import 'package:ogrenme_ui_clone/features/subscription/application/generation_access_service.dart';
import 'package:ogrenme_ui_clone/features/subscription/application/subscription_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AccountDeletionResult {
  const AccountDeletionResult({
    required this.localDataCleared,
    required this.remoteAccountDeleted,
    required this.requiresManualFollowUp,
    this.message,
  });

  final bool localDataCleared;
  final bool remoteAccountDeleted;
  final bool requiresManualFollowUp;
  final String? message;
}

class AccountDeletionService {
  AccountDeletionService._();

  static final AccountDeletionService instance = AccountDeletionService._();

  Future<AccountDeletionResult> deleteCurrentAccount() async {
    final user = AuthService.instance.currentUser;
    final hadAuthenticatedUser = user != null;

    FirebaseAuthException? remoteFailure;
    if (user != null) {
      try {
        await user.delete();
      } on FirebaseAuthException catch (error) {
        remoteFailure = error;
      }
    }

    await _clearLocalData();

    if (!hadAuthenticatedUser) {
      return const AccountDeletionResult(
        localDataCleared: true,
        remoteAccountDeleted: false,
        requiresManualFollowUp: true,
        message: 'Local study data was removed from this device.',
      );
    }

    if (remoteFailure == null) {
      return const AccountDeletionResult(
        localDataCleared: true,
        remoteAccountDeleted: true,
        requiresManualFollowUp: false,
        message: 'Account and local data were removed successfully.',
      );
    }

    return AccountDeletionResult(
      localDataCleared: true,
      remoteAccountDeleted: false,
      requiresManualFollowUp: true,
      message: remoteFailure.code == 'requires-recent-login'
          ? 'Please sign in again to finish deleting your cloud account.'
          : remoteFailure.message ??
              'Cloud account deletion could not be completed.',
    );
  }

  Future<void> _clearLocalData() async {
    try {
      await SubscriptionService.instance.syncCustomerSession();
    } catch (_) {
      // Local cleanup should continue even if billing sync fails.
    }

    await GuestSession.instance.clear();
    await FocusSessionController.instance.clearLocalData();
    await GenerationAccessService.instance.clearLocalData();
    await SubscriptionService.instance.clearLocalState();
    await LibraryStore.instance.clearLocalData();
    await StudyDatabase.instance.deleteDatabaseFile();
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();

    try {
      await AuthService.instance.signOut();
    } catch (_) {
      // Best-effort sign-out after local cleanup.
    }
  }
}
