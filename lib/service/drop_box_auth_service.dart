import 'dart:convert';

import 'package:flutter/rendering.dart';
import 'package:http/http.dart' as http;
import 'package:job_app/core/config/dropbox_config.dart';

class DropBoxAuthService {
  static final DropBoxAuthService _instance = DropBoxAuthService._internal();
  factory DropBoxAuthService() => _instance;
  DropBoxAuthService._internal();
  static const String _tokenUrl = 'https://api.dropbox.com/oauth2/token';

  String? _cachedAccesToken;
  DateTime? _expiresAt;

  Future<String?> getAccessToken({bool forceRefersh = false}) async {
    final now = DateTime.now();

    if (!forceRefersh &&
        _cachedAccesToken != null &&
        _expiresAt != null &&
        now.isBefore(_expiresAt!.subtract(const Duration(seconds: 60)))) {
      return _cachedAccesToken;
    }

    try {
      final response = await http.post(
        Uri.parse(_tokenUrl),
        headers: {'Content-Type': 'application/x-www-form-urlencoded'},
        body: {
          'grant_type': 'refresh_token',
          'refresh_token': DropboxConfig.refreshToken,
          'client_id': DropboxConfig.appKey,
          'client_secret': DropboxConfig.appSecret,
        },
      );
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body) as Map<String, dynamic>;
        final accessToken = data['access_token'] as String?;
        final expiresIn = (data['expires_in'] as num?)?.toInt() ?? 14400;

        if (accessToken != null && accessToken.isNotEmpty) {
          _cachedAccesToken = accessToken;
          _expiresAt = DateTime.now().add(Duration(seconds: expiresIn));
          return _cachedAccesToken;
        }
        debugPrint(
          'Failed to refresh token (${response.statusCode}): ${response.body}',
        );
        return null;
      }
    } catch (e) {
      debugPrint("Error refreshing Dropbox token: $e");
      return null;
    }
    return null;
  }
}
