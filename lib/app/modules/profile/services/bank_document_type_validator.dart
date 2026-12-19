import 'dart:io';

import 'package:flutter/services.dart';

enum BankDocumentType {
  pan('PAN card', 'pan_img'),
  aadhaar('Aadhaar card', 'aadhar_img'),
  bankProof('cancelled cheque or passbook', 'bank_passbook_img');

  const BankDocumentType(this.label, this.field);

  final String label;
  final String field;
}

class BankDocumentTypeValidator {
  static const _channel = MethodChannel('com.tys.hrms/document_ocr');

  static Future<String?> validate(File file, BankDocumentType expected) async {
    try {
      final text = await _channel
          .invokeMethod<String>('recognize', {'path': file.path})
          .timeout(const Duration(seconds: 15));
      if (matches(text ?? '', expected)) return null;
      return "Couldn’t verify this as a ${expected.label}. "
          'Choose a clear photo showing the full document.';
    } on Exception {
      return 'Couldn’t scan this photo. Choose another image and try again.';
    }
  }

  static bool matches(String recognizedText, BankDocumentType expected) {
    final text = recognizedText.toUpperCase().replaceAll(RegExp(r'\s+'), ' ');
    final pan = RegExp(r'\b[A-Z]{5}[0-9]{4}[A-Z]\b').hasMatch(text);
    final aadhaarNumber = RegExp(
      r'\b[2-9][0-9]{3}[ -]?[0-9]{4}[ -]?[0-9]{4}\b|'
      r'\bX{4}[ -]?X{4}[ -]?[0-9]{4}\b',
    ).hasMatch(text);
    final aadhaarLabel = RegExp(r'\b(?:AADHAAR|AADHAR|UIDAI)\b').hasMatch(text);
    final ifsc = RegExp(r'\b[A-Z]{4}0[A-Z0-9]{6}\b').hasMatch(text);
    final bankLabel = RegExp(r'\bBANK\b').hasMatch(text);
    final chequeLabel = RegExp(
      r'\b(?:CHEQUE|CHEQUE NO|CANCELLED|PAY TO THE ORDER OF|A/C PAYEE)\b',
    ).hasMatch(text);
    final passbookLabel = RegExp(r'\bPASS[ -]?BOOK\b').hasMatch(text);
    final accountLabel = RegExp(r'\b(?:ACCOUNT|A/C)\s*(?:NO|NUMBER)\b')
        .hasMatch(text);

    return switch (expected) {
      BankDocumentType.pan =>
        pan &&
            (text.contains('INCOME TAX') ||
                text.contains('PERMANENT ACCOUNT NUMBER') ||
                RegExp(r'\bPAN\s+CARD\b').hasMatch(text)),
      BankDocumentType.aadhaar => aadhaarLabel && aadhaarNumber,
      BankDocumentType.bankProof =>
        (passbookLabel && (bankLabel || ifsc || accountLabel)) ||
            (chequeLabel &&
                (bankLabel || ifsc) &&
                (ifsc || accountLabel || text.contains('RUPEES'))),
    };
  }
}
