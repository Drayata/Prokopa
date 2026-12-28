String greeting(int hour) => switch (hour) {
  >= 4 && <= 10 => 'Selamat pagi',
  >= 11 && <= 14 => 'Selamat siang',
  >= 15 && <= 17 => 'Selamat sore',
  _ => 'Selamat malam',
};
