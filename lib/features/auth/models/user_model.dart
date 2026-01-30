enum SignupType { google, manual }

class UserModel {
  final String fullName;
  final String? email;
  final String? username;
  final DateTime? dob;
  final String? gender;
  final String? instagramHandle;
  final String? youtubeHandle;
  final SignupType signupType;
  final String? profilePhotoUrl;

  UserModel({
    required this.fullName,
    this.email,
    this.username,
    this.dob,
    this.gender,
    this.instagramHandle,
    this.youtubeHandle,
    required this.signupType,
    this.profilePhotoUrl,
  });

  @override
  String toString() {
    return 'UserModel(fullName: \$fullName, email: \$email, username: \$username, dob: \$dob, gender: \$gender, signupType: \$signupType)';
  }
}
