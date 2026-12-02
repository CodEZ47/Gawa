import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';

/// SharedPreferences key for the per-install random id used in Gawa HMACs.
/// Literal for audits: **gawa_install_id** (do not use Android build id).
const String kGawaInstallIdPrefsKey = 'gawa_install_id';

/// HMAC-SHA256 as lowercase hex. Key = [groupKey], message = [deviceRawId].
String hmacSha256HexForDevice(String groupKey, String deviceRawId) {
  final mac = Hmac(sha256, utf8.encode(groupKey));
  return mac.convert(utf8.encode(deviceRawId)).toString();
}

/// Persisted random install id (UUID v4), generated once per app install.
///
/// Used as the HMAC message for [hmacSha256HexForDevice] so different phones
/// never share the same device fingerprint (unlike Android `Build.id`).
Future<String> rawDeviceIdForGroupHash() async {
  final prefs = await SharedPreferences.getInstance();
  var id = prefs.getString(kGawaInstallIdPrefsKey);
  if (id == null || id.trim().isEmpty) {
    id = const Uuid().v4();
    await prefs.setString(kGawaInstallIdPrefsKey, id);
    debugPrint('[GawaSync] persisted new $kGawaInstallIdPrefsKey');
  }
  return id;
}

/// True when this device's HMAC hash matches [ownerDeviceIdHash] for [groupKey].
Future<bool> deviceMatchesGroupOwner({
  required String groupKey,
  required String? ownerDeviceIdHash,
}) async {
  if (ownerDeviceIdHash == null || ownerDeviceIdHash.isEmpty) return false;
  final raw = await rawDeviceIdForGroupHash();
  return hmacSha256HexForDevice(groupKey, raw) == ownerDeviceIdHash;
}
