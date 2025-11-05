// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:firebase_auth/firebase_auth.dart';
// import '../models/user_model.dart';
//
// class FirebaseService {
//   final FirebaseAuth _auth = FirebaseAuth.instance;
//   final FirebaseFirestore _db = FirebaseFirestore.instance;
//
//   // ĐĂNG NHẬP
//   Future<User?> login(String email, String password) async {
//     try {
//       final cred = await _auth.signInWithEmailAndPassword(
//         email: email,
//         password: password,
//       );
//       return cred.user;
//     } catch (e) {
//       print('Login error: $e');
//       return null;
//     }
//   }
//
//   // LẤY DANH SÁCH USER
//   Stream<List<AppUser>> getUsers() {
//     return _db.collection('users').snapshots().map((snapshot) {
//       return snapshot.docs.map((doc) {
//         return AppUser.fromMap(doc.id, doc.data());
//       }).toList();
//     });
//   }
//
//   // THÊM USER
//   Future<void> addUser(AppUser user) async {
//     await _db.collection('users').doc(user.id).set(user.toMap()..remove('id'));
//   }
//
//   // SỬA USER
//   Future<void> updateUser(AppUser user) async {
//     await _db.collection('users').doc(user.id).update({
//       'username': user.username,
//       'email': user.email,
//       'password': user.password,
//       'imageBase64': user.imageBase64,
//     });
//   }
//
//   // XÓA USER
//   Future<void> deleteUser(String id) async {
//     await _db.collection('users').doc(id).delete();
//   }
// }
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/user_model.dart';

class FirebaseService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  Future<User?> login(String email, String password) async {
    try {
      final cred = await _auth.signInWithEmailAndPassword(email: email, password: password);
      return cred.user;
    } catch (e) {
      return null;
    }
  }

  Stream<List<AppUser>> getUsers() {
    return _db.collection('users').snapshots().map((snapshot) =>
        snapshot.docs.map((doc) => AppUser.fromMap(doc.id, doc.data())).toList());
  }

  Future<void> addUser(AppUser user) async {
    await _db.collection('users').doc(user.id).set(user.toMap()..remove('id'));
  }

  Future<void> updateUser(AppUser user) async {
    await _db.collection('users').doc(user.id).update({
      'username': user.username,
      'email': user.email,
      'password': user.password,
      'imageBase64': user.imageBase64,
    });
  }

  Future<void> deleteUser(String id) async {
    await _db.collection('users').doc(id).delete();
  }

  Future<void> deleteMultiple(List<String> ids) async {
    final batch = _db.batch();
    for (final id in ids) {
      batch.delete(_db.collection('users').doc(id));
    }
    await batch.commit();
  }
}