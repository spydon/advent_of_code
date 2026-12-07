import 'package:test/test.dart';
import 'package:year2026/day_7_2.dart';

void main() {
  test('Edge', () {
    final VGPBJ = Coordinates('VGPBJ', 10613, 12853);
    final PG = Coordinates('PG', 10693, 12606);
    final TNDT = Coordinates('TNDT', PG.x - 33, PG.y + 213);
    expect(TNDT, Coordinates('TNDT', 10660, 12819));

    final FFN = Coordinates(
      'FFN',
      TNDT.x - (VGPBJ.x - TNDT.x),
      TNDT.y - (VGPBJ.y - TNDT.y),
    );
    expect(FFN, Coordinates('FFN', 10707, 12785));

    final FHMFS = Coordinates('FHMFS', FFN.x - 232, FFN.y + 171);
    expect(FHMFS, Coordinates('FHMFS', 10475, 12956));
  });
}
