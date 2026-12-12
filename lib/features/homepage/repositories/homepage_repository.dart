import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../core/constants/firestore_collections.dart';
import '../models/homepage_model.dart';

class HomepageRepository {
  DocumentReference<Map<String, dynamic>> get _doc => FirebaseFirestore.instance
      .collection(FirestoreCollections.config)
      .doc(FirestoreCollections.configHomepage);

  Future<HomepageModel> fetch() async {
    final snap = await _doc.get();
    return HomepageModel.fromMap(snap.data());
  }

  Stream<HomepageModel> watch() => _doc.snapshots().map((snap) => HomepageModel.fromMap(snap.data()));

  Future<void> save(HomepageModel model) => _doc.set({
        ...model.toMap(),
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
}
