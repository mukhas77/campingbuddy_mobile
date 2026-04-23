import '../../auth/models/auth_models.dart';

class TourResponse {
  final String id;
  final String creatorId;
  final UserDto creator;
  final String title;
  final String description;
  final String? imageUrl;
  final String? imageUrls;
  final String startDate;
  final String endDate;
  final double latitude;
  final double longitude;
  final String locationName;
  final String? meetingPoint;
  final int maxParticipants;
  final int currentParticipants;
  final bool isPaid;
  final double price;
  final String currency;
  final String difficulty;
  final bool isCancelled;
  final String? cancellationReason;
  final String createdAt;
  final bool isJoined;
  final bool isCreator;
  final String? currentUserStatus;
  final String? tags;
  final double averageRating;
  final int reviewCount;
  final double distanceKm;
  final int durationMinutes;
  final double elevationGain;
  final String? terrainType;
  final String? experienceLevel;
  final int minAge;
  final String? equipmentList;

  TourResponse({
    required this.id,
    required this.creatorId,
    required this.creator,
    required this.title,
    required this.description,
    this.imageUrl,
    this.imageUrls,
    required this.startDate,
    required this.endDate,
    required this.latitude,
    required this.longitude,
    required this.locationName,
    this.meetingPoint,
    required this.maxParticipants,
    required this.currentParticipants,
    required this.isPaid,
    required this.price,
    required this.currency,
    required this.difficulty,
    required this.isCancelled,
    this.cancellationReason,
    required this.createdAt,
    required this.isJoined,
    required this.isCreator,
    this.currentUserStatus,
    this.tags,
    required this.averageRating,
    required this.reviewCount,
    required this.distanceKm,
    required this.durationMinutes,
    required this.elevationGain,
    this.terrainType,
    this.experienceLevel,
    required this.minAge,
    this.equipmentList,
  });

  factory TourResponse.fromJson(Map<String, dynamic> json) => TourResponse(
        id: json['id'] ?? '',
        creatorId: json['creatorId'] ?? '',
        creator: UserDto.fromJson(json['creator'] ?? {}),
        title: json['title'] ?? '',
        description: json['description'] ?? '',
        imageUrl: json['imageUrl'],
        imageUrls: json['imageUrls'],
        startDate: json['startDate'] ?? '',
        endDate: json['endDate'] ?? '',
        latitude: (json['latitude'] ?? 0).toDouble(),
        longitude: (json['longitude'] ?? 0).toDouble(),
        locationName: json['locationName'] ?? '',
        meetingPoint: json['meetingPoint'],
        maxParticipants: json['maxParticipants'] ?? 0,
        currentParticipants: json['currentParticipants'] ?? 0,
        isPaid: json['isPaid'] ?? false,
        price: (json['price'] ?? 0).toDouble(),
        currency: json['currency'] ?? 'USD',
        difficulty: json['difficulty'] ?? 'moderate',
        isCancelled: json['isCancelled'] ?? false,
        cancellationReason: json['cancellationReason'],
        createdAt: json['createdAt'] ?? '',
        isJoined: json['isJoined'] ?? false,
        isCreator: json['isCreator'] ?? false,
        currentUserStatus: json['currentUserStatus'],
        tags: json['tags'],
        averageRating: (json['averageRating'] ?? 0).toDouble(),
        reviewCount: json['reviewCount'] ?? 0,
        distanceKm: (json['distanceKm'] ?? 0).toDouble(),
        durationMinutes: json['durationMinutes'] ?? 0,
        elevationGain: (json['elevationGain'] ?? 0).toDouble(),
        terrainType: json['terrainType'],
        experienceLevel: json['experienceLevel'],
        minAge: json['minAge'] ?? 0,
        equipmentList: json['equipmentList'],
      );

  String get formattedDate {
    try {
      final dt = DateTime.parse(startDate);
      const months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
      return '${months[dt.month - 1]} ${dt.day}';
    } catch (_) {
      return startDate;
    }
  }

  String get formattedDuration {
    final start = DateTime.tryParse(startDate);
    final end = DateTime.tryParse(endDate);
    if (start == null || end == null) return '';
    final diff = end.difference(start);
    if (diff.inDays > 1) return '${diff.inDays} days';
    if (diff.inHours > 0) return '${diff.inHours} hours';
    return '1 day';
  }

  String get formattedPrice => isPaid ? '\${price.toStringAsFixed(0)} $currency' : 'Free';
}
