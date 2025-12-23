/// Represents a user profile in the application.
/// 
/// This class holds essential user information including authentication details,
/// income settings, and the next scheduled deposit date for recurring income.
class User {
  /// The unique identifier from Supabase Auth.
  final String uid;
  
  /// The user's email address.
  final String email;
  
  /// The display name of the user.
  final String displayName;
  
  /// The user's fixed monthly income, used to calculate budget limits.
  final double monthlyIncome;
  
  /// The date when the next monthly income should be automatically added to the balance.
  final DateTime nextDepositDate;

  /// Default constructor for the User model.
  User({
    required this.uid,
    required this.email,
    required this.displayName,
    this.monthlyIncome = 0.0,
    required this.nextDepositDate,
  });

  /// Factory constructor to create a [User] object from a JSON map.
  /// 
  /// This is used when fetching user data from the Supabase database.
  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      uid: json['uid'] ?? '',
      email: json['email'] ?? '',
      displayName: json['display_name'] ?? '',
      // Ensures monthlyIncome is treated as a double even if stored as an int.
      monthlyIncome: (json['monthlyIncome'] ?? 0.0).toDouble(),
      // Parses the ISO 8601 date string, defaulting to now if null.
      nextDepositDate: json['nextDepositDate'] != null 
          ? DateTime.parse(json['nextDepositDate']) 
          : DateTime.now(),
    );
  }

  /// Converts the [User] object into a Map for database storage.
  /// 
  /// The keys match the column names in the Supabase 'users' table.
  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'email': email,
      'display_name': displayName,
      'monthlyIncome': monthlyIncome,
      'nextDepositDate': nextDepositDate.toIso8601String(),
    };
  }
}

