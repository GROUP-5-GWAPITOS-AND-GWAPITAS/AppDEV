import 'dart:async';
import 'dart:io' show SocketException;
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'theme.dart';

const String apiBaseUrl = 'https://appdev-1-3wzb.onrender.com';
const Duration apiTimeout = Duration(seconds: 35);

/// Returns a user-friendly message for network/cold-start errors on Render.
String friendlyApiError(Object error) {
  final msg = error.toString().toLowerCase();
  if (error is SocketException ||
      error is TimeoutException ||
      error is http.ClientException ||
      msg.contains('socketexception') ||
      msg.contains('timeout') ||
      msg.contains('failed host lookup') ||
      msg.contains('connection refused') ||
      msg.contains('connection reset') ||
      msg.contains('xmlhttprequest')) {
    return 'Waking up server, please wait 30 seconds...';
  }
  return 'Something went wrong. Please try again.';
}

void showApiErrorSnackBar(BuildContext context, Object error) {
  if (!context.mounted) return;
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.cloud_sync_rounded, color: surfaceWhite, size: 18),
            const SizedBox(width: 10),
            Expanded(child: Text(friendlyApiError(error))),
          ],
        ),
        backgroundColor: errorColor,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        duration: const Duration(seconds: 5),
      ),
    );
}

void showSuccessSnackBar(BuildContext context, String message) {
  if (!context.mounted) return;
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.check_circle_rounded, color: surfaceWhite, size: 18),
            const SizedBox(width: 10),
            Expanded(child: Text(message)),
          ],
        ),
        backgroundColor: successGreen,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
}
