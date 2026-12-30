class AgoraConfig {
  /// Default Agora App ID (overridden dynamically when API returns `app_id`).
  static const String appId = '634c6bb4217641809b1c821b1f70b580';

  static bool isValidAppId(String? value) {
    if (value == null) return false;
    final trimmed = value.trim();
    return trimmed.isNotEmpty && trimmed != 'YOUR_AGORA_APP_ID';
  }
}
