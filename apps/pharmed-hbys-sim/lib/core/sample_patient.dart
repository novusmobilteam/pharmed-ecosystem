import 'dart:math';

import 'package:pharmed_core/pharmed_core.dart';

/// Test için rastgele ama geçerli hasta verisi (TC kontrol haneleri doğru).
class SamplePatient {
  SamplePatient._();

  static final _rnd = Random();

  static const _femaleNames = ['Ayşe', 'Fatma', 'Zeynep', 'Elif', 'Merve', 'Hatice', 'Emine', 'Büşra', 'Esra'];
  static const _maleNames = ['Mehmet', 'Mustafa', 'Ahmet', 'Ali', 'Hüseyin', 'Hasan', 'İbrahim', 'Yusuf', 'Emre'];
  static const _surnames = ['Yılmaz', 'Kaya', 'Demir', 'Şahin', 'Çelik', 'Yıldız', 'Öztürk', 'Aydın', 'Arslan', 'Doğan'];

  static T _pick<T>(List<T> l) => l[_rnd.nextInt(l.length)];

  static String tcNo() {
    final d = <int>[1 + _rnd.nextInt(9), for (var i = 0; i < 8; i++) _rnd.nextInt(10)];
    final odd = d[0] + d[2] + d[4] + d[6] + d[8];
    final even = d[1] + d[3] + d[5] + d[7];
    d.add(((odd * 7 - even) % 10 + 10) % 10);
    d.add(d.reduce((a, b) => a + b) % 10);
    return d.join();
  }

  static String protocolNo() => (100000000 + _rnd.nextInt(900000000)).toString();

  static Patient create() {
    final female = _rnd.nextBool();
    final surname = _pick(_surnames);
    final age = 1 + _rnd.nextInt(90);
    final now = DateTime.now();
    return Patient(
      name: female ? _pick(_femaleNames) : _pick(_maleNames),
      surname: surname,
      tcNo: tcNo(),
      protocolNo: protocolNo(),
      gender: female ? Gender.female : Gender.male,
      birthDate: DateTime(now.year - age, 1 + _rnd.nextInt(12), 1 + _rnd.nextInt(28)),
      weight: age < 12 ? 10 + _rnd.nextInt(30) : 50 + _rnd.nextInt(50),
      motherName: _pick(_femaleNames),
      fatherName: _pick(_maleNames),
      phone: '05${30 + _rnd.nextInt(30)}${(1000000 + _rnd.nextInt(9000000))}',
      address: 'Antalya',
    );
  }
}
