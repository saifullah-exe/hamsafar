import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/user_model.dart';

class ExploreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  Future<List<UserModel>> getDiscoveryFeed({
    required UserModel currentUser,
    required int minAge,
    required int maxAge,
    String? preferredSect,
    String? preferredMaritalStatus, // <--- NEW PARAMETER
  }) async {
    try {
      String targetGender = currentUser.gender == 'Male' ? 'Female' : 'Male';

      // --- 1. BUILD DATABASE QUERY ---
      Query query = _db
          .collection('users')
          .where('gender', isEqualTo: targetGender)
          .where('age', isGreaterThanOrEqualTo: minAge)
          .where('age', isLessThanOrEqualTo: maxAge);

      // Filter by Sect if selected
      if (preferredSect != null) {
        query = query.where('sect', isEqualTo: preferredSect);
      }

      // Filter by Marital Status if selected (NEW)
      if (preferredMaritalStatus != null) {
        query = query.where('maritalStatus', isEqualTo: preferredMaritalStatus);
      }

      // --- 2. FETCH DATA ---
      QuerySnapshot snapshot = await query.get();

      if (snapshot.docs.isEmpty) return [];

      // --- 3. LIGHTWEIGHT CLEANUP ---
      return snapshot.docs
          .map((doc) => UserModel.fromMap(doc.data() as Map<String, dynamic>))
          .where((user) {
            bool isNotSelf = user.uid != currentUser.uid;
            bool isNotMatched = !currentUser.matches.contains(user.uid);
            return isNotSelf && isNotMatched;
          })
          .toList();
    } catch (e) {
      print("❌ [ExploreService] Query Error: $e");
      return [];
    }
  }

  // --- INSTANT SWIPE LOGIC ---
  Future<String?> handleSwipe({
    required UserModel currentUser,
    required UserModel targetUser,
    required String type,
  }) async {
    // 1. INSTANT CHECK
    bool isMatch =
        type == 'like' && currentUser.likedBy.contains(targetUser.uid);

    String? matchId;
    if (isMatch) {
      List<String> sortedIds = [currentUser.uid, targetUser.uid]..sort();
      matchId = "${sortedIds[0]}_${sortedIds[1]}";
    }

    // 2. BACKGROUND DATABASE WRITE
    _processSwipeInDatabase(currentUser, targetUser, type, matchId);

    // 3. Return immediately
    return matchId;
  }

  Future<void> _processSwipeInDatabase(
    UserModel currentUser,
    UserModel targetUser,
    String type,
    String? matchId,
  ) async {
    try {
      await _db
          .collection('users')
          .doc(currentUser.uid)
          .collection('interactions')
          .doc(targetUser.uid)
          .set({'type': type, 'timestamp': FieldValue.serverTimestamp()});

      if (type == 'like') {
        await _db.collection('users').doc(targetUser.uid).update({
          'likedBy': FieldValue.arrayUnion([currentUser.uid]),
        });

        if (matchId != null) {
          WriteBatch batch = _db.batch();

          batch.set(_db.collection('matches').doc(matchId), {
            'id': matchId,
            'users': [currentUser.uid, targetUser.uid],
            'lastMessage': "It's a Match!",
            'lastMessageTime': Timestamp.now(),
          });

          batch.update(_db.collection('users').doc(currentUser.uid), {
            'matches': FieldValue.arrayUnion([targetUser.uid]),
          });
          batch.update(_db.collection('users').doc(targetUser.uid), {
            'matches': FieldValue.arrayUnion([currentUser.uid]),
          });

          await batch.commit();
        }
      }
    } catch (e) {
      print("⚠️ Background swipe error: $e");
    }
  }

  Future<void> unLikeUser({
    required UserModel currentUser,
    required UserModel targetUser,
  }) async {
    try {
      // 1. Remove My ID from Target's 'likedBy' array
      await _db.collection('users').doc(targetUser.uid).update({
        'likedBy': FieldValue.arrayRemove([currentUser.uid]),
      });

      // 2. Update/Delete Interaction Document
      // We set type to 'unlike' so it doesn't show up again immediately or stays recorded as passed
      await _db
          .collection('users')
          .doc(currentUser.uid)
          .collection('interactions')
          .doc(targetUser.uid)
          .set({'type': 'unlike', 'timestamp': FieldValue.serverTimestamp()});

      // 3. (Optional) If they were matched, you might want to remove the match too,
      // but usually 'Liked' button only appears if NOT matched yet.
    } catch (e) {
      print("Error unliking user: $e");
    }
  }
}
