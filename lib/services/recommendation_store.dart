import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import 'parcel_repo.dart';
import 'report_engine.dart';

/// Une recommandation sauvegardée (users/{uid}/recommendations/{id}).
/// On ne stocke que les entrées (parcelle + projet + photo) : le rapport
/// est recalculé à l'ouverture avec ReportEngine, donc toujours cohérent.
class SavedReco {
  SavedReco({
    required this.id,
    required this.ilot,
    required this.numero,
    required this.parcelLabel,
    required this.voie,
    required this.surface,
    required this.goalKey,
    required this.goalLabel,
    required this.verdict,
    required this.photoJson,
    required this.photoProvided,
    required this.createdAt,
  });

  final String id, ilot, numero, parcelLabel, voie, goalKey, goalLabel, verdict, photoJson;
  final double surface;
  final bool photoProvided;
  final DateTime createdAt;

  factory SavedReco.fromDoc(QueryDocumentSnapshot<Map<String, dynamic>> d) {
    final m = d.data();
    return SavedReco(
      id: d.id,
      ilot: '${m['ilot'] ?? ''}',
      numero: '${m['numero'] ?? ''}',
      parcelLabel: '${m['parcelLabel'] ?? 'Parcelle'}',
      voie: '${m['voie'] ?? ''}',
      surface: (m['surface'] as num?)?.toDouble() ?? 0,
      goalKey: '${m['goalKey'] ?? 'villa'}',
      goalLabel: '${m['goalLabel'] ?? ''}',
      verdict: '${m['verdict'] ?? ''}',
      photoJson: '${m['photoJson'] ?? ''}',
      photoProvided: m['photoProvided'] == true,
      createdAt: (m['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }
}

class RecoStore {
  static CollectionReference<Map<String, dynamic>>? get _col {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return null;
    return FirebaseFirestore.instance.collection('users').doc(uid).collection('recommendations');
  }

  static String _docId(Parcel p, String goalKey) =>
      '${p.ilot}_${p.numero}_$goalKey'.replaceAll(RegExp(r'[^A-Za-z0-9_\-]'), '-');

  /// Renvoie false si l'écriture échoue. Hors ligne, le Future peut rester en attente : utiliser un timeout.
  /// Même parcelle + même projet = la recommandation est mise à jour, pas dupliquée.
  static Future<bool> save({
    required Parcel p,
    required String goalKey,
    required String goalLabel,
    required String verdict,
    required Map<String, dynamic> photo,
    required bool photoProvided,
  }) async {
    final c = _col;
    if (c == null) return false;
    try {
      await c.doc(_docId(p, goalKey)).set({
        'ilot': '${p.ilot}',
        'numero': '${p.numero}',
        'parcelLabel': p.label,
        'voie': p.voie ?? '',
        'surface': p.surface,
        'goalKey': goalKey,
        'goalLabel': goalLabel,
        'verdict': verdict,
        'photoJson': photoProvided ? jsonEncode(photo) : '',
        'photoProvided': photoProvided,
        'createdAt': Timestamp.now(),
      });
      return true;
    } catch (e) {
      debugPrint('RecoStore.save : $e');
      return false;
    }
  }

  static Stream<List<SavedReco>> stream() {
    final c = _col;
    if (c == null) return Stream.value(const []);
    return c
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((s) => s.docs.map(SavedReco.fromDoc).toList());
  }

  static Future<void> delete(String id) async {
    try {
      await _col?.doc(id).delete();
    } catch (e) {
      debugPrint('RecoStore.delete : $e');
    }
  }

  /// Retrouve la parcelle dans le dataset et reconstruit le rapport.
  static Future<({Parcel parcel, Report report})?> rebuild(SavedReco r) async {
    await ParcelRepo.load();
    Parcel? found;
    for (final x in ParcelRepo.all) {
      if ('${x.ilot}' == r.ilot && '${x.numero}' == r.numero) {
        found = x;
        break;
      }
    }
    if (found == null) return null;
    Map<String, dynamic> photo = {'photo_exploitable': false};
    if (r.photoJson.isNotEmpty) {
      try {
        photo = Map<String, dynamic>.from(jsonDecode(r.photoJson) as Map);
      } catch (_) {}
    }
    final report = ReportEngine.build(
      p: found,
      goalKey: r.goalKey,
      goalLabel: r.goalLabel,
      photo: photo,
      photoProvided: r.photoProvided,
    );
    return (parcel: found, report: report);
  }
}