import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import 'package:hawahawa/models/user_model.dart';

class FriendsNotifier extends StateNotifier<List<Friend>> {
  FriendsNotifier() : super([]) {
    _loadFriends();
  }

  Future<void> _loadFriends() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final friendsJson = prefs.getString('friends_list');
      if (friendsJson != null) {
        final List<dynamic> decoded = jsonDecode(friendsJson);
        state = decoded.map((f) => _friendFromJson(f)).toList();
      }
    } catch (e) {
      print('Load friends error: $e');
    }
  }

  Future<void> addFriend(Friend friend) async {
    try {
      if (!state.any((f) => f.uid == friend.uid)) {
        state = [...state, friend];
        await _saveFriends();
      }
    } catch (e) {
      print('Add friend error: $e');
    }
  }

  Future<void> removeFriend(String uid) async {
    try {
      state = state.where((f) => f.uid != uid).toList();
      await _saveFriends();
    } catch (e) {
      print('Remove friend error: $e');
    }
  }

  Future<void> updateFriendStatus(String uid, String status) async {
    try {
      state = state
          .map((f) => f.uid == uid ? f.copyWith(status: status) : f)
          .toList();
      await _saveFriends();
    } catch (e) {
      print('Update friend status error: $e');
    }
  }

  Future<void> updateFriendLocation(
    String uid,
    String locationName,
    double lat,
    double lon,
  ) async {
    try {
      state = state
          .map(
            (f) => f.uid == uid
                ? f.copyWith(
                    lastKnownLocationName: locationName,
                    lastKnownLat: lat,
                    lastKnownLon: lon,
                  )
                : f,
          )
          .toList();
      await _saveFriends();
    } catch (e) {
      print('Update friend location error: $e');
    }
  }

  Future<void> _saveFriends() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final friendsJson = jsonEncode(
        state.map((f) => _friendToJson(f)).toList(),
      );
      await prefs.setString('friends_list', friendsJson);
    } catch (e) {
      print('Save friends error: $e');
    }
  }

  Friend _friendFromJson(Map<String, dynamic> json) {
    return Friend(
      uid: json['uid'],
      displayName: json['displayName'],
      username: json['username'],
      status: json['status'] ?? 'online',
      lastKnownLocationName: json['lastKnownLocationName'],
      lastKnownLat: json['lastKnownLat'],
      lastKnownLon: json['lastKnownLon'],
    );
  }

  Map<String, dynamic> _friendToJson(Friend friend) {
    return {
      'uid': friend.uid,
      'displayName': friend.displayName,
      'username': friend.username,
      'status': friend.status,
      'lastKnownLocationName': friend.lastKnownLocationName,
      'lastKnownLat': friend.lastKnownLat,
      'lastKnownLon': friend.lastKnownLon,
    };
  }
}

class FriendRequestsNotifier extends StateNotifier<List<FriendRequest>> {
  FriendRequestsNotifier() : super([]) {
    _loadRequests();
  }

  Future<void> _loadRequests() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final requestsJson = prefs.getString('friend_requests');
      if (requestsJson != null) {
        final List<dynamic> decoded = jsonDecode(requestsJson);
        state = decoded.map((r) => _requestFromJson(r)).toList();
      }
    } catch (e) {
      print('Load requests error: $e');
    }
  }

  Future<void> sendFriendRequest(
    String senderId,
    String senderUsername,
    String recipientId,
  ) async {
    try {
      final requestId = DateTime.now().millisecondsSinceEpoch.toString();
      final request = FriendRequest(
        requestId: requestId,
        senderId: senderId,
        senderUsername: senderUsername,
        timestamp: DateTime.now(),
        status: 'pending',
      );
      state = [...state, request];
      await _saveRequests();
    } catch (e) {
      print('Send request error: $e');
    }
  }

  Future<void> acceptRequest(String requestId) async {
    try {
      state = state.where((r) => r.requestId != requestId).toList();
      await _saveRequests();
    } catch (e) {
      print('Accept request error: $e');
    }
  }

  Future<void> rejectRequest(String requestId) async {
    try {
      state = state.where((r) => r.requestId != requestId).toList();
      await _saveRequests();
    } catch (e) {
      print('Reject request error: $e');
    }
  }

  Future<void> _saveRequests() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final requestsJson = jsonEncode(
        state.map((r) => _requestToJson(r)).toList(),
      );
      await prefs.setString('friend_requests', requestsJson);
    } catch (e) {
      print('Save requests error: $e');
    }
  }

  FriendRequest _requestFromJson(Map<String, dynamic> json) {
    return FriendRequest(
      requestId: json['requestId'],
      senderId: json['senderId'],
      senderUsername: json['senderUsername'],
      timestamp: DateTime.parse(json['timestamp']),
      status: json['status'] ?? 'pending',
    );
  }

  Map<String, dynamic> _requestToJson(FriendRequest request) {
    return {
      'requestId': request.requestId,
      'senderId': request.senderId,
      'senderUsername': request.senderUsername,
      'timestamp': request.timestamp.toIso8601String(),
      'status': request.status,
    };
  }
}

final friendsProvider = StateNotifierProvider<FriendsNotifier, List<Friend>>(
  (ref) => FriendsNotifier(),
);

final friendRequestsProvider =
    StateNotifierProvider<FriendRequestsNotifier, List<FriendRequest>>(
      (ref) => FriendRequestsNotifier(),
    );
