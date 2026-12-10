import '../l10n/lang.dart';
import '../model/fraction.dart';
import 'level.dart';

/// A unit's opening and closing puzzle: answered as a guess before any
/// teaching, then again after the boss round with an answer and a reason.
class WhyPuzzle {
  final String Function() story;
  final String Function() question;
  final List<String> Function() options;
  final int answer;

  /// Why the answer is right; the wrong reasons are misconceptions.
  final List<String> Function() reasons;
  final int reason;
  final Map<int, String> reasonMc;

  const WhyPuzzle({
    required this.story,
    required this.question,
    required this.options,
    required this.answer,
    required this.reasons,
    required this.reason,
    this.reasonMc = const {},
  });
}

/// "Why · What · How" for a unit, kept as a lesson card the child can open
/// at any time from the map.
class UnitGuide {
  final String Function() why;
  final String Function() what;
  final List<String> Function() how;
  final String Function() example;
  const UnitGuide(this.why, this.what, this.how, this.example);
}

/// A unit is a chapter: Problem (the Why puzzle) → Explore (try the tool on
/// the problem and see what the idea solves) → Practice (the levels) →
/// Lesson (back to the puzzle with a reason, then Why · What · How).
class Chapter {
  final String unit;
  final WhyPuzzle puzzle;

  /// Guided tool steps that solve the puzzle; the assistant talks through
  /// each one.
  final List<Question> Function() explore;

  /// What the explore showed: the problem the idea solves.
  final String Function() solved;
  final UnitGuide guide;

  const Chapter({
    required this.unit,
    required this.puzzle,
    required this.explore,
    required this.solved,
    required this.guide,
  });
}

Fraction _f(int n, [int d = 1]) => Fraction(n, d);

