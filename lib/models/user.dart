class User {
  final int id;
  final String username;
  final String email;
  final String phone;
  final String avatar;
  final String token;
  final bool isLoggedIn;

  User({
    required this.id,
    required this.username,
    required this.email,
    required this.phone,
    required this.avatar,
    required this.token,
    this.isLoggedIn = false,
  });

  // 从JSON创建用户实例
  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'],
      username: json['username'],
      email: json['email'] ?? '',
      phone: json['mobile'] ?? '',
      avatar: json['avatar'] ?? '',
      token: json['token'] ?? '',
      isLoggedIn: true,
    );
  }

  // 转换为JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'username': username,
      'email': email,
      'phone': phone,
      'avatar': avatar,
      'token': token,
      'isLoggedIn': isLoggedIn,
    };
  }

  // 创建默认空用户
  factory User.empty() {
    return User(
      id: 0,
      username: '',
      email: '',
      phone: '',
      avatar: '',
      token: '',
      isLoggedIn: false,
    );
  }
}
