import '../../domain/enums.dart';

extension HabitCategoryView on HabitCategory {
  String get label => switch (this) {
    HabitCategory.sport => 'Olahraga',
    HabitCategory.health => 'Kesehatan',
    HabitCategory.food => 'Makanan',
    HabitCategory.study => 'Belajar',
    HabitCategory.work => 'Kerja',
    HabitCategory.finance => 'Keuangan',
    HabitCategory.worship => 'Ibadah',
    HabitCategory.mind => 'Pikiran',
    HabitCategory.hobby => 'Hobi',
    HabitCategory.home => 'Rumah',
    HabitCategory.social => 'Sosial',
    HabitCategory.other => 'Lainnya',
  };

  /// Path SVG dari `design/sumber/PilihKategori.dc.html`.
  String get icon => switch (this) {
    HabitCategory.sport =>
      'M6.500 7v10M17.500 7v10M3.500 9.500v5M20.500 9.500v5M6.500 12h11',
    HabitCategory.health =>
      'M12 20C7 16.500 3.500 13 3.500 9A4.500 4.500 0 0 1 12 7a4.500 4.50'
          '0 0 0 1 8.500 2c0 4-3.500 7.500-8.500 11zM12 10v5M9.500 12.500h5',
    HabitCategory.food =>
      'M7 3.500v17M4.500 3.500V8A2.500 2.500 0 0 0 7 10.500 2.500 2.500 0'
          ' 0 0 9.500 8V3.500M17 20.500v-17c-2.500 1.500-3.500 4.500-3.500 9H'
          '17',
    HabitCategory.study =>
      'M2.500 9.500L12 5l9.500 4.500L12 14zM6.500 11.500V16c3 2.500 8 2.5'
          '00 11 0v-4.500M21.500 9.500V15',
    HabitCategory.work => 'M4 8h16v11.500H4zM9 8V5h6v3M4 13h16M12 12v2',
    HabitCategory.finance =>
      'M4 7h15v12.500H4zM4 7l11-3v3M19 11.500h-4a1.800 1.800 0 0 0 0 3.60'
          '0h4',
    HabitCategory.worship =>
      'M12 4v13.500M12 4c-1 0-1.500 1-1.500 2.500L8 13l-3 3 4 4.500 3-3 3'
          ' 3 4-4.500-3-3-2.500-6.500C13.500 5 13 4 12 4z',
    HabitCategory.mind =>
      'M12 4a2.200 2.200 0 1 0 0 4.400A2.200 2.200 0 0 0 12 4M12 11c-2.60'
          '0 0-3.800 1.600-4 4l-4 2.500c1 1.500 3 1.500 5 1h6c2 .5 4 .5 5-1L1'
          '6 15c-.2-2.400-1.400-4-4-4',
    HabitCategory.hobby =>
      'M12 3.500a8.500 8.500 0 0 0 0 17c1.500 0 2-1 1.500-2.200-.6-1.600.'
          '3-2.800 2-2.800H18c1.500 0 2.500-1 2.500-3 0-5-4-9-8.500-9zM8 11.5'
          '00v.01M11 7.500v.01M15.500 8.500v.01',
    HabitCategory.home => 'M4 11l8-7 8 7v9H4zM10 20v-5.500h4V20',
    HabitCategory.social =>
      'M8 5a2.500 2.500 0 1 0 0 5 2.500 2.500 0 0 0 0-5M16.500 7a2 2 0 1 '
          '0 0 4 2 2 0 0 0 0-4M3 19.500V18a5 5 0 0 1 10 0v1.500M15 14a4 4 0 0'
          ' 1 6 3.500v2',
    HabitCategory.other =>
      'M12 3.500l2.600 5.500 6 .8-4.400 4.200 1.100 6L12 17l-5.300 3 1.10'
          '0-6-4.400-4.200 6-.8z',
  };
}
