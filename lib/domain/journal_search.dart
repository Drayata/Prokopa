/// Mencocokkan judul dan isi tanpa membedakan huruf besar dan kecil.
bool journalMatches(
  String query, {
  required String title,
  required String body,
}) {
  final needle = query.trim().toLowerCase();
  return title.toLowerCase().contains(needle) ||
      body.toLowerCase().contains(needle);
}
