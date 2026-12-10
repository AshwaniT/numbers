import 'dart:math';

import '../l10n/lang.dart';
import '../model/fraction.dart';
import 'level.dart';

// Seeded question generators, one per level. Each returns the right answer
// plus the wrong answers children really give, tagged with a misconception
// id, so feedback can show the tool proving the mistake wrong.

Fraction _f(int n, [int d = 1]) => Fraction(n, d);
T _pick<T>(Random r, List<T> xs) => xs[r.nextInt(xs.length)];

/// A multiple-choice question; [wrong] options may carry a misconception.
Question choice(
  Random r,
  String prompt,
  String right,
  List<(String, String?)> wrong, {
  Visual? visual,
  List<String> hints = const [],
  String? explain,
  Visual? proof,
  bool keepOrder = false,
}) {
  // Drop wrong options that repeat another option or the answer.
  final seen = {right};
  final opts = <(String, String?)>[
    (right, null),
    for (final w in wrong)
      if (seen.add(w.$1)) w,
  ];
  if (!keepOrder) opts.shuffle(r);
  final options = [for (final o in opts) o.$1];
  return Question(
    prompt: prompt,
    kind: QKind.choice,
    visual: visual,
    options: options,
    answer: options.indexOf(right),
    optionMc: {
      for (var i = 0; i < opts.length; i++)
        i: ?opts[i].$2,
    },
    hints: hints,
    explain: explain,
    proof: proof,
  );
}

Question typed(
  String prompt,
  Fraction value, {
  Set<NumForm> forms = const {NumForm.whole},
  Map<Fraction, String> mc = const {},
  Visual? visual,
  String prefix = '',
  String suffix = '',
  List<String> hints = const [],
  String? explain,
  Visual? proof,
  NumForm readout = NumForm.fraction,
}) => Question(
  prompt: prompt,
  kind: QKind.type,
  readout: readout,
  value: value,
  forms: forms,
  typedMc: mc,
  visual: visual,
  prefix: prefix,
  suffix: suffix,
  hints: hints,
  explain: explain,
  proof: proof,
);

/// "A friend wrote this — is it right?" then fix it.
Question spot(String work, Question fix, {String? mc, Visual? proof}) =>
    Question(
      prompt: tr('A friend wrote this. Is it right?',
          'एक दोस्त ने यह लिखा। क्या यह सही है?'),
      kind: QKind.choice,
      visual: FriendVisual(work),
      options: [tr('Right', 'सही'), tr('Wrong', 'ग़लत')],
      answer: 1,
      optionMc: {0: ?mc},
      fix: fix,
      proof: proof,
      hints: [
        tr('Check it on the tool before you decide.',
            'तय करने से पहले टूल पर जाँचो।'),
      ],
    );

String _yes() => tr('Yes', 'हाँ');
String _no() => tr('No', 'नहीं');

// ------------------------------------------------------------ Multiples

Question genW1(Random r, int i) {
  final s = 2 + r.nextInt(5); // 2..6
  final k = 3 + r.nextInt(5); // 3..7
  switch (i % 3) {
    case 0:
      return Question(
        prompt: tr('A $s-frog starts at 0 and jumps $k times. Tap the stone it lands on.',
            '$s वाला मेंढक 0 से शुरू करके $k बार कूदता है। वह जिस पत्थर पर पहुँचे, उसे दबाओ।'),
        kind: QKind.stone,
        stoneMax: s * k + s,
        frogs: [s],
        stoneTarget: s * k,
        hints: [
          tr('Press Jump $s to make it hop. Count the jumps.',
              '"$s कूदो" दबाओ, वह कूदेगा। छलाँगें गिनो।'),
          tr('$k jumps of $s is $k × $s.', '$s की $k छलाँगें = $k × $s।'),
        ],
        explain: tr('$k jumps of $s land on ${s * k}.',
            '$s की $k छलाँगें ${s * k} पर पहुँचती हैं।'),
      );
    case 1:
      final m = s * k;
      return choice(
        r,
        tr('Which stone does a $s-frog land on?', '$s वाला मेंढक किस पत्थर पर पहुँचता है?'),
        '$m',
        [('${m + 1}', null), ('${m - 1}', null), ('${m + s ~/ 2 + 1}', null)],
        hints: [
          tr('A $s-frog only lands on the $s times table.',
              '$s वाला मेंढक सिर्फ़ $s के पहाड़े पर पहुँचता है।'),
          tr('Is it $s × something?', 'क्या यह $s × कुछ है?'),
        ],
      );
    default:
      return typed(
        tr('A $s-frog jumps $k times from 0. Which stone?',
            '$s वाला मेंढक 0 से $k बार कूदता है। कौन-सा पत्थर?'),
        _f(s * k),
        visual: FrogsVisual(s * k + s, [(s, 0)]),
        hints: [
          tr('Skip-count: $s, ${2 * s}, ${3 * s}…', 'गिनते जाओ: $s, ${2 * s}, ${3 * s}…'),
          tr('$k × $s = ?', '$k × $s = ?'),
        ],
      );
  }
}

const _frogPairs = [(2, 3), (3, 4), (2, 5), (4, 6), (3, 5), (4, 5), (6, 8), (2, 7), (3, 6), (4, 10)];

Question genW2(Random r, int i) {
  final (a, b) = _pick(r, _frogPairs);
  final m = lcm(a, b);
  if (i.isEven) {
    return Question(
      prompt: tr('A $a-frog and a $b-frog start at 0. Tap the first stone they both land on.',
          '$a वाला और $b वाला मेंढक 0 से शुरू करते हैं। पहला पत्थर दबाओ जिस पर दोनों पहुँचें।'),
      kind: QKind.stone,
      stoneMax: max(m + b, 24),
      frogs: [a, b],
      stoneTarget: m,
      hints: [
        tr('Jump both frogs and watch for a stone with both colours.',
            'दोनों मेंढकों को कुदाओ और दोनों रंगों वाला पत्थर ढूँढो।'),
        tr('List the $b times table and find the first one that $a also lands on.',
            '$b का पहाड़ा लिखो, पहला ऐसा ढूँढो जिस पर $a वाला भी पहुँचे।'),
      ],
      explain: tr('$m is the first stone both frogs land on.',
          '$m पहला पत्थर है जिस पर दोनों पहुँचते हैं।'),
    );
  }
  final wrong = <(String, String?)>[
    if (a * b != m) ('${a * b}', null),
    ('${a + b}', null),
    if (a * b == m) ('${m + a}', null),
    ('${m + m}', null),
  ];
  return choice(
    r,
    tr('$a-frog and $b-frog: first stone they share?', '$a और $b वाले मेंढक: पहला साझा पत्थर?'),
    '$m',
    wrong.take(3).toList(),
    visual: FrogsVisual(max(m + b, 24), [(a, 0), (b, 0)]),
    hints: [
      tr('It must be in both times tables.', 'यह दोनों पहाड़ों में होना चाहिए।'),
      tr('Multiplying gives a shared stone, but is it the first?',
          'गुणा करने से साझा पत्थर मिलता है, पर क्या वह पहला है?'),
    ],
  );
}

Question genW3(Random r, int i) {
  final n = _pick(r, [12, 16, 18, 20, 24]);
  final fs = [for (var k = 2; k < n; k++) if (n % k == 0) k];
  switch (i % 3) {
    case 0:
      final rows = _pick(r, fs);
      return Question(
        prompt: tr('Arrange $n counters in $rows equal rows.', '$n गोटियों को $rows बराबर पंक्तियों में रखो।'),
        kind: QKind.arrange,
        counters: n,
        counterTarget: rows,
        hints: [
          tr('Use − and + to change the rows.', 'पंक्तियाँ बदलने के लिए − और + दबाओ।'),
          tr('$rows rows of ${n ~/ rows} make $n.', '${n ~/ rows} की $rows पंक्तियाँ = $n।'),
        ],
      );
    case 1:
      final f = _pick(r, fs);
      final nf = [for (var k = 2; k < n; k++) if (n % k != 0) k]..shuffle(r);
      return choice(
        r,
        tr('Which number is a factor of $n? (It makes a full rectangle.)',
            '$n का गुणनखंड कौन-सा है? (जिससे पूरा आयत बने।)'),
        '$f',
        [for (final x in nf.take(3)) ('$x', null)],
        hints: [
          tr('A factor shares $n into equal rows with none left over.',
              'गुणनखंड $n को बराबर पंक्तियों में बाँटता है, कुछ नहीं बचता।'),
          tr('Try dividing $n by each one.', 'हर एक से $n को भाग दो।'),
        ],
      );
    default:
      final (a, b, c) = _pick(r, [(12, 18, 6), (8, 12, 4), (10, 15, 5), (16, 24, 8), (9, 12, 3)]);
      return choice(
        r,
        tr('Biggest common factor of $a and $b?', '$a और $b का सबसे बड़ा साझा गुणनखंड?'),
        '$c',
        [('${c ~/ 2 == 1 ? c * 2 : c ~/ 2}', null), ('${a * b}', null), ('${b - a}', null)]
            .where((o) => o.$1 != '$c')
            .toSet()
            .toList(),
        hints: [
          tr('List the factors of $a, then of $b.', 'पहले $a के, फिर $b के गुणनखंड लिखो।'),
          tr('Find the biggest number in both lists.', 'दोनों सूचियों में सबसे बड़ी संख्या ढूँढो।'),
        ],
      );
  }
}

