/// Exact numbers for the whole app. Fractions are integer pairs, decimals
/// and percents are fractions over 10, 100 or 1000, money is integer paise.
/// Nothing here uses `double`, so answers are never compared inexactly.
library;

int gcd(int a, int b) {
  a = a.abs();
  b = b.abs();
  while (b != 0) {
    final t = a % b;
    a = b;
    b = t;
  }
  return a;
}

int lcm(int a, int b) => a == 0 || b == 0 ? 0 : (a ~/ gcd(a, b)) * b;

/// How an amount is written.
enum NumForm { whole, fraction, decimal, percent }

class Fraction implements Comparable<Fraction> {
  /// Numerator and denominator in lowest terms; [d] is always positive.
  final int n;
  final int d;

  const Fraction._(this.n, this.d);

  factory Fraction(int n, [int d = 1]) {
    if (d == 0) throw ArgumentError('zero denominator');
    if (d < 0) {
      n = -n;
      d = -d;
    }
    final g = gcd(n, d);
    if (g == 0) return zero;
    return Fraction._(n ~/ g, d ~/ g);
  }

  static const Fraction zero = Fraction._(0, 1);
  static const Fraction one = Fraction._(1, 1);

  /// A decimal written with [digits] after the point, e.g. (45, 2) = 0.45.
  factory Fraction.decimal(int scaled, int digits) =>
      Fraction(scaled, _pow10(digits));

  /// [p] percent.
  factory Fraction.percent(int p) => Fraction(p, 100);

  /// Rupees as an amount of paise / 100.
  factory Fraction.paise(int paise) => Fraction(paise, 100);

  Fraction operator +(Fraction o) => Fraction(n * o.d + o.n * d, d * o.d);
  Fraction operator -(Fraction o) => Fraction(n * o.d - o.n * d, d * o.d);
  Fraction operator *(Fraction o) => Fraction(n * o.n, d * o.d);
  Fraction operator /(Fraction o) => Fraction(n * o.d, d * o.n);

  Fraction times(int k) => Fraction(n * k, d);

  @override
  int compareTo(Fraction o) => (n * o.d).compareTo(o.n * d);
  bool operator <(Fraction o) => compareTo(o) < 0;
  bool operator >(Fraction o) => compareTo(o) > 0;
  bool operator <=(Fraction o) => compareTo(o) <= 0;
  bool operator >=(Fraction o) => compareTo(o) >= 0;

  @override
  bool operator ==(Object other) =>
      other is Fraction && other.n == n && other.d == d;

  @override
  int get hashCode => Object.hash(n, d);

  bool get isWhole => d == 1;

  /// Whole part (rounds toward zero).
  int get whole => n ~/ d;

  /// "3/4", or "2" for a whole number.
  String get text => d == 1 ? '$n' : '$n/$d';

  /// "2 1/2" for more than one, else [text].
  String get mixed {
    if (d == 1 || n.abs() < d) return text;
    final w = n ~/ d, r = n.abs() % d;
    return '$w $r/$d';
  }

  /// Exact decimal with at most [places] digits after the point, or null
  /// when it does not end within that (1/3 never ends).
  String? decimal([int places = 3]) {
    for (var k = 0; k <= places; k++) {
      final p = _pow10(k);
      if ((n * p) % d == 0) return _formatScaled(n * p ~/ d, k);
    }
    return null;
  }

  /// "45%" when the amount is a whole number of hundredths, "12.5%" for a
  /// half hundredth, else null.
  String? percent() {
    final p = times(100);
    if (p.isWhole) return '${p.n}%';
    final d1 = p.decimal(1);
    return d1 == null ? null : '$d1%';
  }

  /// The amount in a given [form], if it can be written exactly.
  String? inForm(NumForm form) => switch (form) {
    NumForm.whole => isWhole ? '$n' : null,
    NumForm.fraction => text,
    NumForm.decimal => decimal(),
    NumForm.percent => percent(),
  };

  @override
  String toString() => text;

  /// Reads a typed answer: "3/4", "0.75", "75%", "12" or "₹3.50". Returns
  /// the amount and the form it was written in, or null.
  static (Fraction, NumForm)? parse(String raw) {
    var s = raw.replaceAll(' ', '').replaceAll('₹', '').replaceAll(',', '');
    if (s.isEmpty) return null;
    var form = NumForm.whole;
    var scale = Fraction.one;
    if (s.endsWith('%')) {
      s = s.substring(0, s.length - 1);
      form = NumForm.percent;
      scale = Fraction(1, 100);
    }
    Fraction? v;
    if (s.contains('/')) {
      if (form == NumForm.percent) return null;
      final parts = s.split('/');
      if (parts.length != 2) return null;
      final a = int.tryParse(parts[0]), b = int.tryParse(parts[1]);
      if (a == null || b == null || b == 0) return null;
      v = Fraction(a, b);
      form = NumForm.fraction;
    } else if (s.contains('.')) {
      final parts = s.split('.');
      if (parts.length != 2 || parts[1].isEmpty || parts[1].length > 6) {
        return null;
      }
      final w = parts[0].isEmpty ? 0 : int.tryParse(parts[0]);
      final f = int.tryParse(parts[1]);
      if (w == null || f == null || f < 0) return null;
      v = Fraction.decimal(w * _pow10(parts[1].length) + f, parts[1].length);
      if (form != NumForm.percent) form = NumForm.decimal;
    } else {
      final w = int.tryParse(s);
      if (w == null) return null;
      v = Fraction(w);
    }
    return (v * scale, form);
  }
}

int _pow10(int k) {
  var p = 1;
  for (var i = 0; i < k; i++) {
    p *= 10;
  }
  return p;
}

String _formatScaled(int scaled, int places) {
  if (places == 0) return '$scaled';
  final neg = scaled < 0;
  final s = scaled.abs().toString().padLeft(places + 1, '0');
  final cut = s.length - places;
  return '${neg ? '-' : ''}${s.substring(0, cut)}.${s.substring(cut)}';
}

/// "₹63.50", or "₹500" for whole rupees.
String rupees(int paise, {bool always2 = false}) {
  final r = paise ~/ 100, p = paise % 100;
  if (p == 0 && !always2) return '₹$r';
  return '₹$r.${p.toString().padLeft(2, '0')}';
}

/// Rupee notes and coins the tray offers, in paise, biggest first.
const List<int> denominations = [
  50000, 20000, 10000, 5000, 2000, 1000, 500, 200, 100,
];

/// Coins (the rest are notes): ₹1, 2, 5, 10, 20 coins. ₹10 and ₹20 also
/// come as notes; the tray shows them as notes.
bool isCoin(int paise) => paise <= 500;

/// Fewest notes and coins that make [paise] (greedy works for rupees).
int fewestPieces(int paise) {
  var left = paise, count = 0;
  for (final d in denominations) {
    count += left ~/ d;
    left %= d;
  }
  return left == 0 ? count : -1;
}
