import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

/// Conversation sauvegardée (users/{uid}/chats/{id}).
class ChatRecord {
  ChatRecord({required this.id, required this.title, required this.updatedAt, required this.messages});
  final String id, title;
  final DateTime updatedAt;
  final List<Map<String, dynamic>> messages;
}

class ChatStore {
  static CollectionReference<Map<String, dynamic>>? get _col {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return null;
    return FirebaseFirestore.instance.collection('users').doc(uid).collection('chats');
  }

  /// Identifiant généré côté client (pas besoin d'attendre le réseau).
  static String newId() =>
      _col?.doc().id ?? DateTime.now().microsecondsSinceEpoch.toString();

  static Stream<List<ChatRecord>> stream() {
    final c = _col;
    if (c == null) return Stream.value(const []);
    return c.orderBy('updatedAt', descending: true).limit(50).snapshots().map(
          (s) => s.docs.map((d) {
            final m = d.data();
            return ChatRecord(
              id: d.id,
              title: '${m['title'] ?? 'Conversation'}',
              updatedAt: (m['updatedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
              messages: [
                for (final e in (m['messages'] as List? ?? const []))
                  if (e is Map) Map<String, dynamic>.from(e),
              ],
            );
          }).toList(),
        );
  }

  /// À appeler sans await.
  static Future<void> save({
    required String id,
    required String title,
    required List<Map<String, dynamic>> messages,
  }) async {
    final c = _col;
    if (c == null) return;
    try {
      await c.doc(id).set({
        'title': title,
        'messages': messages,
        'updatedAt': Timestamp.now(),
      });
    } catch (e) {
      debugPrint('ChatStore.save : $e');
    }
  }

  static Future<void> delete(String id) async {
    try {
      await _col?.doc(id).delete();
    } catch (e) {
      debugPrint('ChatStore.delete : $e');
    }
  }
}