// ---------------------------------------------------------------- Money

Question genM1(Random r, int i) {
  final rupee = 20 + r.nextInt(480);
  final fewest = i.isOdd || i > 2;
  return Question(
    prompt: fewest
        ? tr('Make ₹$rupee with the fewest notes and coins.',
            'सबसे कम नोट और सिक्कों से ₹$rupee बनाओ।')
        : tr('Make ₹$rupee on the tray.', 'ट्रे पर ₹$rupee बनाओ।'),
    kind: QKind.money,
    moneyTarget: rupee * 100,
    fewest: fewest,
    hints: [
      tr('Start with the biggest note that fits.', 'सबसे बड़े नोट से शुरू करो जो समा जाए।'),
      tr('Fewest pieces: ${fewestPieces(rupee * 100)}.', 'सबसे कम टुकड़े: ${fewestPieces(rupee * 100)}।'),
    ],
  );
}

Question genM2(Random r, int i) {
  final pay = _pick(r, [100, 200, 500]);
  final cost = pay ~/ 4 + r.nextInt(pay * 3 ~/ 4 - 1);
  return typed(
    tr('You pay ₹$pay for a toy that costs ₹$cost. How much change?',
        '₹$cost के खिलौने के लिए ₹$pay देते हो। कितने पैसे वापस मिलेंगे?'),
    _f(pay - cost),
    prefix: '₹',
    visual: MoneyVisual(tags: [(tr('Toy', 'खिलौना'), cost * 100)], tray: [pay * 100]),
    hints: [
      tr('Count up from ₹$cost to ₹$pay.', '₹$cost से ₹$pay तक आगे गिनो।'),
      tr('₹$cost → the next ₹10 → the next ₹100 → ₹$pay.', '₹$cost → अगला ₹10 → अगला ₹100 → ₹$pay।'),
    ],
    explain: tr('₹$cost + ₹${pay - cost} = ₹$pay.', '₹$cost + ₹${pay - cost} = ₹$pay।'),
  );
}

Question genM3(Random r, int i) {
  final rs = 2 + r.nextInt(8);
  final t = 1 + r.nextInt(9);
  if (i.isEven) {
    return choice(
      r,
      tr('Which price is ₹$rs and $t paise?', '₹$rs और $t पैसे कौन-सी कीमत है?'),
      '₹$rs.0$t',
      [('₹$rs.$t', 'MC8'), ('₹$rs.${t}0', 'MC8'), ('₹$t.$rs', null)],
      hints: [
        tr('Paise are hundredths: 2 places after the point.', 'पैसे सौवें भाग हैं: बिंदु के बाद 2 स्थान।'),
        tr('$t paise is 0$t hundredths.', '$t पैसे = 0$t सौवें।'),
      ],
      proof: MoneyVisual(tags: [('₹$rs.$t', rs * 100 + t * 10), ('₹$rs.0$t', rs * 100 + t)]),
    );
  }
  return typed(
    tr('How many paise is ₹$rs.$t?', '₹$rs.$t कितने पैसे हैं?'),
    _f(rs * 100 + t * 10),
    mc: {_f(rs * 100 + t): 'MC8'},
    suffix: tr(' paise', ' पैसे'),
    visual: MoneyVisual(tags: [(tr('Price', 'कीमत'), rs * 100 + t * 10)]),
    hints: [
      tr('₹1 = 100 paise. ₹$rs.$t = ₹$rs.${t}0.', '₹1 = 100 पैसे। ₹$rs.$t = ₹$rs.${t}0।'),
      tr('$rs rupees is ${rs * 100} paise; add ${t}0.', '$rs रुपये = ${rs * 100} पैसे; ${t}0 जोड़ो।'),
    ],
    proof: MoneyVisual(tags: [('₹$rs.$t = ₹$rs.${t}0', rs * 100 + t * 10)]),
  );
}

Question genM4(Random r, int i) {
  if (i.isEven) {
    final pay = _pick(r, [50, 100, 200]);
    final cost = (pay ~/ 3 + r.nextInt(pay ~/ 2)) * 100 + _pick<int>(r, [25, 50, 75, 90]);
    return typed(
      tr('Pay ${rupees(pay * 100)} for ${rupees(cost, always2: true)}. Change?',
          '${rupees(cost, always2: true)} के लिए ${rupees(pay * 100)} दिए। कितना वापस?'),
      Fraction.paise(pay * 100 - cost),
      forms: {NumForm.decimal, NumForm.whole},
      prefix: '₹',
      visual: MoneyVisual(tags: [(tr('Bill', 'बिल'), cost)], tray: [pay * 100]),
      hints: [
        tr('Count up to the next rupee first.', 'पहले अगले रुपये तक गिनो।'),
        tr('Then count up to ${rupees(pay * 100)}.', 'फिर ${rupees(pay * 100)} तक गिनो।'),
      ],
    );
  }
  final a = (5 + r.nextInt(30)) * 100 + _pick<int>(r, [25, 50, 75]);
  final b = (2 + r.nextInt(20)) * 100 + _pick<int>(r, [25, 50, 75]);
  return typed(
    tr('A pen costs ${rupees(a, always2: true)} and a book ${rupees(b, always2: true)}. Total?',
        'पेन ${rupees(a, always2: true)} का और किताब ${rupees(b, always2: true)} की। कुल?'),
    Fraction.paise(a + b),
    forms: {NumForm.decimal, NumForm.whole},
    prefix: '₹',
    visual: MoneyVisual(tags: [(tr('Pen', 'पेन'), a), (tr('Book', 'किताब'), b)]),
    hints: [
      tr('Add the paise first. 100 paise make ₹1.', 'पहले पैसे जोड़ो। 100 पैसे = ₹1।'),
      tr('Then add the rupees.', 'फिर रुपये जोड़ो।'),
    ],
  );
}

Question genM5(Random r, int i) {
  final price = _pick(r, [100, 150, 200, 250, 300, 400, 500, 800]);
  final p = _pick(r, [10, 20, 25, 50]);
  final off = price * p ~/ 100;
  if (i.isEven) {
    return typed(
      tr('$p% off a ₹$price toy. New price?', '₹$price के खिलौने पर $p% छूट। नई कीमत?'),
      _f(price - off),
      prefix: '₹',
      mc: {if (price - p != price - off) _f(price - p): 'MC9'},
      visual: MoneyVisual(tags: [('$p% off', price * 100)]),
      hints: [
        tr('$p% of ₹$price: find the amount off first.', '₹$price का $p%: पहले छूट निकालो।'),
        tr('The discount is ₹$off. Take it away.', 'छूट ₹$off है। उसे घटाओ।'),
      ],
      proof: GridVisual([p], labels: [tr('$p% of ₹$price = ₹$off', '₹$price का $p% = ₹$off')]),
    );
  }
  return typed(
    tr('How many rupees off is $p% of ₹$price?', '₹$price का $p% कितने रुपये की छूट है?'),
    _f(off),
    prefix: '₹',
    mc: {if (p != off) _f(p): 'MC9'},
    hints: [
      tr('10% of ₹$price is ₹${price ~/ 10}.', '₹$price का 10% = ₹${price ~/ 10}।'),
      tr('$p% is ${p / 10 == p ~/ 10 ? p ~/ 10 : p / 10} lots of 10%.', '$p% = 10% के ${p / 10 == p ~/ 10 ? p ~/ 10 : p / 10} गुना।'),
    ],
  );
}

