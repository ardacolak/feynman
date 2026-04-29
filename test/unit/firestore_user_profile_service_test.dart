import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:ogrenme_ui_clone/storage/cloud/firestore_user_profile_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('creates a Firestore user profile document', () async {
    final firestore = FakeFirebaseFirestore();
    final service = FirestoreUserProfileService(firestore: firestore);

    await service.upsertProfile(
      const FirestoreUserProfile(
        uid: 'user_1',
        email: 'learner@example.com',
        displayName: 'Learner One',
        photoUrl: 'https://example.com/photo.png',
        isAnonymous: false,
      ),
    );

    final snapshot = await firestore.collection('users').doc('user_1').get();
    final data = snapshot.data();

    expect(snapshot.exists, isTrue);
    expect(data?['uid'], 'user_1');
    expect(data?['email'], 'learner@example.com');
    expect(data?['displayName'], 'Learner One');
    expect(data?['photoUrl'], 'https://example.com/photo.png');
    expect(data?['isAnonymous'], isFalse);
    expect(data?['createdAt'], isA<Timestamp>());
    expect(data?['updatedAt'], isA<Timestamp>());
    expect(data?['lastLoginAt'], isA<Timestamp>());
  });
}
