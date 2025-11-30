import 'package:flutter/material.dart';

class DialogManger {
  static void showLoading(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => SizedBox(),
    );
  }

  static closeDialog(BuildContext context) {
    Navigator.of(context).pop();
  }
}
