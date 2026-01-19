import 'package:flutter/material.dart';

final messangerKey = GlobalKey<ScaffoldMessengerState>();

void toastMessage(String message, {String? title, bool isSuccess = true}) {
  if (message.isEmpty) return;

  final snackBar = SnackBar(
    content: Container(
      padding: const EdgeInsets.all(16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            isSuccess ? Icons.thumb_up_outlined : Icons.thumb_down_outlined,
            size: 25,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [if (title != null) Text(title), Text(message)],
            ),
          ),
        ],
      ),
    ),
    backgroundColor: Colors.white,
    duration: const Duration(seconds: 3),
    behavior: SnackBarBehavior.floating,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(8),
      side: BorderSide(color: isSuccess ? const Color(0xFF009951) : Colors.red),
    ),
    showCloseIcon: true,
    closeIconColor: const Color(0xFF2C2C2C),
  );

  final messenger = messangerKey.currentState;
  if (messenger != null) {
    messenger
      ..removeCurrentSnackBar()
      ..showSnackBar(snackBar);
  }
}
