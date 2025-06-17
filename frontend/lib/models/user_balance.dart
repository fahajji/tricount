class UserBalance {
  final int userId;
  final double balance;
  final String fullName;

  UserBalance({
    required this.userId,
    required this.balance,
    required this.fullName,
  });

  factory UserBalance.fromJson(Map<String, dynamic> json) {
    return UserBalance(
      userId: json['user'] as int? ?? -1,
      balance: (json['balance'] as num?)?.toDouble() ?? 0.0,
      fullName: '', 
    );
  }
}
