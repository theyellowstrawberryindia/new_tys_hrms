import 'package:flutter_test/flutter_test.dart';
import 'package:hrms_ys/app/modules/profile/services/bank_document_type_validator.dart';

void main() {
  test('distinguishes PAN, Aadhaar, cheque, and passbook text', () {
    final samples = [
      ('Income Tax Department\nABCDE1234F', BankDocumentType.pan),
      ('UIDAI\n2345 6789 0123', BankDocumentType.aadhaar),
      ('Aadhaar\nXXXX XXXX 0123', BankDocumentType.aadhaar),
      ('Example Bank\nCancelled\nIFSC EXAM0123456', BankDocumentType.bankProof),
      (
        'Example Bank\nSavings Passbook\nAccount No 123456',
        BankDocumentType.bankProof,
      ),
    ];

    for (final (text, expected) in samples) {
      for (final type in BankDocumentType.values) {
        expect(BankDocumentTypeValidator.matches(text, type), type == expected);
      }
    }
  });

  test('an unrelated photo or a number alone does not match a document', () {
    for (final type in BankDocumentType.values) {
      expect(BankDocumentTypeValidator.matches('Hello world', type), isFalse);
      expect(
        BankDocumentTypeValidator.matches('2345 6789 0123', type),
        isFalse,
      );
      expect(BankDocumentTypeValidator.matches('ABCDE1234F', type), isFalse);
    }
  });
}
