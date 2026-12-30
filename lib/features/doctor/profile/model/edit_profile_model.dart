import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';

class EditProfileRequestModel {
  final String fullName;
  final String email;
  final String country;
  final String state;
  final String city;
  final List<String> languagesSpoken;
  final File? profilePhoto;

  const EditProfileRequestModel({
    required this.fullName,
    required this.email,
    required this.country,
    required this.state,
    required this.city,
    required this.languagesSpoken,
    this.profilePhoto,
  });

  Map<String, dynamic> toJson() => {
        'full_name': fullName,
        'email': email,
        'country': country,
        'state': state,
        'city': city,
        'languages_spoken': languagesSpoken,
      };

  Future<FormData> toFormData() async {
    final map = <String, dynamic>{
      'full_name': fullName,
      'email': email,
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

class EditProfileResponseModel {
  final String message;
  final int? id;
  final String fullName;
  final String phoneNumber;
  final String email;
  final String country;
  final String state;
  final String city;
  final List<String> languagesSpoken;
  final String? profilePhotoUrl;

  const EditProfileResponseModel({
    required this.message,
    this.id,
    required this.fullName,
    required this.phoneNumber,
    required this.email,
    required this.country,
    required this.state,
    required this.city,
    required this.languagesSpoken,
    this.profilePhotoUrl,
  });

  factory EditProfileResponseModel.fromJson(Map<dynamic, dynamic> json) {
    final rawLangs = json['languages_spoken'];
    final langs = rawLangs is List
        ? rawLangs.map((e) => e.toString()).toList()
        : <String>[];

    return EditProfileResponseModel(
      message: json['message']?.toString() ?? '',
      id: json['id'] is int
          ? json['id'] as int
          : int.tryParse(json['id']?.toString() ?? ''),
      fullName: json['full_name']?.toString() ?? '',
      phoneNumber: json['phone_number']?.toString() ?? '',
      email: json['email']?.toString() ?? '',
      country: json['country']?.toString() ?? '',
      state: json['state']?.toString() ?? '',
      city: json['city']?.toString() ?? '',
      languagesSpoken: langs,
      profilePhotoUrl: json['profile_photo_url']?.toString(),
    );
  }
}
