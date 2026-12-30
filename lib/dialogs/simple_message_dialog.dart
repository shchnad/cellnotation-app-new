import 'package:flutter/material.dart';

import '../utils/app_style.dart';

void simpleMessageDialog(BuildContext context, String title, String message) {
  showDialog(
    context: context,
    builder: (context) {
      return AppDialog(
        title: title,
        width: 420,
        content: Text(
          message,
          textAlign: TextAlign.center,
          style: AppStyle.body,
        ),
        actions: [
          AppButton(
            'Close',
            kind: AppButtonKind.secondary,
            onPressed: () => Navigator.of(context).pop(),
          ),
        ],
      );
    },
  );
}