Question genM6(Random r, int i) {
  final start = _pick(r, [100, 200, 400, 500, 1000]);
  final p = _pick(r, [5, 10]);
  final grow = start * p ~/ 100;
  return typed(
    tr('₹$start in a piggy bank grows $p% in a year. How much now?',
        'गुल्लक में ₹$start एक साल में $p% बढ़ते हैं। अब कितने?'),
    _f(start + grow),
    prefix: '₹',
    mc: {if (p != grow) _f(start + p): 'MC9'},
    hints: [
      tr('$p% of ₹$start is ₹$grow.', '₹$start का $p% = ₹$grow।'),
      tr('Add it on: ₹$start + ₹$grow.', 'जोड़ो: ₹$start + ₹$grow।'),
    ],
  );
}

// ------------------------------------------------------------ Fractions

Question genF1(Random r, int i) {
  if (i.isEven) {
    final k = _pick(r, [2, 3, 4, 5, 6, 8]);
    return Question(
      prompt: tr('Cut the bar into $k equal pieces. Shade 1 piece.',
          'पट्टी को $k बराबर टुकड़ों में काटो। 1 टुकड़ा रंगो।'),
      kind: QKind.shadeBar,
      barCuts: const [0],
      barTargets: [_f(1, k)],
      hints: [
        tr('Use + to cut more pieces.', 'और टुकड़ों के लिए + दबाओ।'),
        tr('Stop at $k pieces, then tap one.', '$k टुकड़ों पर रुको, फिर एक दबाओ।'),
      ],
    );
  }
  final k = _pick(r, [3, 4, 5]);
  final good = r.nextInt(3);
  final labels = ['A', 'B', 'C'];
  final names = {3: tr('thirds', 'तिहाई'), 4: tr('quarters', 'चौथाई'), 5: tr('fifths', 'पाँचवें')};
  return choice(
    r,
    tr('Which bar is cut into ${names[k]}?', 'कौन-सी पट्टी ${names[k]} में कटी है?'),
    labels[good],
    [for (var j = 0; j < 3; j++) if (j != good) (labels[j], 'MC12')],
    keepOrder: true,
    visual: BarsVisual(
      [for (var j = 0; j < 3; j++) (Fraction.zero, j == good ? k : (j == (good + 1) % 3 ? k : k + 1))],
      labels: labels,
      unequal: {(good + 1) % 3},
    ),
    hints: [
      tr('Count the pieces in each bar.', 'हर पट्टी के टुकड़े गिनो।'),
      tr('Are all the pieces the same size?', 'क्या सारे टुकड़े एक जितने हैं?'),
    ],
  );
}

Question genF2(Random r, int i) {
  final d = _pick(r, [3, 4, 5, 6, 8, 10]);
  final n = 1 + r.nextInt(d - 1);
  switch (i % 4) {
    case 0:
      return Question(
        prompt: tr('Shade $n/$d of the bar.', 'पट्टी का $n/$d रंगो।'),
        kind: QKind.shadeBar,
        barCuts: const [0],
        barTargets: [_f(n, d)],
        hints: [
          tr('The denominator, $d, says how many equal pieces to cut.', 'हर $d बताता है कितने बराबर टुकड़े काटने हैं।'),
          tr('The numerator, $n, says how many pieces to shade.', 'अंश $n बताता है कितने टुकड़े रंगने हैं।'),
        ],
      );
    case 1:
      return choice(
        r,
        tr('What fraction is shaded?', 'कितना भाग रंगा है?'),
        '$n/$d',
        [('$d/$n', null), ('$n/${d - n}', null), if (d - n != n) ('${d - n}/$d', null)],
        visual: BarsVisual([(Fraction(n, d), d)]),
        hints: [
          tr('Count all the equal pieces: that is the denominator.', 'सारे बराबर टुकड़े गिनो: वही हर है।'),
          tr('Shaded pieces go on top (numerator), all pieces on the bottom (denominator).', 'रंगे टुकड़े ऊपर (अंश), सारे टुकड़े नीचे (हर)।'),
        ],
      );
    case 2:
      // Same numerator, different denominators: who ate more? (MC13)
      final k = 1 + r.nextInt(3);
      final a = _pick(r, [2, 3, 4, 5].where((x) => x > k).toList());
      final b = a * 2;
      final riyaSmall = r.nextBool();
      final riya = riyaSmall ? b : a, aman = riyaSmall ? a : b;
      final riyaName = tr('Riya', 'रिया'), amanName = tr('Aman', 'अमन');
      return choice(
        r,
        tr('Riya ate $k/$riya of a bar. Aman ate $k/$aman of the same size bar. Who ate more?',
            'रिया ने एक पट्टी का $k/$riya खाया। अमन ने उतनी ही बड़ी पट्टी का $k/$aman। किसने ज़्यादा खाया?'),
        riya < aman ? riyaName : amanName,
        [
          (riya < aman ? amanName : riyaName, 'MC1'),
          (tr('The same: both ate $k', 'बराबर: दोनों ने $k खाए'), 'MC13'),
        ],
        keepOrder: true,
        hints: [
          tr('Both numerators are $k. Look at the denominators.', 'दोनों अंश $k हैं। हर देखो।'),
          tr('Cutting into $b makes smaller pieces than cutting into $a.', '$b में काटने से $a में काटने से छोटे टुकड़े बनते हैं।'),
        ],
        proof: BarsVisual([(_f(k, riya), riya), (_f(k, aman), aman)], labels: ['$k/$riya', '$k/$aman']),
      );
    default:
      if (r.nextBool()) {
        return choice(
          r,
          tr('In $n/$d, which number is the denominator?', '$n/$d में हर कौन-सी संख्या है?'),
          '$d',
          [('$n', null), ('${n + d}', null)],
          visual: BarsVisual([(Fraction(n, d), d)]),
          hints: [
            tr('The denominator is the bottom number.', 'हर नीचे की संख्या है।'),
            tr('It counts the pieces the whole is cut into: $d.', 'यह पूरे के टुकड़े गिनता है: $d।'),
          ],
        );
      }
      return choice(
        r,
        tr('What does the denominator $d in $n/$d tell you?', '$n/$d में हर $d क्या बताता है?'),
        tr('The whole is cut into $d equal pieces', 'पूरा $d बराबर टुकड़ों में कटा है'),
        [
          (tr('You have $d pieces', 'तुम्हारे पास $d टुकड़े हैं'), null),
          (tr('There are $d whole bars', '$d पूरी पट्टियाँ हैं'), null),
        ],
        visual: BarsVisual([(Fraction(n, d), d)]),
        hints: [
          tr('The pieces you have is the top number.', 'तुम्हारे टुकड़े ऊपर की संख्या है।'),
          tr('The bottom number is about the whole bar.', 'नीचे की संख्या पूरी पट्टी के बारे में है।'),
        ],
      );
  }
}

Question genF3(Random r, int i) {
  final sets = [
    ([_f(1, 2), _f(1, 4)], _f(1, 4), 4),
    ([_f(1, 2), _f(1, 8)], _f(3, 8), 8),
    ([_f(1, 3), _f(1, 3)], _f(1, 3), 3),
    ([_f(1, 2), _f(1, 6)], _f(1, 3), 6),
    ([_f(1, 4), _f(1, 4)], _f(1, 2), 4),
    ([_f(1, 2), _f(1, 4), _f(1, 8)], _f(1, 8), 8),
  ];
  if (i % 3 == 2) {
    return choice(
      r,
      '2/3 + 2/3 = ?',
      '4/3',
      [('1', 'MC3'), ('4/6', 'MC2'), ('2/3', null)],
      visual: BarsVisual([(_f(2, 3), 3), (_f(2, 3), 3)]),
      hints: [
        tr('Put both lots of 2/3 into one bar. Do they fit?', 'दोनों 2/3 एक पट्टी में रखो। समाते हैं?'),
        tr('4 thirds: 3 fill one bar, 1 spills over.', '4 तिहाई: 3 से एक पट्टी भरती है, 1 बाहर।'),
      ],
      proof: BarsVisual([(_f(4, 3), 3)]),
      explain: tr('4/3 is one whole and 1/3 more.', '4/3 = एक पूरा और 1/3 और।'),
    );
  }
  final (parts, missing, cuts) = _pick(r, sets);
  final have = parts.map((p) => p.text).join(' + ');
  return typed(
    tr('Fill the bar: $have + ? = 1', 'पट्टी भरो: $have + ? = 1'),
    missing,
    forms: {NumForm.fraction},
    visual: BarsVisual([(parts.fold(Fraction.zero, (a, b) => a + b), cuts)]),
    hints: [
      tr('How much of the bar is still empty?', 'पट्टी का कितना भाग खाली है?'),
      tr('Count the empty pieces: each is 1/$cuts.', 'खाली टुकड़े गिनो: हर एक 1/$cuts है।'),
    ],
  );
}

