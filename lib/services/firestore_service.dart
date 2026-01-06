import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:hawahawa/models/user_model.dart';
import 'package:hawahawa/models/location_model.dart';

class FirestoreService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<void> createUserProfile(
    String uid,
    String email,
    String displayName,
    String username,
  ) async {
    await _firestore.collection('users').doc(uid).set({
      'email': email,
      'displayName': displayName,
      'username': username.toLowerCase(),
      'createdAt': FieldValue.serverTimestamp(),
      'selectedLocationId': null,
      'friendsCount': 0,
    });

    await _firestore
        .collection('users')
        .doc(uid)
        .collection('settings')
        .doc('app_config')
        .set({
          'tempUnit': 'celsius',
          'windUnit': 'mps',
          'distanceUnit': 'km',
          'timeFormat': '24h',
          'uiAutoHideDelay': 5,
          'apiRecallFrequency': 15,
          'backgroundMode': 'gradient',
          'skyGradientTop': '#1A0B2E',
          'skyGradientBottom': '#8A2BE2',
        });
  }

  Future<UserProfile?> getUserProfile(String uid) async {
    final doc = await _firestore.collection('users').doc(uid).get();
    if (!doc.exists) return null;

    final data = doc.data()!;
    return UserProfile(
      uid: uid,
      email: data['email'] ?? '',
      displayName: data['displayName'] ?? '',
      username: data['username'] ?? '',
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      selectedLocationId: data['selectedLocationId'],
    );
  }

  Future<void> updateUserProfile(
    String uid,
    Map<String, dynamic> updates,
  ) async {
    await _firestore.collection('users').doc(uid).update(updates);
  }

  Future<void> saveLocation(String uid, WeatherLocation location) async {
    await _firestore
        .collection('users')
        .doc(uid)
        .collection('locations')
        .doc(location.id)
        .set({
          'name': location.name,
          'latitude': location.latitude,
          'longitude': location.longitude,
          'timezone': location.timezone,
          'isFavorite': location.isFavorite,
          'createdAt': FieldValue.serverTimestamp(),
        });
  }

  Future<List<WeatherLocation>> getUserLocations(String uid) async {
    final snapshot = await _firestore
        .collection('users')
        .doc(uid)
        .collection('locations')
        .get();

    return snapshot.docs
        .map(
          (doc) => WeatherLocation(
            id: doc.id,
            name: doc['name'],
            latitude: doc['latitude'],
            longitude: doc['longitude'],
            timezone: doc['timezone'] ?? 0.0,
            isFavorite: doc['isFavorite'] ?? false,
          ),
        )
        .toList();
  }

  Future<void> deleteLocation(String uid, String locationId) async {
    await _firestore
        .collection('users')
        .doc(uid)
        .collection('locations')
        .doc(locationId)
        .delete();
  }

  Future<void> savePreset(
    String uid,
    String presetId,
    Map<String, dynamic> preset,
  ) async {
    await _firestore
        .collection('users')
        .doc(uid)
        .collection('presets')
        .doc(presetId)
        .set({...preset, 'createdAt': FieldValue.serverTimestamp()});
  }

  Future<List<Map<String, dynamic>>> getUserPresets(String uid) async {
    final snapshot = await _firestore
        .collection('users')
        .doc(uid)
        .collection('presets')
        .get();

    return snapshot.docs.map((doc) => {'id': doc.id, ...doc.data()}).toList();
  }

  Future<void> deletePreset(String uid, String presetId) async {
    await _firestore
        .collection('users')
        .doc(uid)
        .collection('presets')
        .doc(presetId)
        .delete();
  }

  Future<void> sendFriendRequest(
    String senderId,
    String senderUsername,
    String receiverId,
  ) async {
    final requestId = _firestore.collection('friend_requests').doc().id;
    await _firestore.collection('friend_requests').doc(requestId).set({
      'senderId': senderId,
      'senderUsername': senderUsername,
      'receiverId': receiverId,
      'status': 'pending',
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  Future<List<Map<String, dynamic>>> getPendingFriendRequests(
    String uid,
  ) async {
    final snapshot = await _firestore
        .collection('friend_requests')
        .where('receiverId', isEqualTo: uid)
        .where('status', isEqualTo: 'pending')
        .get();

    return snapshot.docs.map((doc) => {'id': doc.id, ...doc.data()}).toList();
  }

  Future<void> acceptFriendRequest(
    String requestId,
    String senderId,
    String senderUsername,
  ) async {
    final batch = _firestore.batch();

    final requestDoc = _firestore.collection('friend_requests').doc(requestId);
    batch.update(requestDoc, {'status': 'accepted'});

    batch.commit();
  }

  Future<void> addFriend(
    String uid,
    String friendUid,
    String friendUsername,
  ) async {
    await _firestore
        .collection('users')
        .doc(uid)
        .collection('friends')
        .doc(friendUid)
        .set({
          'status': 'online',
          'friendUsername': friendUsername,
          'lastKnownLocationId': null,
          'addedAt': FieldValue.serverTimestamp(),
        });
  }

  Future<List<Friend>> getUserFriends(String uid) async {
    final snapshot = await _firestore
        .collection('users')
        .doc(uid)
        .collection('friends')
        .get();

    return snapshot.docs
        .map(
          (doc) => Friend(
            uid: doc.id,
            displayName: doc['friendUsername'] ?? 'Unknown',
            username: doc['friendUsername'] ?? 'Unknown',
            status: doc['status'] ?? 'offline',
            lastKnownLocationName: doc['lastKnownLocationName'],
            lastKnownLat: doc['lastKnownLat'],
            lastKnownLon: doc['lastKnownLon'],
          ),
        )
        .toList();
  }

  Future<void> updateFriendLocation(
    String uid,
    String friendUid,
    String locationName,
    double lat,
    double lon,
  ) async {
    await _firestore
        .collection('users')
        .doc(uid)
        .collection('friends')
        .doc(friendUid)
        .update({
          'lastKnownLocationName': locationName,
          'lastKnownLat': lat,
          'lastKnownLon': lon,
        });
  }

  Future<void> updateAppSettings(
    String uid,
    Map<String, dynamic> settings,
  ) async {
    await _firestore
        .collection('users')
        .doc(uid)
        .collection('settings')
        .doc('app_config')
        .update(settings);
  }

  Future<Map<String, dynamic>?> getAppSettings(String uid) async {
    final doc = await _firestore
        .collection('users')
        .doc(uid)
        .collection('settings')
        .doc('app_config')
        .get();

    return doc.data();
  }
}
