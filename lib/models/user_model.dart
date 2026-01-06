class UserProfile {
  final String uid;
  final String email;
  final String displayName;
  final String username;
  final DateTime createdAt;
  final String? selectedLocationId;

  const UserProfile({
    required this.uid,
    required this.email,
    required this.displayName,
    required this.username,
    required this.createdAt,
    this.selectedLocationId,
  });

  UserProfile copyWith({
    String? uid,
    String? email,
    String? displayName,
    String? username,
    DateTime? createdAt,
    String? selectedLocationId,
  }) {
    return UserProfile(
      uid: uid ?? this.uid,
      email: email ?? this.email,
      displayName: displayName ?? this.displayName,
      username: username ?? this.username,
      createdAt: createdAt ?? this.createdAt,
      selectedLocationId: selectedLocationId ?? this.selectedLocationId,
    );
  }
}

class Friend {
  final String uid;
  final String displayName;
  final String username;
  final String status;
  final String? lastKnownLocationName;
  final double? lastKnownLat;
  final double? lastKnownLon;

  const Friend({
    required this.uid,
    required this.displayName,
    required this.username,
    this.status = 'online',
    this.lastKnownLocationName,
    this.lastKnownLat,
    this.lastKnownLon,
  });

  Friend copyWith({
    String? uid,
    String? displayName,
    String? username,
    String? status,
    String? lastKnownLocationName,
    double? lastKnownLat,
    double? lastKnownLon,
  }) {
    return Friend(
      uid: uid ?? this.uid,
      displayName: displayName ?? this.displayName,
      username: username ?? this.username,
      status: status ?? this.status,
      lastKnownLocationName:
          lastKnownLocationName ?? this.lastKnownLocationName,
      lastKnownLat: lastKnownLat ?? this.lastKnownLat,
      lastKnownLon: lastKnownLon ?? this.lastKnownLon,
    );
  }
}

class FriendRequest {
  final String requestId;
  final String senderId;
  final String senderUsername;
  final DateTime timestamp;
  final String status;

  const FriendRequest({
    required this.requestId,
    required this.senderId,
    required this.senderUsername,
    required this.timestamp,
    this.status = 'pending',
  });
}