final Map<String, Chapter> chapters = {
  'W': Chapter(
    unit: 'W',
    puzzle: WhyPuzzle(
      story: () => tr('Two frogs jump along stones from 0. One jumps 3 stones at a time, the other 4.',
          'दो मेंढक 0 से पत्थरों पर कूदते हैं। एक 3 पत्थर कूदता है, दूसरा 4।'),
      question: () => tr('Where do they first land on the same stone?', 'वे पहली बार एक ही पत्थर पर कहाँ पहुँचेंगे?'),
      options: () => ['7', '12', '24', tr('Never', 'कभी नहीं')],
      answer: 1,
      reasons: () => [
        tr('12 is the first number in both the 3 and the 4 times tables', '12, 3 और 4 दोनों के पहाड़ों में पहली संख्या है'),
        tr('3 + 4 = 7, so they meet at 7', '3 + 4 = 7, तो वे 7 पर मिलते हैं'),
        tr('3 × 4 is always where two frogs first meet', '3 × 4 पर दो मेंढक हमेशा पहली बार मिलते हैं'),
      ],
      reason: 0,
    ),
    explore: () => [
      Question(
        prompt: tr('Jump both frogs. Tap the first stone where both land.', 'दोनों मेंढक कुदाओ। पहला पत्थर दबाओ जहाँ दोनों पहुँचें।'),
        kind: QKind.stone,
        stoneMax: 24,
        frogs: const [3, 4],
        stoneTarget: 12,
        hints: [
          tr('Tap each frog button to make it jump.', 'हर मेंढक का बटन दबाओ, वह कूदेगा।'),
          tr('Look for a stone with both colours.', 'दोनों रंगों वाला पत्थर ढूँढो।'),
        ],
      ),
    ],
    solved: () => tr('12! Shared jump spots let us match different steps. Soon we will use this to add 1/3 and 1/4.',
        '12! साझा पत्थर अलग-अलग छलाँगों को मिलाते हैं। जल्द ही इससे हम 1/3 और 1/4 जोड़ेंगे।'),
    guide: UnitGuide(
      () => tr('Many problems need two different steps to line up: buses, bells, and later fractions with different piece sizes.',
          'बहुत से सवालों में दो अलग कदमों को मिलाना होता है: बसें, घंटियाँ, और आगे अलग टुकड़ों वाले भिन्न।'),
      () => tr('Multiples are the stones a frog lands on. The first stone two frogs share is the LCM. Factors are the ways to arrange counters in full rectangles.',
          'गुणज वे पत्थर हैं जिन पर मेंढक पहुँचता है। दो मेंढकों का पहला साझा पत्थर LCM है। गुणनखंड गोटियों को पूरे आयत में रखने के तरीक़े हैं।'),
      () => [
        tr('Skip-count each frog: 3, 6, 9, 12… and 4, 8, 12…', 'हर मेंढक के लिए गिनो: 3, 6, 9, 12… और 4, 8, 12…'),
        tr('The first number in both lists is the LCM.', 'दोनों सूचियों में पहली साझा संख्या LCM है।'),
        tr('For factors, try each number of rows. If none are left over, it is a factor.', 'गुणनखंड के लिए हर पंक्ति-संख्या आज़माओ। कुछ न बचे तो वह गुणनखंड है।'),
      ],
      () => tr('LCM of 3 and 4 = 12. Factors of 12: 1, 2, 3, 4, 6, 12.', '3 और 4 का LCM = 12। 12 के गुणनखंड: 1, 2, 3, 4, 6, 12।'),
    ),
  ),
  'F': Chapter(
    unit: 'F',
    puzzle: WhyPuzzle(
      story: () => tr('Riya gets half a pizza. Aman gets a third of the same size pizza.', 'रिया को आधा पिज़्ज़ा मिलता है। अमन को उतने ही बड़े पिज़्ज़ा का एक तिहाई।'),
      question: () => tr('Who gets more?', 'किसे ज़्यादा मिला?'),
      options: () => [tr('Riya (1/2)', 'रिया (1/2)'), tr('Aman (1/3)', 'अमन (1/3)'), tr('The same', 'बराबर')],
      answer: 0,
      reasons: () => [
        tr('Cutting into 2 makes bigger pieces than cutting into 3', '2 में काटने से 3 में काटने से बड़े टुकड़े बनते हैं'),
        tr('3 is bigger than 2, so 1/3 is bigger', '3, 2 से बड़ा है, तो 1/3 बड़ा है'),
        tr('Both got 1 piece, so it is the same', 'दोनों को 1 टुकड़ा मिला, तो बराबर'),
      ],
      reason: 0,
      reasonMc: const {1: 'MC1'},
    ),
    explore: () => [
      Question(
        prompt: tr('Cut the top bar into 2 and shade 1 piece. Cut the bottom bar into 3 and shade 1 piece.',
            'ऊपर की पट्टी 2 में काटो, 1 टुकड़ा रंगो। नीचे की 3 में काटो, 1 टुकड़ा रंगो।'),
        kind: QKind.shadeBar,
        barCuts: const [0, 0],
        barTargets: [_f(1, 2), _f(1, 3)],
        hints: [
          tr('Use + under each bar to cut it.', 'हर पट्टी के नीचे + दबाकर काटो।'),
          tr('Then tap one piece on each bar.', 'फिर हर पट्टी पर एक टुकड़ा दबाओ।'),
        ],
      ),
    ],
    solved: () => tr('Look: the half is longer than the third. Fractions let us say exactly how much of a whole we have.',
        'देखो: आधा, तिहाई से लंबा है। भिन्न से हम ठीक-ठीक बता पाते हैं कि पूरे का कितना भाग है।'),
    guide: UnitGuide(
      () => tr('Anything less than one whole needs fractions: sharing food, measuring, splitting money or marbles fairly.',
          'एक पूरे से कम कुछ भी हो, भिन्न चाहिए: खाना बाँटना, नापना, पैसे या कंचे बराबर बाँटना।'),
      () => tr('A fraction is equal pieces of a whole, written with two numbers. The denominator (bottom) is how many equal pieces the whole is cut into, so it sets the size of each piece. The numerator (top) counts the pieces you have. "3 pieces" alone means nothing: 3/4 is much more than 3/8.',
          'भिन्न पूरे के बराबर टुकड़े हैं, जिन्हें दो संख्याओं से लिखते हैं। हर (नीचे) बताता है पूरा कितने बराबर टुकड़ों में कटा, यानी हर टुकड़े का आकार। अंश (ऊपर) तुम्हारे टुकड़े गिनता है। अकेले "3 टुकड़े" का कोई मतलब नहीं: 3/4, 3/8 से बहुत ज़्यादा है।'),
      () => [
        tr('Cut the whole into equal pieces: their number is the denominator.', 'पूरे को बराबर टुकड़ों में काटो: उनकी गिनती हर है।'),
        tr('Count the pieces you take: that is the numerator.', 'जो टुकड़े लिए, गिनो: वह अंश है।'),
        tr('A bigger denominator means smaller pieces.', 'बड़ा हर मतलब छोटे टुकड़े।'),
        tr('To compare or add, re-cut until both have the same denominator (piece size).', 'तुलना या जोड़ के लिए, दोनों का हर (टुकड़े का आकार) एक होने तक फिर काटो।'),
      ],
      () => tr('3/4 > 3/8 (same numerator, bigger pieces). 1/3 + 1/4 = 4/12 + 3/12 = 7/12.', '3/4 > 3/8 (अंश एक, टुकड़े बड़े)। 1/3 + 1/4 = 4/12 + 3/12 = 7/12।'),
    ),
  ),
  'D': Chapter(
    unit: 'D',
    puzzle: WhyPuzzle(
      story: () => tr('A pencil is longer than 13 cm but shorter than 14 cm. Exactly half way.', 'एक पेंसिल 13 सेमी से लंबी पर 14 सेमी से छोटी है। ठीक बीच में।'),
      question: () => tr('How do we write its length?', 'उसकी लंबाई कैसे लिखें?'),
      options: () => ['13.5 cm', '13.05 cm', '135 cm', '1.35 cm'],
      answer: 0,
      reasons: () => [
        tr('5 tenths of the way from 13 to 14 is 13.5', '13 से 14 तक 5 दसवें = 13.5'),
        tr('The 5 after the point means 5 parts, so 13.05', 'बिंदु के बाद 5 मतलब 5 भाग, तो 13.05'),
        tr('A point just splits two numbers: 13 and 5', 'बिंदु बस दो संख्याओं को अलग करता है: 13 और 5'),
      ],
      reason: 0,
      reasonMc: const {2: 'MC5'},
    ),
    explore: () => [
      Question(
        prompt: tr('Zoom in between 13 and 14. Put the pencil end exactly halfway.', '13 और 14 के बीच ज़ूम करो। पेंसिल का सिरा ठीक बीच में रखो।'),
        kind: QKind.line,
        line: LineSpec(_f(10), _f(15), 5, zoom: true, labels: NumForm.decimal),
        lineTarget: Fraction.decimal(135, 1),
        readout: NumForm.decimal,
        hints: [
          tr('Tap the gap between 13 and 14 to zoom in.', 'ज़ूम के लिए 13 और 14 के बीच दबाओ।'),
          tr('Now there are 10 steps. Halfway is 5 steps.', 'अब 10 कदम हैं। बीच = 5 कदम।'),
        ],
      ),
    ],
    solved: () => tr('13.5: decimals use the same place value as whole numbers to write parts of a whole — just like ₹49.99.',
        '13.5: दशमलव पूरे के भाग लिखने के लिए वही स्थानीय मान लेते हैं — जैसे ₹49.99।'),
    guide: UnitGuide(
      () => tr('Prices like ₹49.99, lengths like 13.5 cm and times like 9.58 s all need parts of a whole written in our usual digits.',
          '₹49.99 जैसी कीमतें, 13.5 सेमी जैसी लंबाई, 9.58 से जैसे समय — सबमें पूरे के भाग सामान्य अंकों में लिखने होते हैं।'),
      () => tr('A decimal is a fraction cut into 10, 100 or 1000. After the point come tenths, then hundredths, then thousandths.',
          'दशमलव 10, 100 या 1000 में कटा भिन्न है। बिंदु के बाद दसवें, फिर सौवें, फिर हज़ारवें।'),
      () => [
        tr('Before the point: wholes. After: parts of one more whole.', 'बिंदु से पहले: पूरे। बाद में: एक और पूरे के भाग।'),
        tr('Compare place by place from the left. Longer is not bigger.', 'बाएँ से स्थान-दर-स्थान मिलाओ। लंबा मतलब बड़ा नहीं।'),
        tr('Add with the points lined up. 10 tenths make 1.', 'बिंदु एक सीध में रखकर जोड़ो। 10 दसवें = 1।'),
        tr('×10 moves digits one place left, ÷10 one place right.', '×10 अंक एक स्थान बाएँ, ÷10 एक स्थान दाएँ।'),
      ],
      () => tr('0.5 > 0.45. 0.6 + 0.5 = 1.1. 3.6 × 10 = 36.', '0.5 > 0.45। 0.6 + 0.5 = 1.1। 3.6 × 10 = 36।'),
    ),
  ),
  'P': Chapter(
    unit: 'P',
    puzzle: WhyPuzzle(
      story: () => tr('Riya scored 18 out of 20. Aman scored 40 out of 50.', 'रिया ने 20 में से 18 पाए। अमन ने 50 में से 40।'),
      question: () => tr('Who did better?', 'किसने बेहतर किया?'),
      options: () => [tr('Riya', 'रिया'), tr('Aman', 'अमन'), tr('The same', 'बराबर')],
      answer: 0,
      reasons: () => [
        tr('Out of 100, Riya has 90 and Aman 80', '100 में से, रिया के 90 और अमन के 80'),
        tr('40 is more than 18', '40, 18 से ज़्यादा है'),
        tr('Both lost some marks, so it is the same', 'दोनों के कुछ अंक कटे, तो बराबर'),
      ],
      reason: 0,
      reasonMc: const {1: 'MC9'},
    ),
    explore: () => [
      Question(
        prompt: tr('Riya: 18 out of 20. Every 20 becomes 100 if we ×5. Shade 18 × 5 squares.',
            'रिया: 20 में से 18। ×5 करने पर 20 बनता है 100। 18 × 5 खाने रंगो।'),
        kind: QKind.shadeGrid,
        gridTarget: 90,
        readout: NumForm.percent,
        hints: [
          tr('Use "10 at a time" to shade whole columns.', 'पूरे स्तंभ रंगने के लिए "10 एक साथ" लो।'),
          tr('18 × 5 = 90: shade 9 columns.', '18 × 5 = 90: 9 स्तंभ रंगो।'),
        ],
      ),
      Question(
        prompt: tr('Aman: 40 out of 50. ×2 makes it out of 100. Shade 40 × 2 squares.',
            'अमन: 50 में से 40। ×2 से 100 में से बनता है। 40 × 2 खाने रंगो।'),
        kind: QKind.shadeGrid,
        gridTarget: 80,
        readout: NumForm.percent,
        hints: [
          tr('Shade whole columns.', 'पूरे स्तंभ रंगो।'),
          tr('40 × 2 = 80: 8 columns.', '40 × 2 = 80: 8 स्तंभ।'),
        ],
      ),
    ],
    solved: () => tr('90% beats 80%: Riya did better. Percent turns every whole into 100 so we can compare.',
        '90%, 80% से ज़्यादा: रिया बेहतर। प्रतिशत हर पूरे को 100 बना देता है, ताकि तुलना हो सके।'),
    guide: UnitGuide(
      () => tr('Marks, discounts, battery and rain chances come out of different totals. To compare them we need one common whole.',
          'अंक, छूट, बैटरी, बारिश की संभावना — सब अलग कुल में से होते हैं। तुलना के लिए एक साझा पूरा चाहिए।'),
      () => tr('Per cent means "out of 100". Every whole is cut into 100 equal parts, so 37% is 37 of them.',
          'प्रतिशत यानी "100 में से"। हर पूरा 100 बराबर भागों में कटता है, तो 37% उनमें से 37 है।'),
      () => [
        tr('Know the landmarks: 50% = half, 25% = quarter, 10% = tenth.', 'निशान याद रखो: 50% = आधा, 25% = चौथाई, 10% = दसवाँ।'),
        tr('Build others from them: 35% = 10 + 10 + 10 + 5.', 'उनसे दूसरे बनाओ: 35% = 10 + 10 + 10 + 5।'),
        tr('A percent of something depends on the whole.', 'किसी चीज़ का प्रतिशत पूरे पर निर्भर है।'),
        tr('More than 100% means more than one whole.', '100% से ज़्यादा मतलब एक से ज़्यादा पूरा।'),
      ],
      () => tr('18/20 = 90%. 25% of 40 = 10. 150% = 1½ wholes.', '18/20 = 90%। 40 का 25% = 10। 150% = 1½ पूरे।'),
    ),
  ),
  'C': Chapter(
    unit: 'C',
    puzzle: WhyPuzzle(
      story: () => tr('Three friends take slices of the same cake: 1/2, 0.45 and 40%.', 'तीन दोस्त एक ही केक के टुकड़े लेते हैं: 1/2, 0.45 और 40%।'),
      question: () => tr('Whose slice is the biggest?', 'किसका टुकड़ा सबसे बड़ा है?'),
      options: () => ['1/2', '0.45', '40%'],
      answer: 0,
      reasons: () => [
        tr('As percents they are 50%, 45% and 40%', 'प्रतिशत में ये 50%, 45% और 40% हैं'),
        tr('0.45 has the most digits', '0.45 में सबसे ज़्यादा अंक हैं'),
        tr('40 is the biggest number', '40 सबसे बड़ी संख्या है'),
      ],
      reason: 0,
      reasonMc: const {1: 'MC4', 2: 'MC9'},
    ),
    explore: () => [
      Question(
        prompt: tr('Shade 1/2 of the grid and watch the readout show all three names.', 'ग्रिड का 1/2 रंगो और देखो पट्टी तीनों नाम दिखाती है।'),
        kind: QKind.shadeGrid,
        gridTarget: 50,
        readoutAll: true,
        hints: [
          tr('Half of 100 squares.', '100 खानों का आधा।'),
          tr('Shade 5 columns.', '5 स्तंभ रंगो।'),
        ],
      ),
    ],
    solved: () => tr('1/2 = 0.5 = 50%. One amount, three names — so 1/2 beats 0.45 (45%) and 40%.',
        '1/2 = 0.5 = 50%। एक मात्रा, तीन नाम — तो 1/2, 0.45 (45%) और 40% से बड़ा है।'),
    guide: UnitGuide(
      () => tr('In real life the same amount shows up in different forms: a recipe says 1/2, a scale says 0.5, a sale says 50%.',
          'असल ज़िंदगी में एक ही मात्रा अलग रूपों में दिखती है: नुस्ख़ा 1/2 कहता है, तराज़ू 0.5, सेल 50%।'),
      () => tr('Fractions, decimals and percents are three ways of writing one amount of a whole. They differ only in how the whole is cut.',
          'भिन्न, दशमलव और प्रतिशत पूरे की एक मात्रा लिखने के तीन तरीक़े हैं। फ़र्क़ बस इतना है कि पूरा कैसे कटा।'),
      () => [
        tr('A fraction is a division: 3/4 = 3 ÷ 4.', 'भिन्न एक भाग है: 3/4 = 3 ÷ 4।'),
        tr('Re-cut into 100: 3/4 = 75/100.', '100 में फिर काटो: 3/4 = 75/100।'),
        tr('Hundredths are the decimal and the percent: 0.75 = 75%.', 'सौवें ही दशमलव और प्रतिशत हैं: 0.75 = 75%।'),
        tr('To compare, write all in one form.', 'तुलना के लिए सबको एक रूप में लिखो।'),
      ],
      () => tr('2/5 = 0.4 = 40%. 1/2 > 0.45 > 40%.', '2/5 = 0.4 = 40%। 1/2 > 0.45 > 40%।'),
    ),
  ),
};
