import 'package:flutter/services.dart';

class AppFormRegex {
  AppFormRegex._();

  static final emailCom = RegExp(r'^[a-z0-9._%+-]+@[a-z0-9.-]+\.com$');
  static final nome = RegExp(
    r"^[A-Za-z\u00C0-\u00FF]+(?:[ '\-][A-Za-z\u00C0-\u00FF]+)*$",
  );
  static final telefone = RegExp(r'^\d{10,11}$');
}

class LowerCaseTextFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    return newValue.copyWith(
      text: newValue.text.toLowerCase(),
      selection: newValue.selection,
      composing: TextRange.empty,
    );
  }
}

class AppFormSanitizer {
  AppFormSanitizer._();

  static String digitsOnly(String input) {
    return input.replaceAll(RegExp(r'\D'), '');
  }
}
