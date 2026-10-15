class User {
  int? id;
  String? username;
  String? email;
  String? phone;
  String? fullName;
  bool? enabled;

  User({
    this.id,
    this.username,
    this.email,
    this.phone,
    this.fullName,
    this.enabled,
  });

  User.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    username = json['username'];
    email = json['email'];
    phone = json['phone'];
    fullName = json['fullName'];
    enabled = json['enabled'];
  }

  Map<String, dynamic> toJson() {
    final data = <String, dynamic>{};
    data['id'] = id;
    data['username'] = username;
    data['email'] = email;
    data['phone'] = phone;
    data['fullName'] = fullName;
    data['enabled'] = enabled;
    return data;
  }
}
