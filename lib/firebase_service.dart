import 'package:cloud_firestore/cloud_firestore.dart';
import 'place_model.dart';

class FirebaseService {
  FirebaseService._();

  static final FirebaseService instance = FirebaseService._();

  final FirebaseFirestore _db = FirebaseFirestore.instance;

  Future<List<Place>> fetchPlaces() async {
    final snapshot = await _db.collection('places').get();

    return snapshot.docs
        .map((doc) => Place.fromMap(doc.id, doc.data()))
        .toList();
  }
}
