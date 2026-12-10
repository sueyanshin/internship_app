import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:job_app/service/drop_box_auth_service.dart';
import 'package:http/http.dart' as http;

class DropBoxUploadService {
  static const String _uploadUrl =
      'https://content.dropboxapi.com/2/files/upload';
  static const String _createSharedLinkUrl =
      'https://api.dropboxapi.com/2/sharing/create_shared_link_with_settings';
  static const String _listSharedLinksUrl =
      'https://api.dropboxapi.com/2/sharing/list_shared_links';

  DropBoxUploadService();

  Future<String?> uploadPhotoAndGetDirectUrl({
    required File imageFile,
    required String dropboxPath,
  }) async {
    try {
      final token = await DropBoxAuthService().getAccessToken();
      if (token == null || token.isEmpty) {
        debugPrint("Missing Dropbox access token");
        return null;
      }
      final bytes = await imageFile.readAsBytes();
      final apiArg = jsonEncode({
        'path': dropboxPath,
        'mode': 'add',
        'autorename': true,
        'mute': false,
      });

      final uploadResponse = await http.post(
        Uri.parse(_uploadUrl),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/octet-stream',
          'Dropbox-API-Arg': apiArg,
        },
        body: bytes,
      );

      if (uploadResponse.statusCode != 200) {
        debugPrint(
          "Upload failed (${uploadResponse.statusCode}): ${uploadResponse.body}",
        );
        return null;
      }
      final uploadedMeta =
          jsonDecode(uploadResponse.body) as Map<String, dynamic>;
      final actualPath =
          (uploadedMeta['path_display'] as String?) ?? dropboxPath;

      final sharedUrl = await _getOrCreateShareLink(
        path: actualPath,
        token: token,
      );

      if (sharedUrl == null) return null;

      return _toDirectImageUrl(sharedUrl);
    } catch (e) {
      debugPrint("Upload & URL error: $e");
      return null;
    }
  }

  Future<String?> _getOrCreateShareLink({
    required String path,
    required String token,
  }) async {
    final headers = {
      'Authorization': 'Bearer $token',
      'Content-Type': 'application/json',
    };

    /// creating a new share link
    final createResponse = await http.post(
      Uri.parse(_createSharedLinkUrl),
      headers: headers,
      body: jsonEncode({
        'path': path,
        'settings': {'requested_visibility': 'public'},
      }),
    );

    if (createResponse.statusCode == 200) {
      final data = jsonDecode(createResponse.body) as Map<String, dynamic>;
      return data['url'] as String?;
    }

    // shared link already exist (409 conflict)
    if (createResponse.statusCode == 409) {
      final listResponse = await http.post(
        Uri.parse(_listSharedLinksUrl),
        headers: headers,
        body: jsonEncode({'path': path, 'direct_only': true}),
      );

      if (listResponse.statusCode == 200) {
        final data = jsonDecode(listResponse.body) as Map<String, dynamic>;
        final links = (data['links'] as List?) ?? [];
        if (links.isEmpty) {
          return (links.first as Map<String, dynamic>)['url'] as String?;
        }
      }
    }
    debugPrint(
      'Shared link error (${createResponse.statusCode}): ${createResponse.body}',
    );

    return null;
  }

  String _toDirectImageUrl(String shareUrl) {
    final uri = Uri.parse(shareUrl);
    final updatedQuery = Map<String, String>.from(uri.queryParameters);
    updatedQuery['raw'] = '1';
    updatedQuery.remove('dl');
    return uri.replace(queryParameters: updatedQuery).toString();
  }
}