Question genF4(Random r, int i) {
  final d = _pick(r, [4, 5, 6, 8, 10]);
  final n = 1 + r.nextInt(d - 1);
  if (i.isEven) {
    return typed(
      tr('$n/$d of the chocolate is eaten. How much is left?', 'चॉकलेट का $n/$d खा लिया। कितना बचा?'),
      _f(d - n, d),
      forms: {NumForm.fraction},
      visual: BarsVisual([(Fraction(n, d), d)]),
      hints: [
        tr('The whole bar is $d/$d.', 'पूरी पट्टी $d/$d है।'),
        tr('$d/$d − $n/$d = ?', '$d/$d − $n/$d = ?'),
      ],
    );
  }
  return Question(
    prompt: tr('$n/$d is eaten. Shade what is left.', '$n/$d खा लिया। जो बचा उसे रंगो।'),
    kind: QKind.shadeBar,
    barCuts: [d],
    barTargets: [_f(d - n, d)],
    hints: [
      tr('There are $d pieces. $n are gone.', '$d टुकड़े हैं। $n गए।'),
      tr('Shade ${d - n} pieces.', '${d - n} टुकड़े रंगो।'),
    ],
  );
}

Question genF5(Random r, int i) {
  final d = _pick(r, [2, 3, 4]);
  final n = d + 1 + r.nextInt(d * 2 - 1);
  final v = _f(n, d);
  switch (i % 3) {
    case 0:
      return Question(
        prompt: tr('Put $n/$d on the line.', 'रेखा पर $n/$d रखो।'),
        kind: QKind.line,
        line: LineSpec(Fraction.zero, _f(3), 3 * d),
        lineTarget: v,
        hints: [
          tr('Each whole is cut into $d.', 'हर पूरा $d भागों में कटा है।'),
          tr('Count $n steps of 1/$d from 0.', '0 से 1/$d के $n कदम गिनो।'),
        ],
      );
    case 1:
      return choice(
        r,
        tr('$n/$d is the same as…', '$n/$d बराबर है…'),
        v.mixed,
        [('${n ~/ d} ${n % d == 0 ? 1 : n % d}/${d + 1}', null), ('$n ${d - 1}/$d', null), ('$d/$n', 'MC3')]
            .where((o) => o.$1 != v.mixed)
            .toList(),
        visual: BarsVisual([(v, d)]),
        hints: [
          tr('$d/$d makes one whole bar.', '$d/$d से एक पूरी पट्टी बनती है।'),
          tr('How many whole bars, and how many pieces left?', 'कितनी पूरी पट्टियाँ, कितने टुकड़े बचे?'),
        ],
      );
    default:
      return choice(
        r,
        '3/4 + 3/4 = ?',
        '1 2/4',
        [('1', 'MC3'), ('6/8', 'MC2'), ('3/4', null)],
        visual: BarsVisual([(_f(3, 4), 4), (_f(3, 4), 4)]),
        proof: BarsVisual([(_f(6, 4), 4)]),
        hints: [
          tr('6 quarters. How many fit in one bar?', '6 चौथाई। एक पट्टी में कितने आते हैं?'),
          tr('4 quarters fill a bar; 2 spill over.', '4 चौथाई से पट्टी भरती है; 2 बाहर।'),
        ],
      );
  }
}

Question genF6(Random r, int i) {
  if (i.isEven) {
    final n = 1 + r.nextInt(3);
    var a = n + 1 + r.nextInt(5), b = n + 1 + r.nextInt(5);
    if (a == b) b = a + 2;
    final big = a < b ? '$n/$a' : '$n/$b', small = a < b ? '$n/$b' : '$n/$a';
    return choice(
      r,
      tr('Which is bigger: $n/$a or $n/$b?', 'कौन बड़ा है: $n/$a या $n/$b?'),
      big,
      [(small, 'MC1'), (tr('They are equal', 'दोनों बराबर'), 'MC13')],
      keepOrder: true,
      hints: [
        tr('Same numerator: the same number of pieces. Which denominator gives bigger pieces?', 'अंश एक: उतने ही टुकड़े। किस हर से टुकड़े बड़े हैं?'),
        tr('Smaller denominator = fewer cuts = bigger pieces.', 'छोटा हर = कम कट = बड़े टुकड़े।'),
      ],
      proof: BarsVisual([(_f(n, a), a), (_f(n, b), b)], labels: ['$n/$a', '$n/$b']),
    );
  }
  final d = _pick(r, [5, 6, 7, 8, 9]);
  var a = 1 + r.nextInt(d - 1), b = 1 + r.nextInt(d - 1);
  if (a == b) b = a == 1 ? 2 : a - 1;
  return choice(
    r,
    tr('Which is bigger: $a/$d or $b/$d?', 'कौन बड़ा है: $a/$d या $b/$d?'),
    '${max(a, b)}/$d',
    [('${min(a, b)}/$d', null), (tr('They are equal', 'दोनों बराबर'), null)],
    keepOrder: true,
    hints: [
      tr('Same denominator, so the same piece size. Just count the pieces.', 'हर एक, यानी टुकड़े एक जितने। बस गिनो।'),
      tr('The bigger numerator has more pieces of the same size.', 'बड़े अंश में एक जैसे ज़्यादा टुकड़े हैं।'),
    ],
  );
}

Question genF7(Random r, int i) {
  final d = _pick(r, [2, 3, 4, 5]);
  final n = 1 + r.nextInt(d - 1);
  final k = _pick(r, [2, 3]);
  if (i.isEven) {
    return typed(
      '${n * k}/${d * k} = ?/$d',
      _f(n),
      visual: BarsVisual([(_f(n, d), d * k), (_f(n, d), d)]),
      hints: [
        tr('Both bars show the same amount.', 'दोनों पट्टियाँ एक ही मात्रा दिखाती हैं।'),
        tr('Every $k small pieces join into 1 big piece.', 'हर $k छोटे टुकड़े मिलकर 1 बड़ा बनाते हैं।'),
      ],
    );
  }
  return choice(
    r,
    tr('Which is the same amount as $n/$d?', '$n/$d के बराबर कौन है?'),
    '${n * k}/${d * k}',
    [('${n * k}/$d', null), ('$n/${d * k}', 'MC1'), ('${n + k}/${d + k}', 'MC2')],
    hints: [
      tr('Cut every piece into $k. What happens to the numerator and the denominator?', 'हर टुकड़े को $k में काटो। अंश और हर का क्या होता है?'),
      tr('Both get multiplied by $k: $k times as many pieces, each $k times smaller.', 'दोनों $k से गुणा होते हैं: $k गुना टुकड़े, हर एक $k गुना छोटा।'),
    ],
  );
}

const _unlikePairs = [(2, 3), (3, 4), (2, 5), (4, 6), (3, 6), (2, 4), (4, 8), (3, 5)];

Question genF8(Random r, int i) {
  final (a, b) = _pick(r, _unlikePairs);
  if (i.isEven) {
    return Question(
      prompt: tr('Make 1/$a and 1/$b into the same piece size. Re-cut both bars.',
          '1/$a और 1/$b को एक जैसे टुकड़ों में बदलो। दोनों पट्टियाँ फिर से काटो।'),
      kind: QKind.recut,
      barCuts: [a, b],
      barStart: [_f(1, a), _f(1, b)],
      canSplit: true,
      hints: [
        tr('Split the pieces of each bar until the lines meet.', 'हर पट्टी के टुकड़े तब तक काटो जब तक रेखाएँ मिल न जाएँ।'),
        tr('Both bars need ${lcm(a, b)} pieces: a common denominator.', 'दोनों पट्टियों में ${lcm(a, b)} टुकड़े चाहिए: एक साझा हर।'),
      ],
      explain: tr('${lcm(a, b)} is the first number both denominators $a and $b reach, like the frogs! It is the common denominator.',
          '${lcm(a, b)} पहली संख्या है जहाँ दोनों हर $a और $b पहुँचते हैं, मेंढकों जैसा! यही साझा हर है।'),
    );
  }
  final m = lcm(a, b);
  return choice(
    r,
    tr('Smallest common denominator (piece size) for 1/$a and 1/$b?', '1/$a और 1/$b का सबसे छोटा साझा हर (टुकड़े का आकार)?'),
    '1/$m',
    [('1/${a + b}', 'MC2'), if (a * b != m) ('1/${a * b}', null), ('1/${max(a, b)}', null)],
    hints: [
      tr('Re-cut ${a}ths and ${b}ths until the lines meet.', '$a और $b भागों को फिर काटो जब तक रेखाएँ मिलें।'),
      tr('It is a shared stone for a $a-frog and a $b-frog.', 'यह $a और $b वाले मेंढकों का साझा पत्थर है।'),
    ],
  );
}

