//import 'dart:nativewrappers/_internal/vm/lib/ffi_native_type_patch.dart';

import 'package:cloud_firestore/cloud_firestore.dart';
//import 'package:flutter/rendering.dart';

class FirestoneService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  //crear nota
  Future<void> addNote(String text, String categoria) async {
    await _db.collection('notes').add({
      'text': text,
      'categoria': categoria,
      'createdAt': DateTime.now(),
    });
  }

  //LEER
  Stream<QuerySnapshot> getNotesStream() {
    return _db
        .collection('notes')
        .orderBy('createdAt', descending: true)
        .snapshots();
  }

  //actuali
  Future<void> updateNote(String id, String text, String categoria) async {
    await _db.collection('notes').doc(id).update({
      'text': text,
      'categoria': categoria,
    });
  }

  //eliminar
  Future<void> deleteNote(String id) async {
    await _db.collection('notes').doc(id).delete();
  }
}
