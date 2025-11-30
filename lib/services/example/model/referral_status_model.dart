class ReferralStatusModel {
  final bool referralStatus;
  final String description;
  final int targetCount;
  final int count;
  final int finishedPercentage;
  final String shareText;

  ReferralStatusModel({
    required this.referralStatus,
    required this.description,
    required this.targetCount,
    required this.count,
    required this.finishedPercentage,
    required this.shareText,
  });

  factory ReferralStatusModel.fromJson(Map<String, dynamic> json) {
    return ReferralStatusModel(
      referralStatus: json['referral_status'] ?? false,
      description: json['description'] ?? '',
      targetCount: json['target_count'] ?? 0,
      count: json['count'] ?? 0,
      finishedPercentage: json['finished_percentage'] ?? 0,
      shareText: json['share_text'] ?? '',
    );
  }
}
