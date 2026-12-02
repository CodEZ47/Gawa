import 'package:flutter/material.dart';

/// Shared layout constants for Gawa group screens (used with
/// [PageFramework.horizontalPaddingConstrained] and optional
/// [PageFramework.getExtraHorizontalPadding]).
class GawaGroupsLayout {
  GawaGroupsLayout._();

  /// Horizontal inset matches [PageFramework] extra padding on group pages.
  static const EdgeInsetsDirectional emptyStatePadding =
      EdgeInsetsDirectional.fromSTEB(13, 20, 13, 20);
}
