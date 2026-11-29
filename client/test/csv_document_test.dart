import 'package:flutter_test/flutter_test.dart';
import 'package:vokabelhain/importing/csv_document.dart';

void main() {
  group('detectCsvDelimiter', () {
    test('detects semicolons and ignores delimiters inside quoted headers', () {
      expect(detectCsvDelimiter('"word, original";translation\nHaus;house'), ';');
    });

    test('defaults to comma', () {
      expect(detectCsvDelimiter('word,translation\nhouse, Haus'), ',');
    });
  });

  group('parseCsvDocument', () {
    test('removes a UTF-8 BOM and parses quoted delimiters and escaped quotes', () {
      final document = parseCsvDocument('\uFEFFword;translation\r\n"house;home";"a ""quoted"" answer"\r\n', ';');

      expect(document.headers, ['word', 'translation']);
      expect(document.rows, [
        ['house;home', 'a "quoted" answer'],
      ]);
    });

    test('rejects files without two named header columns', () {
      expect(() => parseCsvDocument('word\nhouse', ','), throwsFormatException);
      expect(() => parseCsvDocument('word,,translation\nhouse,x, Haus', ','), throwsFormatException);
    });

    test('accepts 10,000 data rows and rejects more', () {
      expect(() => parseCsvDocument('word,translation\n', ','), throwsFormatException);
      final rows = List<String>.generate(10000, (index) => 'word$index,translation$index').join('\n');
      expect(parseCsvDocument('word,translation\n$rows', ',').rows, hasLength(10000));

      final tooManyRows = '$rows\nword10000,translation10000';
      expect(() => parseCsvDocument('word,translation\n$tooManyRows', ','), throwsFormatException);
    });
  });
}
