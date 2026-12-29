class StudentProfile {
  final String name;
  final String email;
  final String college;

  const StudentProfile({
    required this.name,
    required this.email,
    required this.college,
  });

  Map<String, dynamic> toMap() => {
        'name': name,
        'email': email,
        'college': college,
      };

  factory StudentProfile.fromMap(Map<String, dynamic> map, String email) =>
      StudentProfile(
        name: map['name'] as String? ?? '',
        email: map['email'] as String? ?? email,
        college: map['college'] as String? ?? '',
      );
}
