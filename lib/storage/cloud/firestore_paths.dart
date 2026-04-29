import 'package:cloud_firestore/cloud_firestore.dart';

class FirestorePaths {
  FirestorePaths._();

  static const String users = 'users';
  static const String notes = 'notes';
  static const String folders = 'folders';
  static const String generations = 'generations';
  static const String usage = 'usage';

  static CollectionReference<Map<String, dynamic>> usersCollection(
    FirebaseFirestore firestore,
  ) {
    return firestore.collection(users);
  }

  static DocumentReference<Map<String, dynamic>> userDoc(
    FirebaseFirestore firestore,
    String uid,
  ) {
    return usersCollection(firestore).doc(uid);
  }

  static CollectionReference<Map<String, dynamic>> notesCollection(
    FirebaseFirestore firestore,
    String uid,
  ) {
    return userDoc(firestore, uid).collection(notes);
  }

  static DocumentReference<Map<String, dynamic>> noteDoc(
    FirebaseFirestore firestore,
    String uid,
    String noteId,
  ) {
    return notesCollection(firestore, uid).doc(noteId);
  }

  static CollectionReference<Map<String, dynamic>> foldersCollection(
    FirebaseFirestore firestore,
    String uid,
  ) {
    return userDoc(firestore, uid).collection(folders);
  }

  static DocumentReference<Map<String, dynamic>> folderDoc(
    FirebaseFirestore firestore,
    String uid,
    String folderId,
  ) {
    return foldersCollection(firestore, uid).doc(folderId);
  }

  static CollectionReference<Map<String, dynamic>> generationsCollection(
    FirebaseFirestore firestore,
    String uid,
  ) {
    return userDoc(firestore, uid).collection(generations);
  }

  static DocumentReference<Map<String, dynamic>> generationDoc(
    FirebaseFirestore firestore,
    String uid,
    String generationKey,
  ) {
    return generationsCollection(firestore, uid).doc(generationKey);
  }

  static CollectionReference<Map<String, dynamic>> usageCollection(
    FirebaseFirestore firestore,
    String uid,
  ) {
    return userDoc(firestore, uid).collection(usage);
  }

  static DocumentReference<Map<String, dynamic>> usageDoc(
    FirebaseFirestore firestore,
    String uid,
    String yyyymmdd,
  ) {
    return usageCollection(firestore, uid).doc(yyyymmdd);
  }
}