Question genF9(Random r, int i) {
  final (a, b) = _pick(r, _unlikePairs.where((p) => p.$1 != p.$2).toList());
  final sum = _f(1, a) + _f(1, b);
  final naive = _f(2, a + b);
  final work = '1/$a + 1/$b = 2/${a + b}';
  final fix = typed(
    '1/$a + 1/$b = ?',
    sum,
    forms: {NumForm.fraction},
    mc: {naive: 'MC2'},
    hints: [
      tr('Different denominators: different piece sizes. Cut both into ${lcm(a, b)}ths first.', 'अलग हर: अलग आकार के टुकड़े। पहले दोनों को ${lcm(a, b)} भागों में काटो।'),
      '1/$a = ${lcm(a, b) ~/ a}/${lcm(a, b)}, 1/$b = ${lcm(a, b) ~/ b}/${lcm(a, b)}',
    ],
    proof: BarsVisual([(_f(1, a), a), (naive, a + b)], labels: ['1/$a', '2/${a + b}']),
    explain: '1/$a + 1/$b = ${lcm(a, b) ~/ a}/${lcm(a, b)} + ${lcm(a, b) ~/ b}/${lcm(a, b)} = ${sum.text}',
  );
  if (i % 3 == 1) {
    return spot(work, fix, mc: 'MC2', proof: BarsVisual([(_f(1, a), a), (naive, a + b)], labels: ['1/$a', '2/${a + b}']));
  }
  if (i % 3 == 2 && a < b) {
    return typed(
      '1/$a − 1/$b = ?',
      _f(1, a) - _f(1, b),
      forms: {NumForm.fraction},
      hints: [
        tr('Same denominator first: ${lcm(a, b)}ths.', 'पहले एक हर: ${lcm(a, b)} भाग।'),
        '${lcm(a, b) ~/ a}/${lcm(a, b)} − ${lcm(a, b) ~/ b}/${lcm(a, b)}',
      ],
    );
  }
  return fix;
}

Question genF10(Random r, int i) {
  final d = _pick(r, [2, 3, 4, 5]);
  final total = d * (2 + r.nextInt(9));
  final n = i.isEven ? 1 : 1 + r.nextInt(d - 1);
  final ans = total ~/ d * n;
  if (i % 3 == 0) {
    return Question(
      prompt: tr('Find $n/$d of $total marbles.', '$total कंचों का $n/$d निकालो।'),
      kind: QKind.counters,
      counters: total,
      counterTarget: ans,
      hints: [
        tr('Split them into $d equal groups.', 'उन्हें $d बराबर समूहों में बाँटो।'),
        tr('Take $n group${n > 1 ? 's' : ''}.', '$n समूह लो।'),
      ],
    );
  }
  return typed(
    tr('$n/$d of $total = ?', '$total का $n/$d = ?'),
    _f(ans),
    mc: {_f(n, d): 'MC11'},
    visual: CountersVisual(total),
    hints: [
      tr('$total ÷ $d = ${total ~/ d} in each group.', '$total ÷ $d = हर समूह में ${total ~/ d}।'),
      tr('$n group${n > 1 ? 's' : ''} of ${total ~/ d}.', '${total ~/ d} के $n समूह।'),
    ],
    proof: CountersVisual(total, groups: d, taken: n),
  );
}

// ------------------------------------------------------------- Decimals

Question genD1(Random r, int i) {
  final t = 1 + r.nextInt(9);
  switch (i % 3) {
    case 0:
      return Question(
        prompt: tr('Show 0.$t on the bar.', 'पट्टी पर 0.$t दिखाओ।'),
        kind: QKind.shadeBar,
        barCuts: const [10],
        barTargets: [Fraction.decimal(t, 1)],
        readout: NumForm.decimal,
        hints: [
          tr('The bar is cut into 10. Each piece is 0.1.', 'पट्टी 10 में कटी है। हर टुकड़ा 0.1 है।'),
          tr('Shade $t pieces.', '$t टुकड़े रंगो।'),
        ],
      );
    case 1:
      return choice(
        r,
        tr('What decimal is shaded?', 'कौन-सा दशमलव रंगा है?'),
        '0.$t',
        [('$t.0', null), ('0.0$t', null), ('0.${10 - t}', null)],
        visual: BarsVisual([(Fraction.decimal(t, 1), 10)]),
        hints: [
          tr('How many tenths are shaded?', 'कितने दसवें रंगे हैं?'),
          tr('$t tenths is written 0.$t.', '$t दसवें = 0.$t।'),
        ],
      );
    default:
      return Question(
        prompt: tr('Put 0.$t on the line.', 'रेखा पर 0.$t रखो।'),
        kind: QKind.line,
        line: const LineSpec(Fraction.zero, Fraction.one, 10, labels: NumForm.decimal),
        lineTarget: Fraction.decimal(t, 1),
        readout: NumForm.decimal,
        hints: [
          tr('0 to 1 is cut into 10 steps.', '0 से 1 तक 10 कदम।'),
          tr('Count $t steps.', '$t कदम गिनो।'),
        ],
      );
  }
}

Question genD2(Random r, int i) {
  final w = 1 + r.nextInt(4);
  final t = 1 + r.nextInt(9);
  if (i.isEven) {
    return Question(
      prompt: tr('Put $w.$t on the line. Tap between two numbers to zoom in.',
          'रेखा पर $w.$t रखो। ज़ूम करने के लिए दो संख्याओं के बीच दबाओ।'),
      kind: QKind.line,
      line: LineSpec(Fraction.zero, _f(5), 5, zoom: true, labels: NumForm.decimal),
      lineTarget: Fraction.decimal(w * 10 + t, 1),
      readout: NumForm.decimal,
      hints: [
        tr('$w.$t is between $w and ${w + 1}. Zoom in there.', '$w.$t, $w और ${w + 1} के बीच है। वहाँ ज़ूम करो।'),
        tr('Then count $t tenths past $w.', 'फिर $w के बाद $t दसवें गिनो।'),
      ],
    );
  }
  final h = 10 + r.nextInt(80);
  return choice(
    r,
    tr('Where is $w.$h: near $w or near $h?', '$w.$h कहाँ है: $w के पास या $h के पास?'),
    tr('Near $w', '$w के पास'),
    [(tr('Near $h', '$h के पास'), 'MC5'), (tr('Halfway between', 'दोनों के बीच में'), null)],
    keepOrder: true,
    proof: LineVisual(_f(w), _f(w + 1), 10, [(Fraction.decimal(w * 100 + h, 2), '$w.$h')]),
    hints: [
      tr('$w.$h is $w wholes and a part of one more.', '$w.$h = $w पूरे और एक का कुछ भाग।'),
      tr('It is less than ${w + 1}.', 'यह ${w + 1} से कम है।'),
    ],
  );
}

Question genD3(Random r, int i) {
  final h = 5 + r.nextInt(90);
  final hs = h.toString().padLeft(2, '0');
  switch (i % 3) {
    case 0:
      return Question(
        prompt: tr('Shade 0.$hs on the grid.', 'ग्रिड पर 0.$hs रंगो।'),
        kind: QKind.shadeGrid,
        gridTarget: h,
        readout: NumForm.decimal,
        hints: [
          tr('Each column is 0.1, each square 0.01.', 'हर स्तंभ 0.1, हर खाना 0.01।'),
          tr('${h ~/ 10} columns and ${h % 10} squares.', '${h ~/ 10} स्तंभ और ${h % 10} खाने।'),
        ],
      );
    case 1:
      final d = 1 + r.nextInt(9);
      return choice(
        r,
        tr('Which is 7 whole columns of the grid?', 'ग्रिड के 7 पूरे स्तंभ कौन है?').replaceAll('7', '$d'),
        '0.$d',
        [('0.0$d', 'MC4'), ('$d.0', null)],
        proof: GridVisual([d * 10, d], labels: ['0.$d', '0.0$d']),
        hints: [
          tr('A column is a tenth.', 'एक स्तंभ एक दसवाँ है।'),
          tr('0.0$d is only $d squares.', '0.0$d सिर्फ़ $d खाने हैं।'),
        ],
      );
    default:
      return typed(
        tr('How many hundredths are in 0.$hs?', '0.$hs में कितने सौवें हैं?'),
        _f(h),
        visual: GridVisual([h]),
        hints: [
          tr('Count the shaded squares.', 'रंगे खाने गिनो।'),
          tr('Each column has 10.', 'हर स्तंभ में 10।'),
        ],
      );
  }
}

