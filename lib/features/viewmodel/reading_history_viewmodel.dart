import 'package:flutter/foundation.dart';
import 'dart:convert';
import '../models/weekly_read_stats.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/reading_history_model.dart';

class ReadingHistoryViewModel {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  /// Add or update reading history
  Future<void> addOrUpdateHistory({
    required String userId,
    required String articleId,
    required String title,
    required String description,
    required String image,
  }) async {
    try {
      final now = DateTime.now();
      final start = WeeklyReadStats.weekStart(now);
      // A permanent record per account/article/week preserves earlier weeks.
      final id = base64Url
          .encode(
            utf8.encode('$userId/$articleId/${start.millisecondsSinceEpoch}'),
          )
          .replaceAll('=', '');
      final reference = _firestore.collection('reading_history').doc(id);
      await _firestore.runTransaction((transaction) async {
        final existing = await transaction.get(reference);
        final previousFirst = existing.data()?['firstReadAt'] as Timestamp?;
        final previousLast = existing.data()?['readAt'] as Timestamp?;
        final first =
            previousFirst != null && previousFirst.toDate().isBefore(now)
            ? previousFirst
            : Timestamp.fromDate(now);
        final last = previousLast != null && previousLast.toDate().isAfter(now)
            ? previousLast
            : Timestamp.fromDate(now);
        transaction.set(reference, {
          'userId': userId,
          'articleId': articleId,
          'title': title,
          'description': description,
          'image': image,
          'readAt': last,
          'firstReadAt': first,
          'weekStart': Timestamp.fromDate(start),
        });
      });
    } catch (e) {
      debugPrint('Error updating reading history: $e');
    }
  }

  /// Get all reading history, sorted in Dart
  Future<List<ReadingHistoryModel>> getHistoryOnce(String userId) async {
    try {
      final snap = await _firestore
          .collection('reading_history')
          .where('userId', isEqualTo: userId)
          .get();

      final list = snap.docs
          .map((doc) => ReadingHistoryModel.fromDocument(doc))
          .toList();

      // Sort by readAt descending
      list.sort((a, b) => b.readAt.compareTo(a.readAt));

      // History still displays each article once, at its most recent read.
      final seen = <String>{};
      return list.where((item) => seen.add(item.articleId)).toList();
    } catch (e) {
      debugPrint('Error fetching reading history: $e');
      return [];
    }
  }
}
