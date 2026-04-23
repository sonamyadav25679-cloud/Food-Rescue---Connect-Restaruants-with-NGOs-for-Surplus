class Rating {
  final String id;
  final String donationId;
  final String fromUserId;
  final String toUserId;
  final int rating; // 1-5 stars
  final String? review;
  final DateTime timestamp;

  Rating({
    required this.id,
    required this.donationId,
    required this.fromUserId,
    required this.toUserId,
    required this.rating,
    this.review,
    required this.timestamp,
  });

  factory Rating.fromJson(Map<String, dynamic> json) {
    return Rating(
      id: json['id'],
      donationId: json['donationId'],
      fromUserId: json['fromUserId'],
      toUserId: json['toUserId'],
      rating: json['rating'],
      review: json['review'],
      timestamp: DateTime.parse(json['timestamp']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'donationId': donationId,
      'fromUserId': fromUserId,
      'toUserId': toUserId,
      'rating': rating,
      'review': review,
      'timestamp': timestamp.toIso8601String(),
    };
  }

  Rating copyWith({
    String? id,
    String? donationId,
    String? fromUserId,
    String? toUserId,
    int? rating,
    String? review,
    DateTime? timestamp,
  }) {
    return Rating(
      id: id ?? this.id,
      donationId: donationId ?? this.donationId,
      fromUserId: fromUserId ?? this.fromUserId,
      toUserId: toUserId ?? this.toUserId,
      rating: rating ?? this.rating,
      review: review ?? this.review,
      timestamp: timestamp ?? this.timestamp,
    );
  }
}