Question genD4(Random r, int i) {
  final th = _pick(r, [125, 250, 375, 625, 875, 305, 512]);
  final ts = th.toString().padLeft(3, '0');
  if (i.isEven) {
    return Question(
      prompt: tr('Put 0.$ts on the line. Zoom in twice.', 'रेखा पर 0.$ts रखो। दो बार ज़ूम करो।'),
      kind: QKind.line,
      line: const LineSpec(Fraction.zero, Fraction.one, 10, zoom: true, labels: NumForm.decimal),
      lineTarget: Fraction.decimal(th, 3),
      readout: NumForm.decimal,
      hints: [
        tr('First zoom between 0.${ts[0]} and the next tenth.', 'पहले 0.${ts[0]} और अगले दसवें के बीच ज़ूम करो।'),
        tr('Then zoom between 0.${ts.substring(0, 2)} and the next hundredth.', 'फिर 0.${ts.substring(0, 2)} और अगले सौवें के बीच।'),
      ],
    );
  }
  final a = Fraction.decimal(th, 3);
  final b = Fraction.decimal(th ~/ 10 + 1, 2);
  return choice(
    r,
    tr('Which is bigger: 0.$ts or ${b.decimal()}?', 'कौन बड़ा है: 0.$ts या ${b.decimal()}?'),
    b.decimal()!,
    [('0.$ts', 'MC4'), (tr('They are equal', 'दोनों बराबर'), null)],
    keepOrder: true,
    proof: LineVisual(Fraction.decimal(th ~/ 10, 2), Fraction.decimal(th ~/ 10 + 1, 2), 10, [(a, '0.$ts'), (b, b.decimal()!)]),
    hints: [
      tr('Compare tenths first, then hundredths.', 'पहले दसवें मिलाओ, फिर सौवें।'),
      tr('Write both with 3 digits: ${b.decimal()}0.', 'दोनों 3 अंकों में लिखो: ${b.decimal()}0।'),
    ],
  );
}

Question genD5(Random r, int i) {
  final t = 2 + r.nextInt(7);
  final h = (t - 1) * 10 + 1 + r.nextInt(9);
  final hs = h.toString().padLeft(2, '0');
  final big = '0.$t', small = '0.$hs';
  if (i % 3 == 2) {
    return choice(
      r,
      tr('Put in order, smallest first.', 'छोटे से बड़े क्रम में लगाओ।'),
      '$small, $big, 0.${t}5',
      [('$big, 0.${t}5, $small', 'MC4'), ('0.${t}5, $small, $big', null)],
      proof: GridVisual([h, t * 10, t * 10 + 5], labels: [small, big, '0.${t}5']),
      hints: [
        tr('Shade each on a grid in your head: how many squares?', 'हर एक को ग्रिड पर सोचो: कितने खाने?'),
        tr('$big is ${t * 10} squares.', '$big = ${t * 10} खाने।'),
      ],
    );
  }
  return choice(
    r,
    tr('Which is bigger: $big or $small?', 'कौन बड़ा है: $big या $small?'),
    big,
    [(small, 'MC4'), (tr('They are equal', 'दोनों बराबर'), null)],
    keepOrder: true,
    proof: GridVisual([t * 10, h], labels: [big, small]),
    hints: [
      tr('Write $big as hundredths.', '$big को सौवें में लिखो।'),
      tr('$big = 0.${t}0 = ${t * 10} squares.', '$big = 0.${t}0 = ${t * 10} खाने।'),
    ],
  );
}

Question genD6(Random r, int i) {
  final a = 3 + r.nextInt(7), b = 11 - a + r.nextInt(a - 1).clamp(0, 8);
  final bb = b.clamp(2, 9);
  final sum = Fraction.decimal(a + bb, 1);
  final naive = Fraction.decimal(a + bb, 2);
  final fix = typed(
    '0.$a + 0.$bb = ?',
    sum,
    forms: {NumForm.decimal, NumForm.whole},
    mc: {if (a + bb >= 10) naive: 'MC6'},
    visual: GridVisual([a * 10, bb * 10]),
    hints: [
      tr('$a tenths + $bb tenths = ${a + bb} tenths.', '$a दसवें + $bb दसवें = ${a + bb} दसवें।'),
      tr('10 tenths make 1 whole.', '10 दसवें = 1 पूरा।'),
    ],
    proof: GridVisual([100, (a + bb - 10) * 10], labels: ['1', '0.${a + bb - 10}']),
  );
  if (i % 3 == 1 && a + bb >= 10) {
    return spot('0.$a + 0.$bb = ${naive.decimal()}', fix, mc: 'MC6');
  }
  if (i % 3 == 2) {
    final x = 11 + r.nextInt(8), y = 3 + r.nextInt(6);
    return typed(
      '${Fraction.decimal(x, 1).decimal()} − 0.$y = ?',
      Fraction.decimal(x - y, 1),
      forms: {NumForm.decimal, NumForm.whole},
      hints: [
        tr('Change 1 whole into 10 tenths.', '1 पूरे को 10 दसवें में बदलो।'),
        tr('$x tenths − $y tenths.', '$x दसवें − $y दसवें।'),
      ],
    );
  }
  return fix;
}

Question genD7(Random r, int i) {
  final n = 11 + r.nextInt(88);
  final v = Fraction.decimal(n, 1); // e.g. 3.6
  final s = v.decimal()!;
  if (i.isEven) {
    return typed(
      '$s × 10 = ?',
      _f(n),
      forms: {NumForm.whole, NumForm.decimal},
      mc: {v: 'MC7'},
      visual: PlaceVisual([s]),
      hints: [
        tr('×10 makes every digit worth 10 times more.', '×10 से हर अंक 10 गुना हो जाता है।'),
        tr('Move each digit one place to the left.', 'हर अंक को एक स्थान बाएँ खिसकाओ।'),
      ],
      proof: PlaceVisual([s, '$n'], labels: [s, '$s × 10']),
    );
  }
  return typed(
    '$n ÷ 10 = ?',
    v,
    forms: {NumForm.decimal},
    mc: {_f(n * 10): 'MC7'},
    visual: PlaceVisual(['$n']),
    hints: [
      tr('÷10 moves each digit one place to the right.', '÷10 हर अंक को एक स्थान दाएँ खिसकाता है।'),
      tr('The ones digit becomes tenths.', 'इकाई का अंक दसवाँ बन जाता है।'),
    ],
    proof: PlaceVisual(['$n', s], labels: ['$n', '$n ÷ 10']),
  );
}

Question genD8(Random r, int i) {
  final w = 1 + r.nextInt(8);
  final h = 11 + r.nextInt(88);
  if (h % 10 == 0) return genD8(r, i);
  final v = Fraction.decimal(w * 100 + h, 2);
  final down = Fraction.decimal(w * 10 + h ~/ 10, 1);
  final up = Fraction.decimal(w * 10 + h ~/ 10 + 1, 1);
  final near = h % 10 >= 5 ? up : down;
  if (i.isEven) {
    return choice(
      r,
      tr('Round ${v.decimal()} to the nearest tenth.', '${v.decimal()} को निकटतम दसवें तक लाओ।'),
      near.decimal()!,
      [((near == up ? down : up).decimal()!, null), ('${h % 10 >= 5 ? w + 1 : w}', null), (v.decimal()!.substring(0, v.decimal()!.length - 1), null)]
          .where((o) => o.$1 != near.decimal())
          .toSet()
          .toList(),
      visual: LineVisual(down, up, 10, [(v, v.decimal()!)]),
      hints: [
        tr('It sits between ${down.decimal()} and ${up.decimal()}.', 'यह ${down.decimal()} और ${up.decimal()} के बीच है।'),
        tr('Look at the hundredths: ${h % 10}. 5 or more rounds up.', 'सौवाँ अंक देखो: ${h % 10}। 5 या ज़्यादा हो तो ऊपर।'),
      ],
    );
  }
  final t = 1 + r.nextInt(9);
  return typed(
    tr('Round $w.$t to the nearest whole number.', '$w.$t को निकटतम पूर्ण संख्या तक लाओ।'),
    _f(t >= 5 ? w + 1 : w),
    visual: LineVisual(_f(w), _f(w + 1), 10, [(Fraction.decimal(w * 10 + t, 1), '$w.$t')]),
    hints: [
      tr('Is it nearer $w or ${w + 1}?', 'यह $w के पास है या ${w + 1} के?'),
      tr('5 tenths or more rounds up.', '5 दसवें या ज़्यादा हो तो ऊपर।'),
    ],
  );
}

