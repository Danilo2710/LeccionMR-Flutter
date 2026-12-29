import 'package:cloud_firestore/cloud_firestore.dart';

class CommunityResponse {
  const CommunityResponse({
    required this.id,
    required this.identifier,
    required this.questionTitle,
    required this.userId,
    required this.userName,
    required this.userPhoto,
    required this.responseText,
    this.timestamp,
  });

  final String id;
  final String identifier;
  final String questionTitle;
  final String userId;
  final String userName;
  final String userPhoto;
  final String responseText;
  final DateTime? timestamp;

  factory CommunityResponse.fromFirestore(
    String id,
    Map<String, dynamic> data,
  ) {
    final ts = data['timestamp'];
    DateTime? dt;
    if (ts is Timestamp) {
      dt = ts.toDate();
    } else if (ts is DateTime) {
      dt = ts;
    }
    return CommunityResponse(
      id: id,
      identifier: (data['identifier'] ?? '').toString(),
      questionTitle: (data['questionTitle'] ?? '').toString(),
      userId: (data['userId'] ?? '').toString(),
      userName: (data['userName'] ?? 'Usuario Anónimo').toString(),
      userPhoto: (data['userPhoto'] ?? '').toString(),
      responseText: (data['responseText'] ?? '').toString(),
      timestamp: dt,
    );
  }
}
