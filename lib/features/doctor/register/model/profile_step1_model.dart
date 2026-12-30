import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';

class ProfileStep1RequestModel {
  final String phoneNumber;
  final String role;
  final String fullName;
  final String email;
  final String location;
  final String gender;
  final String country;
  final String state;
  final String city;
  final List<String> languagesSpoken;
  final File? profilePhoto;

  const ProfileStep1RequestModel({
    required this.phoneNumber,
    this.role = 'DOCTOR',
    required this.fullName,
    required this.email,
    required this.location,
    this.gender = '',
    this.country = '',
    this.state = '',
    this.city = '',
    required this.languagesSpoken,
    this.profilePhoto,
  });

  Future<FormData> toFormData() async {
    final map = <String, dynamic>{
      'phone_number': phoneNumber,
      'role': role,
      'full_name': fullName,
      'email': email,
      'location': location,
      'gender': gender,
      'country': country,
      'state': state,
      'city': city,
      'languages_spoken': jsonEncode(languagesSpoken),
    };

    if (profilePhoto != null) {
      final path = profilePhoto!.path;
      final fileName = path.split(Platform.pathSeparator).last;
      map['profile_photo'] = await MultipartFile.fromFile(
        path,
        filename: fileName,
      );
    }

    return FormData.fromMap(map);
  }
}

class ProfileStep1ResponseModel {
  final String message;
  final int? id;
  final String? role;
  final String? roleLabel;
  final String fullName;
  final String phoneNumber;
  final bool isPhoneVerified;
  final String email;
  final String location;
  final String city;
  final String state;
  final String gender;
  final List<String> languagesSpoken;
  final String? profilePhotoUrl;
  final String? nextStep;

  const ProfileStep1ResponseModel({
    required this.message,
    this.id,
    this.role,
    this.roleLabel,
    required this.fullName,
    required this.phoneNumber,
    required this.isPhoneVerified,
    required this.email,
    required this.location,
    this.city = '',
    this.state = '',
    this.gender = '',
    required this.languagesSpoken,
    this.profilePhotoUrl,
    this.nextStep,
  });

  factory ProfileStep1ResponseModel.fromJson(Map<dynamic, dynamic> json) {
    final rawLanguages = json['languages_spoken'];
    final languages = rawLanguages is List
        ? rawLanguages.map((e) => e.toString()).toList()
        : <String>[];

    return ProfileStep1ResponseModel(
      message: json['message']?.toString() ?? '',
      id: json['id'] is int
          ? json['id'] as int
          : int.tryParse(json['id']?.toString() ?? ''),
      role: json['role']?.toString(),
      roleLabel: json['role_label']?.toString(),
      fullName: json['full_name']?.toString() ?? '',
      phoneNumber: json['phone_number']?.toString() ?? '',
      isPhoneVerified: json['is_phone_verified'] == true,
      email: json['email']?.toString() ?? '',
      location: json['location']?.toString() ?? '',
      city: json['city']?.toString() ?? '',
      state: json['state']?.toString() ?? '',
      gender: json['gender']?.toString() ?? '',
      languagesSpoken: languages,
      profilePhotoUrl: json['profile_photo_url']?.toString(),
      nextStep: json['next_step']?.toString(),
    );
  }
}
