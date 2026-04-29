import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'package:ogrenme_ui_clone/storage/cloud/firestore_paths.dart';

class FirestoreUserProfile {
  const FirestoreUserProfile({
    required this.uid,
    this.email,
    this.displayName,
    this.photoUrl,
    required this.isAnonymous,
  });

  final String uid;
  final String? email;
  final String? displayName;
  final String? photoUrl;
  final bool isAnonymous;

  factory FirestoreUserProfile.fromFirebaseUser(User user) {
    return FirestoreUserProfile(
      uid: user.uid,
      email: user.email,
      displayName: user.displayName,
      photoUrl: user.photoURL,
      isAnonymous: user.isAnonymous,
    );
  }
}

class FirestoreUserProfileService {
  FirestoreUserProfileService({
    FirebaseFirestore? firestore,
  }) : _firestore = firestore ?? FirebaseFirestore.instance;

  static final FirestoreUserProfileService instance =
      FirestoreUserProfileService();

  final FirebaseFirestore _firestore;

  Future<Map<String, dynamic>?> loadProfile(String uid) async {
    final snapshot = await FirestorePaths.userDoc(_firestore, uid).get();
    return snapshot.data();
  }

  Future<void> upsertProfile(FirestoreUserProfile profile) async {
    final doc = FirestorePaths.userDoc(_firestore, profile.uid);
    final existing = await doc.get();
    final payload = <String, Object?>{
      'uid': profile.uid,
      'email': profile.email,
      'displayName': profile.displayName,
      'photoUrl': profile.photoUrl,
      'isAnonymous': profile.isAnonymous,
      'updatedAt': FieldValue.serverTimestamp(),
      'lastLoginAt': FieldValue.serverTimestamp(),
    };
    if (!existing.exists) {
      payload['createdAt'] = FieldValue.serverTimestamp();
    }
    await doc.set(payload, SetOptions(merge: true));
  }
}
