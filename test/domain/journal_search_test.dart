import 'package:flutter_test/flutter_test.dart';
import 'package:prokopa/domain/journal_search.dart';

void main() {
  test('mencocokkan judul dan isi tanpa membedakan huruf', () {
    bool match(String query) =>
        journalMatches(query, title: 'Hari Pelan', body: 'Baca buku di TERAS');
    expect(match('pelan'), isTrue);
    expect(match(' teras '), isTrue);
    expect(match(''), isTrue);
    expect(match('kerja'), isFalse);
  });
}