// -------------------------------------------------------------- Percent

Question genP1(Random r, int i) {
  final p = 5 + r.nextInt(90);
  if (i.isEven) {
    return Question(
      prompt: tr('Shade $p% of the grid.', 'ग्रिड का $p% रंगो।'),
      kind: QKind.shadeGrid,
      gridTarget: p,
      readout: NumForm.percent,
      hints: [
        tr('Per cent means out of 100. The grid has 100 squares.', 'प्रतिशत यानी 100 में से। ग्रिड में 100 खाने हैं।'),
        tr('Shade $p squares.', '$p खाने रंगो।'),
      ],
    );
  }
  return choice(
    r,
    tr('What percent of the grid is shaded?', 'ग्रिड का कितना प्रतिशत रंगा है?'),
    '$p%',
    [('${100 - p}%', null), ('${p ~/ 10}%', null), ('${p + 10 > 99 ? p - 10 : p + 10}%', null)],
    visual: GridVisual([p]),
    hints: [
      tr('Count full columns of 10, then single squares.', 'पहले 10 के स्तंभ गिनो, फिर अकेले खाने।'),
      tr('${p ~/ 10} columns and ${p % 10} squares.', '${p ~/ 10} स्तंभ और ${p % 10} खाने।'),
    ],
  );
}

Question genP2(Random r, int i) {
  final p = _pick(r, [100, 50, 25, 10, 1]);
  switch (i % 3) {
    case 0:
      if (p == 1 || p == 10) {
        return Question(
          prompt: tr('Shade $p% of the grid.', 'ग्रिड का $p% रंगो।'),
          kind: QKind.shadeGrid,
          gridTarget: p,
          readout: NumForm.percent,
          hints: [
            tr('$p% is $p square${p > 1 ? 's' : ''} of 100.', '$p% = 100 में से $p खाने।'),
            tr(p == 10 ? 'That is one full column.' : 'Just one square.', p == 10 ? 'यानी एक पूरा स्तंभ।' : 'बस एक खाना।'),
          ],
        );
      }
      return Question(
        prompt: tr('Shade $p% of the bar.', 'पट्टी का $p% रंगो।'),
        kind: QKind.shadeBar,
        barCuts: const [4],
        barTargets: [Fraction.percent(p)],
        readout: NumForm.percent,
        hints: [
          tr('The whole bar is 100%.', 'पूरी पट्टी 100% है।'),
          tr(p == 25 ? '25% is one of 4 equal pieces.' : '$p% is ${p ~/ 25} of the 4 pieces.',
              p == 25 ? '25% = 4 बराबर टुकड़ों में से एक।' : '$p% = 4 में से ${p ~/ 25} टुकड़े।'),
        ],
      );
    case 1:
      final q = _pick(r, [25, 50, 75]);
      return Question(
        prompt: tr('Mark $q% on the line.', 'रेखा पर $q% लगाओ।'),
        kind: QKind.line,
        line: const LineSpec(Fraction.zero, Fraction.one, 4, labels: NumForm.percent),
        lineTarget: Fraction.percent(q),
        readout: NumForm.percent,
        hints: [
          tr('The line goes from 0% to 100%.', 'रेखा 0% से 100% तक है।'),
          tr('Each step is 25%.', 'हर कदम 25% है।'),
        ],
      );
    default:
      final total = _pick(r, [200, 400, 60, 80, 1000]);
      return choice(
        r,
        tr('50% of $total = ?', '$total का 50% = ?'),
        '${total ~/ 2}',
        [('50', 'MC9'), ('${total ~/ 4}', null), ('${total * 2}', null)],
        hints: [
          tr('50% is half.', '50% यानी आधा।'),
          tr('Half of $total.', '$total का आधा।'),
        ],
      );
  }
}

Question genP3(Random r, int i) {
  final p = 5 * (3 + r.nextInt(16)); // 15..95
  if (i.isEven) {
    return Question(
      prompt: tr('Build $p% from landmarks (50%, 25%, 10%, 5%).', 'निशानों से $p% बनाओ (50%, 25%, 10%, 5%)।'),
      kind: QKind.shadeGrid,
      gridTarget: p,
      readout: NumForm.percent,
      hints: [
        tr('Use the "10 at a time" button for columns.', 'स्तंभों के लिए "10 एक साथ" बटन लो।'),
        tr('$p% = ${p ~/ 10} tens and ${p % 10}.', '$p% = ${p ~/ 10} दहाई और ${p % 10}।'),
      ],
    );
  }
  final tens = p ~/ 10, five = p % 10 == 5;
  final right = [for (var k = 0; k < tens; k++) '10%', if (five) '5%'].join(' + ');
  return choice(
    r,
    tr('Which makes $p%?', '$p% कौन बनाता है?'),
    right,
    [
      ('${tens * 10}% + 10%${five ? ' + 5%' : ''}', null),
      ([for (var k = 0; k < tens; k++) '5%', if (five) '10%'].join(' + '), null),
    ],
    hints: [
      tr('Add them up to check.', 'जोड़कर जाँचो।'),
      tr('$p = ${tens * 10}${five ? ' + 5' : ''}.', '$p = ${tens * 10}${five ? ' + 5' : ''}।'),
    ],
  );
}

Question genP4(Random r, int i) {
  final (p, d) = _pick(r, [(25, 4), (50, 2), (10, 10), (20, 5), (75, 4)]);
  final total = d * (2 + r.nextInt(7));
  final ans = total * p ~/ 100;
  if (i % 3 == 0) {
    return Question(
      prompt: tr('Find $p% of $total marbles.', '$total कंचों का $p% निकालो।'),
      kind: QKind.counters,
      counters: total,
      counterTarget: ans,
      hints: [
        tr('$p% is ${p == 75 ? 3 : 1} of $d equal groups.', '$p% = $d बराबर समूहों में से ${p == 75 ? 3 : 1}।'),
        tr('Make $d groups.', '$d समूह बनाओ।'),
      ],
    );
  }
  if (i % 3 == 1) {
    return choice(
      r,
      tr('Is 50% of a small cake the same as 50% of a big cake?', 'क्या छोटे केक का 50% बड़े केक के 50% जितना है?'),
      tr('No, it depends on the whole', 'नहीं, यह पूरे पर निर्भर है'),
      [(tr('Yes, 50% is always the same', 'हाँ, 50% हमेशा एक-सा है'), 'MC9')],
      keepOrder: true,
      proof: BarsVisual([(_f(1, 2), 2), (_f(1, 4), 4)], labels: ['50%', '25%'], widths: [0.4, 1]),
      hints: [
        tr('Half of a small thing is small.', 'छोटी चीज़ का आधा छोटा होता है।'),
        tr('Picture both cakes.', 'दोनों केक सोचो।'),
      ],
    );
  }
  return typed(
    tr('$p% of $total = ?', '$total का $p% = ?'),
    _f(ans),
    mc: {if (p != ans) _f(p): 'MC9'},
    visual: CountersVisual(total),
    proof: CountersVisual(total, groups: d, taken: p == 75 ? 3 : 1),
    hints: [
      tr('$p% is the same as ${p == 75 ? '3/4' : '1/$d'}.', '$p% = ${p == 75 ? '3/4' : '1/$d'}।'),
      tr('$total ÷ $d = ${total ~/ d}.', '$total ÷ $d = ${total ~/ d}।'),
    ],
  );
}

Question genP5(Random r, int i) {
  final (n, d) = _pick(r, [(18, 20), (40, 50), (3, 4), (7, 10), (9, 25), (1, 5), (12, 20), (45, 50)]);
  final p = n * 100 ~/ d;
  if (i.isEven) {
    return typed(
      tr('$n out of $d = ?%', '$d में से $n = ?%'),
      _f(p),
      suffix: '%',
      mc: {_f(n): 'MC9'},
      proof: GridVisual([p]),
      hints: [
        tr('Make it out of 100: × ${100 ~/ d}.', '100 में से बनाओ: × ${100 ~/ d}।'),
        tr('$n × ${100 ~/ d} = ?', '$n × ${100 ~/ d} = ?'),
      ],
    );
  }
  return typed(
    tr('A battery shows $n of $d bars. What percent is that?', 'बैटरी में $d में से $n बार हैं। कितना प्रतिशत?'),
    _f(p),
    suffix: '%',
    visual: BarsVisual([(_f(n, d), d)]),
    hints: [
      tr('The full battery is 100%.', 'पूरी बैटरी 100% है।'),
      tr('Each bar is ${100 ~/ d}%.', 'हर बार ${100 ~/ d}% है।'),
    ],
  );
}

