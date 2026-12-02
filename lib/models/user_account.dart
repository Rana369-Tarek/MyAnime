class UserAccount {
  final String username;
  final String password;

  const UserAccount({
    required this.username,
    required this.password,
  });

  Map<String, dynamic> toJson() {
    return {
      'username': username,
      'password': password,
    };
  }

  factory UserAccount.fromJson(Map<String, dynamic> json) {
    return UserAccount(
      username: json['username']?.toString() ?? '',
      password: json['password']?.toString() ?? '',
    );
  }
}