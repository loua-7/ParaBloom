class LoyaltyReward {
  const LoyaltyReward({
    required this.code,
    required this.percent,
    required this.pointsCost,
  });

  final String code;
  final int percent;
  final int pointsCost;

  factory LoyaltyReward.fromJson(Map<String, dynamic> json) {
    return LoyaltyReward(
      code: json['code'] as String? ?? '',
      percent: (json['percent'] as num?)?.toInt() ?? 0,
      pointsCost: (json['pointsCost'] as num?)?.toInt() ?? 0,
    );
  }
}

class LoyaltyAccount {
  const LoyaltyAccount({
    required this.points,
    required this.tier,
    required this.nextTierPoints,
    required this.rewards,
    this.promoCode,
  });

  final int points;
  final String tier;
  final int nextTierPoints;
  final List<LoyaltyReward> rewards;
  final String? promoCode;

  factory LoyaltyAccount.fromJson(Map<String, dynamic> json) {
    return LoyaltyAccount(
      points: (json['points'] as num?)?.toInt() ?? 0,
      tier: json['tier'] as String? ?? 'BRONZE',
      nextTierPoints: (json['nextTierPoints'] as num?)?.toInt() ?? 0,
      rewards: (json['rewards'] as List<dynamic>? ?? const [])
          .whereType<Map<String, dynamic>>()
          .map(LoyaltyReward.fromJson)
          .toList(),
      promoCode: json['promoCode'] as String?,
    );
  }
}