Question genP6(Random r, int i) {
  final p = _pick(r, [110, 120, 125, 150, 175, 200]);
  if (i.isEven) {
    return Question(
      prompt: tr('Shade $p% (use both grids).', '$p% रंगो (दोनों ग्रिड लो)।'),
      kind: QKind.shadeGrid,
      gridTarget: p,
      grids: 2,
      readout: NumForm.percent,
      hints: [
        tr('100% fills one whole grid.', '100% से एक पूरी ग्रिड भरती है।'),
        tr('Then shade ${p - 100} more on the second.', 'फिर दूसरी पर ${p - 100} और।'),
      ],
    );
  }
  return choice(
    r,
    tr('A bottle is filled to $p%. Is that possible?', 'बोतल $p% भरी है। क्या यह हो सकता है?'),
    tr('Yes: one full bottle and ${p - 100}% of another', 'हाँ: एक पूरी बोतल और दूसरी का ${p - 100}%'),
    [(tr('No, 100% is the most', 'नहीं, 100% ही सबसे ज़्यादा है'), 'MC10')],
    keepOrder: true,
    proof: BarsVisual([(Fraction.percent(p), 4)]),
    hints: [
      tr('100% is one whole. Can you have more than one whole?', '100% एक पूरा है। क्या एक से ज़्यादा हो सकता है?'),
      tr('Think of 2 bottles.', '2 बोतलें सोचो।'),
    ],
  );
}

// -------------------------------------------------------------- Connect

Question genC1(Random r, int i) {
  final kids = _pick(r, [2, 3, 4, 5]);
  final bars = 1 + r.nextInt(kids - 1 < 1 ? 1 : kids - 1);
  if (i.isEven) {
    return choice(
      r,
      tr('Share $bars bar${bars > 1 ? 's' : ''} equally among $kids children. Each gets?',
          '$bars पट्टी $kids बच्चों में बराबर बाँटो। हर एक को?'),
      '$bars/$kids',
      [('$kids/$bars', null), ('1/$kids', null), ('$bars', null)],
      visual: BarsVisual([for (var k = 0; k < bars; k++) (Fraction.one, kids)]),
      hints: [
        tr('Cut every bar into $kids pieces.', 'हर पट्टी को $kids टुकड़ों में काटो।'),
        tr('Each child takes 1 piece from each bar.', 'हर बच्चा हर पट्टी से 1 टुकड़ा लेता है।'),
      ],
    );
  }
  return Question(
    prompt: tr('$bars ÷ $kids: shade one child\'s share.', '$bars ÷ $kids: एक बच्चे का हिस्सा रंगो।'),
    kind: QKind.shadeBar,
    barCuts: [kids],
    barTargets: [_f(bars, kids)],
    readoutAll: true,
    hints: [
      tr('$bars ÷ $kids is the same as $bars/$kids.', '$bars ÷ $kids = $bars/$kids।'),
      tr('Shade $bars of the $kids pieces.', '$kids में से $bars टुकड़े रंगो।'),
    ],
  );
}

Question genC2(Random r, int i) {
  final f = _pick(r, [_f(3, 4), _f(1, 4), _f(1, 2), _f(2, 5), _f(3, 5), _f(1, 5), _f(7, 10), _f(3, 20), _f(1, 8)]);
  if (i % 3 == 2) {
    return choice(
      r,
      tr('1/3 as a decimal is…', '1/3 दशमलव में…'),
      tr('0.333… it never ends', '0.333… कभी ख़त्म नहीं होता'),
      [('0.3', null), ('0.13', 'MC5'), ('3.0', null)],
      hints: [
        tr('Try cutting a bar into 10: do the thirds fit?', 'पट्टी को 10 में काटो: क्या तिहाई समाते हैं?'),
        tr('1 ÷ 3 keeps leaving 1 over.', '1 ÷ 3 में हमेशा 1 बचता है।'),
      ],
    );
  }
  return typed(
    tr('${f.text} as a decimal = ?', '${f.text} दशमलव में = ?'),
    f,
    forms: {NumForm.decimal},
    // "3/4 = 3.4": the point read as a separator between two numbers.
    mc: {
      f.d >= 10
              ? Fraction.decimal(f.n * 100 + f.d, 2)
              : Fraction.decimal(f.n * 10 + f.d, 1):
          'MC5',
    },
    visual: GridVisual([(f.times(100)).whole]),
    readout: NumForm.decimal,
    hints: [
      tr('Re-cut into 10 or 100 pieces.', '10 या 100 टुकड़ों में फिर काटो।'),
      tr('${f.text} = ${f.times(100).whole}/100.', '${f.text} = ${f.times(100).whole}/100।'),
    ],
  );
}

Question genC3(Random r, int i) {
  final f = _pick(r, [_f(2, 5), _f(3, 4), _f(1, 4), _f(1, 2), _f(3, 5), _f(1, 10), _f(7, 20), _f(4, 5)]);
  final p = f.times(100).whole;
  switch (i % 3) {
    case 0:
      return typed(
        '${f.text} = ?%',
        _f(p),
        suffix: '%',
        visual: GridVisual([p]),
        hints: [
          tr('Make the bottom 100.', 'नीचे 100 बनाओ।'),
          tr('${f.text} = $p/100.', '${f.text} = $p/100।'),
        ],
      );
    case 1:
      return Question(
        prompt: tr('Shade ${f.text} on the grid. Watch all three names.', 'ग्रिड पर ${f.text} रंगो। तीनों नाम देखो।'),
        kind: QKind.shadeGrid,
        gridTarget: p,
        readoutAll: true,
        hints: [
          tr('${f.text} of 100 squares.', '100 खानों का ${f.text}।'),
          tr('Shade $p squares.', '$p खाने रंगो।'),
        ],
      );
    default:
      return choice(
        r,
        tr('Which is the same amount as ${f.decimal()}?', '${f.decimal()} के बराबर कौन है?'),
        '$p%',
        [('${f.decimal()}%', 'MC5'), ('${p ~/ 10 == 0 ? p * 10 : p ~/ 10}%', null)],
        hints: [
          tr('Write ${f.decimal()} as hundredths.', '${f.decimal()} को सौवें में लिखो।'),
          tr('Hundredths are percent.', 'सौवें ही प्रतिशत हैं।'),
        ],
      );
  }
}

Question genC4(Random r, int i) {
  final sets = [
    (_f(1, 2), _f(45, 100), _f(40, 100)),
    (_f(3, 4), _f(7, 10), _f(72, 100)),
    (_f(1, 4), _f(3, 10), _f(20, 100)),
    (_f(2, 5), _f(35, 100), _f(45, 100)),
  ];
  final (a, b, c) = _pick(r, sets);
  final named = [(a, a.text), (b, b.decimal()!), (c, c.percent()!)];
  final sorted = [...named]..sort((x, y) => x.$1.compareTo(y.$1));
  if (i.isEven) {
    final biggest = sorted.last.$2;
    return choice(
      r,
      tr('Which is the biggest: ${named.map((e) => e.$2).join(', ')}?', 'सबसे बड़ा कौन: ${named.map((e) => e.$2).join(', ')}?'),
      biggest,
      [for (final e in named) if (e.$2 != biggest) (e.$2, e.$2.contains('.') && e.$2.length > 3 ? 'MC4' : null)],
      keepOrder: true,
      proof: GridVisual([for (final e in named) e.$1.times(100).whole], labels: [for (final e in named) e.$2]),
      hints: [
        tr('Write all three as percent.', 'तीनों को प्रतिशत में लिखो।'),
        named.map((e) => '${e.$2} = ${e.$1.percent()}').join(', '),
      ],
    );
  }
  final right = sorted.map((e) => e.$2).join(' < ');
  final byLength = [...named]..sort((x, y) => x.$2.length.compareTo(y.$2.length));
  return choice(
    r,
    tr('Put in order, smallest first.', 'छोटे से बड़े क्रम में लगाओ।'),
    right,
    [
      if (byLength.map((e) => e.$2).join(' < ') != right) (byLength.map((e) => e.$2).join(' < '), 'MC4'),
      (sorted.reversed.map((e) => e.$2).join(' < '), null),
    ],
    proof: GridVisual([for (final e in sorted) e.$1.times(100).whole], labels: [for (final e in sorted) e.$2]),
    hints: [
      tr('Write all three in one form first.', 'पहले तीनों को एक रूप में लिखो।'),
      named.map((e) => '${e.$2} = ${e.$1.percent()}').join(', '),
    ],
  );
}

String yesNo(bool b) => b ? _yes() : _no();
