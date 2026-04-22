import 'dart:convert';

import 'package:budget/functions.dart';
import 'package:crypto/crypto.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter/foundation.dart';

/// HMAC-SHA256 as lowercase hex. Key = [groupKey], message = [deviceRawId].
String hmacSha256HexForDevice(String groupKey, String deviceRawId) {
  final mac = Hmac(sha256, utf8.encode(groupKey));
  return mac.convert(utf8.encode(deviceRawId)).toString();
}

/// Android: stable device id when available; iOS: `identifierForVendor`; web/other: [getDeviceInfo] string.
Future<String> rawDeviceIdForGroupHash() async {
  if (kIsWeb) {
    return await getDeviceInfo();
  }
  try {
    final plugin = DeviceInfoPlugin();
    if (defaultTargetPlatform == TargetPlatform.android) {
      final AndroidDeviceInfo info = await plugin.androidInfo;
      return info.id;
    }
    if (defaultTargetPlatform == TargetPlatform.iOS) {
      final IosDeviceInfo info = await plugin.iosInfo;
      return info.identifierForVendor ?? info.model;
    }
  } catch (e) {
    print('rawDeviceIdForGroupHash: $e');
  }
  return await getDeviceInfo();
}
