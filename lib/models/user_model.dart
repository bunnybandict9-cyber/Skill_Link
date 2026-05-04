class UserModel {
    final String uid;
    final String fullName;
    final String email;
    final String phone;
    final String userType;

    UserModel({
        required this.uid,
        required this.fullName,
        required this.email,
        required this.phone,
        required this.userType,
    });

    factory UserModel.fromMap(Map<String, dynamic> map, String uid) {
        return UserModel(
            uid: uid,
            fullName: map['fullName'] ?? '',
        email: map['email'] ?? '',
        phone: map['phone'] ?? '',
        userType: map['userType'] ?? 'customer',
        );
    }

    Map<String, dynamic> toMap() {
        return {
            'fullName': fullName,
            'email': email,
            'phone': phone,
            'userType': userType,
        };
    }
}