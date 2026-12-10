import 'package:flutter_test/flutter_test.dart';
import 'package:numbers/model/fraction.dart';

void main() {
  test('fractions reduce and compare exactly', () {
    expect(Fraction(6, 8), Fraction(3, 4));
    expect(Fraction(1, 3) + Fraction(1, 4), Fraction(7, 12));
    expect(Fraction(1, 2) - Fraction(1, 3), Fraction(1, 6));
    expect(Fraction(1, 8) < Fraction(1, 4), isTrue);
    expect(Fraction(2, -4), Fraction(-1, 2));
    expect(Fraction(5, 4).mixed, '1 1/4');
    expect(lcm(3, 4), 12);
    expect(lcm(4, 6), 12);
    expect(gcd(12, 18), 6);
  });

  test('decimal and percent forms are exact or null', () {
    expect(Fraction(3, 4).decimal(), '0.75');
    expect(Fraction(1, 3).decimal(), isNull);
    expect(Fraction(1, 8).decimal(), '0.125');
    expect(Fraction(36).decimal(), '36');
    expect(Fraction(2, 5).percent(), '40%');
    expect(Fraction(3, 2).percent(), '150%');
    expect(Fraction(1, 8).percent(), '12.5%');
  });

  test('parse reads every form a child can type', () {
    expect(Fraction.parse('3/4'), (Fraction(3, 4), NumForm.fraction));
    expect(Fraction.parse('0.75'), (Fraction(3, 4), NumForm.decimal));
    expect(Fraction.parse('.5'), (Fraction(1, 2), NumForm.decimal));
    expect(Fraction.parse('75%'), (Fraction(3, 4), NumForm.percent));
    expect(Fraction.parse('₹36.50'), (Fraction(73, 2), NumForm.decimal));
    expect(Fraction.parse('12'), (Fraction(12), NumForm.whole));
    // 3.60 is the same amount as 3.6 (MC7 relies on this).
    expect(Fraction.parse('3.60')!.$1, Fraction.parse('3.6')!.$1);
    expect(Fraction.parse('1/0'), isNull);
    expect(Fraction.parse('3/'), isNull);
    expect(Fraction.parse(''), isNull);
  });

  test('money', () {
    expect(rupees(6350), '₹63.50');
    expect(rupees(50000), '₹500');
    expect(rupees(305, always2: true), '₹3.05');
    expect(fewestPieces(28700), 6); // 200 + 50 + 20 + 10 + 5 + 2
    expect(fewestPieces(100), 1);
  });
}
