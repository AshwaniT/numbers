import '../l10n/lang.dart';
import '../model/fraction.dart';
import 'explores.dart';
import 'generators.dart';
import 'level.dart';

/// Every level starts with a real problem (why we need the idea), lets the
/// child try it on the tool (what it solves), then practice, and only then
/// the lesson in words (how it works, the rule to keep).
class LevelStory {
  /// The everyday problem this level solves.
  final String Function() problem;

  /// What the child just saw on the tool, after the try-it.
  final String Function() aha;

  /// The rule, given after practice. Saved to the Big ideas shelf.
  final String Function() lesson;

  /// An unscored glimpse of another form (only in D1 and P2).
  final String Function()? glimpse;

  /// Guided try-it steps made for this level's problem. When null, the
  /// level's first practice question is used.
  final List<Question> Function()? explore;

  /// Words the level introduces, shown on the lesson card as
  /// (word, meaning).
  final List<(String, String)> Function()? words;

  const LevelStory(
    this.problem,
    this.aha,
    this.lesson, {
    this.glimpse,
    this.explore,
    this.words,
  });
}

Level _l(String id, String unit, String Function() title, String Function() learns,
        Tool tool, Generator gen, {bool money = false}) =>
    Level(id: id, unit: unit, title: title, learns: learns, tool: tool, gen: gen, money: money);

final List<Unit> units = [
  Unit('W', () => tr('Multiples & factors', 'गुणज और गुणनखंड'), [
    _l('W1', 'W', () => tr('Multiples', 'गुणज'), () => tr('Skip-count jumps', 'छलाँग लगाकर गिनना'), Tool.frogs, genW1),
    _l('W2', 'W', () => tr('Common multiples', 'साझा गुणज'), () => tr('Where two frogs meet', 'दो मेंढक कहाँ मिलते हैं'), Tool.frogs, genW2),
    _l('W3', 'W', () => tr('Factors', 'गुणनखंड'), () => tr('Rectangles of counters', 'गोटियों के आयत'), Tool.counters, genW3),
    _l('M1', 'W', () => tr('Make an amount', 'रकम बनाओ'), () => tr('Fewest notes and coins', 'सबसे कम नोट और सिक्के'), Tool.tray, genM1, money: true),
    _l('M2', 'W', () => tr('Change', 'बाक़ी पैसे'), () => tr('Count up to find change', 'आगे गिनकर बाक़ी निकालो'), Tool.tray, genM2, money: true),
  ], 0xFF6D4C9F),
  Unit('F', () => tr('Fractions', 'भिन्न'), [
    _l('F1', 'F', () => tr('Equal pieces', 'बराबर टुकड़े'), () => tr('Only equal cuts make fractions', 'सिर्फ़ बराबर टुकड़ों से भिन्न'), Tool.bar, genF1),
    _l('F2', 'F', () => tr('Name it', 'नाम दो'), () => tr('Top = taken, bottom = pieces', 'ऊपर = लिए, नीचे = टुकड़े'), Tool.bar, genF2),
    _l('F3', 'F', () => tr('One whole', 'एक पूरा'), () => tr('All the pieces make 1', 'सारे टुकड़े मिलकर 1'), Tool.bar, genF3),
    _l('F4', 'F', () => tr('What is left', 'क्या बचा'), () => tr('The rest of the whole', 'पूरे का बाक़ी भाग'), Tool.bar, genF4),
    _l('F5', 'F', () => tr('Past one', 'एक से आगे'), () => tr('Fractions bigger than 1', '1 से बड़े भिन्न'), Tool.line, genF5),
    _l('F6', 'F', () => tr('Compare', 'तुलना'), () => tr('Fewer cuts, bigger pieces', 'कम कट, बड़े टुकड़े'), Tool.bar, genF6),
    _l('F7', 'F', () => tr('Same amount, new cuts', 'वही मात्रा, नए कट'), () => tr('Equivalent fractions', 'तुल्य भिन्न'), Tool.bar, genF7),
    _l('F8', 'F', () => tr('Same piece size', 'एक जैसे टुकड़े'), () => tr('Re-cut until the lines meet', 'रेखाएँ मिलने तक काटो'), Tool.bar, genF8),
    _l('F9', 'F', () => tr('Add and subtract', 'जोड़ और घटाव'), () => tr('Same piece size first', 'पहले एक जैसे टुकड़े'), Tool.bar, genF9),
    _l('F10', 'F', () => tr('Fraction of a group', 'समूह का भिन्न'), () => tr('Split into equal groups', 'बराबर समूहों में बाँटो'), Tool.counters, genF10),
  ], 0xFF8D5524),
  Unit('D', () => tr('Decimals', 'दशमलव'), [
    _l('D1', 'D', () => tr('Tenths', 'दसवें'), () => tr('A bar cut into 10', '10 में कटी पट्टी'), Tool.bar, genD1),
    _l('D2', 'D', () => tr('Past one', 'एक से आगे'), () => tr('Wholes and tenths', 'पूरे और दसवें'), Tool.line, genD2),
    _l('D3', 'D', () => tr('Hundredths', 'सौवें'), () => tr('The 10×10 grid', '10×10 ग्रिड'), Tool.grid, genD3),
    _l('M3', 'D', () => tr('Paise', 'पैसे'), () => tr('Paise are hundredths', 'पैसे सौवें भाग हैं'), Tool.tray, genM3, money: true),
    _l('D4', 'D', () => tr('Thousandths', 'हज़ारवें'), () => tr('Zoom in once more', 'एक बार और ज़ूम'), Tool.line, genD4),
    _l('D5', 'D', () => tr('Compare', 'तुलना'), () => tr('Longer is not bigger', 'लंबा मतलब बड़ा नहीं'), Tool.grid, genD5),
    _l('D6', 'D', () => tr('Add and subtract', 'जोड़ और घटाव'), () => tr('10 tenths make 1', '10 दसवें = 1'), Tool.grid, genD6),
    _l('M4', 'D', () => tr('Bills and change', 'बिल और बाक़ी'), () => tr('Totals with paise', 'पैसे वाले जोड़'), Tool.tray, genM4, money: true),
    _l('D7', 'D', () => tr('×10 and ÷10', '×10 और ÷10'), () => tr('Digits shift one place', 'अंक एक स्थान खिसकते हैं'), Tool.place, genD7),
    _l('D8', 'D', () => tr('Rounding', 'पूर्णांकन'), () => tr('Nearest whole and tenth', 'निकटतम पूरा और दसवाँ'), Tool.line, genD8),
  ], 0xFF1F7A8C),
  Unit('P', () => tr('Percent', 'प्रतिशत'), [
    _l('P1', 'P', () => tr('Out of 100', '100 में से'), () => tr('Per cent = per hundred', 'प्रतिशत = प्रति सौ'), Tool.grid, genP1),
    _l('P2', 'P', () => tr('Landmarks', 'निशान'), () => tr('100%, 50%, 25%, 10%, 1%', '100%, 50%, 25%, 10%, 1%'), Tool.grid, genP2),
    _l('P3', 'P', () => tr('Build from landmarks', 'निशानों से बनाओ'), () => tr('35% = 10+10+10+5', '35% = 10+10+10+5'), Tool.grid, genP3),
    _l('P4', 'P', () => tr('Percent of a group', 'समूह का प्रतिशत'), () => tr('It depends on the whole', 'पूरे पर निर्भर'), Tool.counters, genP4),
    _l('M5', 'P', () => tr('Discounts', 'छूट'), () => tr('Percent off a price', 'कीमत पर प्रतिशत छूट'), Tool.tray, genM5, money: true),
    _l('P5', 'P', () => tr('Real life', 'असली ज़िंदगी'), () => tr('Marks and battery', 'अंक और बैटरी'), Tool.grid, genP5),
    _l('P6', 'P', () => tr('Past 100%', '100% से आगे'), () => tr('150% = 1½ wholes', '150% = 1½ पूरे'), Tool.grid, genP6),
    _l('M6', 'P', () => tr('Savings grow', 'बचत बढ़ती है'), () => tr('A first look at interest', 'ब्याज की पहली झलक'), Tool.tray, genM6, money: true),
  ], 0xFFB23A48),
  Unit('C', () => tr('Connect', 'जोड़ो'), [
    _l('C1', 'C', () => tr('A fraction is a division', 'भिन्न एक भाग है'), () => tr('3/4 = 3 ÷ 4', '3/4 = 3 ÷ 4'), Tool.bar, genC1),
    _l('C2', 'C', () => tr('Fraction to decimal', 'भिन्न से दशमलव'), () => tr('Re-cut into 10 or 100', '10 या 100 में फिर काटो'), Tool.grid, genC2),
    _l('C3', 'C', () => tr('Three names, one amount', 'तीन नाम, एक मात्रा'), () => tr('Fraction ↔ decimal ↔ percent', 'भिन्न ↔ दशमलव ↔ प्रतिशत'), Tool.grid, genC3),
    _l('C4', 'C', () => tr('Compare across forms', 'अलग रूपों की तुलना'), () => tr('One form, then compare', 'एक रूप, फिर तुलना'), Tool.grid, genC4),
  ], 0xFF2E7D32),
];

Unit unitById(String id) => units.firstWhere((u) => u.id == id);

Level? levelById(String id) {
  for (final u in units) {
    for (final l in u.levels) {
      if (l.id == id) return l;
    }
  }
  return null;
}

/// Problem → aha → lesson for every level.
final Map<String, LevelStory> stories = {
  'W1': LevelStory(
    () => tr('A frog hops 6 stones at a time. Will it ever land on stone 40? Counting every stone is slow!',
        'एक मेंढक एक बार में 6 पत्थर कूदता है। क्या वह कभी पत्थर 40 पर पहुँचेगा? हर पत्थर गिनना धीमा है!'),
    () => tr('The frog only lands on its times table. Those stones are its multiples.',
        'मेंढक सिर्फ़ अपने पहाड़े पर पहुँचता है। वे पत्थर उसके गुणज हैं।'),
    () => tr('Multiples of 6 are 6 × 1, 6 × 2, 6 × 3… A number is a multiple of 6 if 6 jumps land exactly on it.',
        '6 के गुणज हैं 6 × 1, 6 × 2, 6 × 3… कोई संख्या 6 का गुणज है अगर 6 की छलाँगें ठीक उस पर पहुँचें।'),
    explore: exploreW1,
  ),
  'W2': LevelStory(
    () => tr('Two buses leave together, one every 3 minutes and one every 4. When do they leave together again?',
        'दो बसें साथ चलती हैं, एक हर 3 मिनट में, एक हर 4 में। फिर साथ कब चलेंगी?'),
    () => tr('Both frogs landed on the same stone. That first shared stone answers the bus problem too.',
        'दोनों मेंढक एक ही पत्थर पर पहुँचे। वही पहला साझा पत्थर बस वाले सवाल का भी उत्तर है।'),
    () => tr('The first stone both frogs land on is the lowest common multiple (LCM). Later it helps us add 1/3 and 1/4.',
        'पहला पत्थर जिस पर दोनों पहुँचें, लघुत्तम समापवर्त्य (LCM) है। आगे यह 1/3 और 1/4 जोड़ने में काम आएगा।'),
    explore: exploreW2,
  ),
  'W3': LevelStory(
    () => tr('You have 12 chairs. Can you set them in neat equal rows? In how many ways?',
        'तुम्हारे पास 12 कुर्सियाँ हैं। क्या उन्हें बराबर पंक्तियों में रख सकते हो? कितने तरीक़ों से?'),
    () => tr('Some row counts make a full rectangle, others leave a gap. The ones that fit are factors.',
        'कुछ पंक्तियों से पूरा आयत बनता है, कुछ से जगह बचती है। जो पूरे बैठें, वे गुणनखंड हैं।'),
    () => tr('A factor splits a number into equal rows with nothing left over. 12 = 1×12 = 2×6 = 3×4.',
        'गुणनखंड किसी संख्या को बिना बचे बराबर पंक्तियों में बाँटता है। 12 = 1×12 = 2×6 = 3×4।'),
    explore: exploreW3,
  ),
  'M1': LevelStory(
    () => tr('The shopkeeper wants ₹287 and your wallet is full of coins. How do you pay without a big pile?',
        'दुकानदार को ₹287 चाहिए और बटुआ सिक्कों से भरा है। बिना ढेर लगाए कैसे दोगे?'),
    () => tr('Big notes first, then smaller ones: the tray filled with very few pieces.',
        'पहले बड़े नोट, फिर छोटे: ट्रे बहुत कम टुकड़ों में भर गई।'),
    () => tr('To use the fewest pieces, always take the biggest note or coin that still fits.',
        'सबसे कम टुकड़ों के लिए हमेशा सबसे बड़ा नोट या सिक्का लो जो अभी भी समा जाए।'),
    explore: exploreM1,
  ),
  'M2': LevelStory(
    () => tr('You pay ₹500 for a ₹365 bag. The shopkeeper gives ₹125 back. Is that right?',
        '₹365 के बैग के लिए ₹500 देते हो। दुकानदार ₹125 लौटाता है। क्या यह सही है?'),
    () => tr('Counting up from the price to what you paid gives the change.',
        'कीमत से दिए गए पैसों तक आगे गिनने से बाक़ी पैसे मिलते हैं।'),
    () => tr('Change = paid − price. Shopkeepers count up: ₹365 → ₹370 → ₹400 → ₹500 is ₹5 + ₹30 + ₹100 = ₹135.',
        'बाक़ी = दिए − कीमत। दुकानदार आगे गिनते हैं: ₹365 → ₹370 → ₹400 → ₹500 = ₹5 + ₹30 + ₹100 = ₹135।'),
    explore: exploreM2,
  ),
  'F1': LevelStory(
    () => tr('Four friends share one chocolate bar. Riya cuts it, but one piece is huge. Is that fair?',
        'चार दोस्त एक चॉकलेट बाँटते हैं। रिया काटती है, पर एक टुकड़ा बहुत बड़ा है। क्या यह ठीक है?'),
    () => tr('Only when all pieces are the same size can we say "one quarter each".',
        'जब सारे टुकड़े बराबर हों, तभी कह सकते हैं "हर एक को एक चौथाई"।'),
    () => tr('A fraction needs equal pieces. 4 equal pieces are quarters; 4 unequal pieces are not.',
        'भिन्न के लिए बराबर टुकड़े चाहिए। 4 बराबर टुकड़े चौथाई हैं; 4 असमान टुकड़े नहीं।'),
    explore: exploreF1,
  ),
  'F2': LevelStory(
    () => tr('Riya and Aman each get the same size chocolate bar. Riya says "I ate 3 pieces." Aman says "I ate 3 pieces too!" Did they eat the same amount?',
        'रिया और अमन को एक जितनी बड़ी चॉकलेट मिली। रिया कहती है "मैंने 3 टुकड़े खाए।" अमन कहता है "मैंने भी 3 टुकड़े खाए!" क्या दोनों ने बराबर खाया?'),
    () => tr('Both ate 3 pieces, but Riya\'s pieces were bigger. "3 pieces" means nothing until we know how many pieces the bar was cut into. So a fraction needs two numbers. The bottom number is the denominator: it tells how many equal pieces the whole is cut into. The top number is the numerator: it counts the pieces you have.',
        'दोनों ने 3 टुकड़े खाए, पर रिया के टुकड़े बड़े थे। जब तक पता न हो कि पट्टी कितने टुकड़ों में कटी, "3 टुकड़े" का कोई मतलब नहीं। इसलिए भिन्न में दो संख्याएँ होती हैं। नीचे की संख्या हर है: पूरा कितने बराबर टुकड़ों में कटा। ऊपर की संख्या अंश है: तुम्हारे पास कितने टुकड़े हैं।'),
    () => tr('In 3/4, the denominator 4 says the whole is cut into 4 equal pieces, so it sets the size of each piece. The numerator 3 counts how many of those pieces you have. The numerator counts; the denominator names what is counted. 3/4 and 3/8 are both "3", but 3 quarters is more than 3 eighths.',
        '3/4 में हर 4 बताता है कि पूरा 4 बराबर टुकड़ों में कटा है, यानी हर टुकड़े का आकार। अंश 3 गिनता है कि उनमें से कितने टुकड़े तुम्हारे पास हैं। अंश गिनता है; हर बताता है कि क्या गिना जा रहा है। 3/4 और 3/8 दोनों में "3" है, पर 3 चौथाई, 3 आठवें से ज़्यादा है।'),
    explore: () => [
      Question(
        prompt: tr('Riya cut her bar (top) into 4 pieces. Aman cut his (bottom) into 8. Cut both bars, then shade the 3 pieces each one ate.',
            'रिया ने अपनी पट्टी (ऊपर) 4 टुकड़ों में काटी। अमन ने अपनी (नीचे) 8 में। दोनों पट्टियाँ काटो, फिर हर एक के खाए 3 टुकड़े रंगो।'),
        kind: QKind.shadeBar,
        barCuts: const [0, 0],
        barTargets: [Fraction(3, 4), Fraction(3, 8)],
        barLabels: [tr('Riya', 'रिया'), tr('Aman', 'अमन')],
        hints: [
          tr('Press + under Riya\'s bar until it has 4 pieces, and under Aman\'s until it has 8.',
              'रिया की पट्टी के नीचे + दबाओ जब तक 4 टुकड़े न हों, और अमन की के नीचे 8 तक।'),
          tr('Now tap 3 pieces on each bar.', 'अब हर पट्टी पर 3 टुकड़े दबाओ।'),
        ],
      ),
      Question(
        prompt: tr('Both ate 3 pieces. Who ate more chocolate?', 'दोनों ने 3 टुकड़े खाए। किसने ज़्यादा चॉकलेट खाई?'),
        kind: QKind.choice,
        visual: BarsVisual([(Fraction(3, 4), 4), (Fraction(3, 8), 8)], labels: [tr('Riya', 'रिया'), tr('Aman', 'अमन')]),
        options: [tr('Riya', 'रिया'), tr('Aman', 'अमन'), tr('The same: both ate 3', 'बराबर: दोनों ने 3 खाए')],
        answer: 0,
        optionMc: const {2: 'MC13'},
        hints: [
          tr('Look at how long the shaded part is, not how many pieces.', 'रंगे भाग की लंबाई देखो, टुकड़ों की गिनती नहीं।'),
          tr('Cutting into 8 makes each piece half as big as cutting into 4.', '8 में काटने से हर टुकड़ा, 4 में काटने का आधा होता है।'),
        ],
        proof: BarsVisual([(Fraction(3, 4), 4), (Fraction(3, 8), 8)], labels: const ['3/4', '3/8']),
      ),
    ],
    words: () => [
      (tr('Numerator', 'अंश'), tr('the top number: how many pieces you have', 'ऊपर की संख्या: तुम्हारे पास कितने टुकड़े हैं')),
      (tr('Denominator', 'हर'), tr('the bottom number: how many equal pieces the whole is cut into (the piece size)', 'नीचे की संख्या: पूरा कितने बराबर टुकड़ों में कटा (टुकड़े का आकार)')),
    ],
  ),
  'F3': LevelStory(
    () => tr('Half a pizza and a quarter are gone. How much more makes the whole pizza?',
        'आधा पिज़्ज़ा और एक चौथाई चले गए। पूरा बनने के लिए और कितना?'),
    () => tr('The pieces filled exactly one bar. Mixed sizes still add up to 1 whole.',
        'टुकड़ों से ठीक एक पट्टी भर गई। अलग आकार भी मिलकर 1 पूरा बनाते हैं।'),
    () => tr('All the pieces of a whole add up to 1. 1/2 + 1/4 + 1/4 = 1. If they add to more, they spill into a second whole.',
        'पूरे के सारे टुकड़े मिलकर 1 होते हैं। 1/2 + 1/4 + 1/4 = 1। ज़्यादा हों तो दूसरे पूरे में चले जाते हैं।'),
    explore: exploreF3,
  ),
  'F4': LevelStory(
    () => tr('3 of 8 slices of cake are eaten. How much is left for the guests?',
        'केक के 8 में से 3 टुकड़े खा लिए। मेहमानों के लिए कितना बचा?'),
    () => tr('The shaded part and the empty part together make the whole bar.', 'रंगा भाग और खाली भाग मिलकर पूरी पट्टी हैं।'),
    () => tr('What is left = 1 − what is gone. 1 = 8/8, so 8/8 − 3/8 = 5/8.', 'बचा = 1 − गया। 1 = 8/8, तो 8/8 − 3/8 = 5/8।'),
    explore: exploreF4,
  ),
  'F5': LevelStory(
    () => tr('A recipe needs 5 quarter-cups of flour. Is that more or less than one cup?',
        'नुस्ख़े में आटे के 5 चौथाई कप चाहिए। यह एक कप से ज़्यादा है या कम?'),
    () => tr('The point went past 1 on the line. Fractions can be bigger than one whole.',
        'बिंदु रेखा पर 1 से आगे गया। भिन्न एक पूरे से बड़े हो सकते हैं।'),
    () => tr('When the top is bigger than the bottom, it is more than 1: 5/4 = 1 1/4 (one whole and one quarter).',
        'जब ऊपर की संख्या नीचे से बड़ी हो, तो यह 1 से ज़्यादा है: 5/4 = 1 1/4 (एक पूरा और एक चौथाई)।'),
    explore: exploreF5,
  ),
  'F6': LevelStory(
    () => tr('Would you rather have 1/3 of a pizza or 1/8? Aman says 1/8 because 8 is bigger!',
        'तुम्हें पिज़्ज़ा का 1/3 चाहिए या 1/8? अमन कहता है 1/8, क्योंकि 8 बड़ा है!'),
    () => tr('Cutting into more pieces made each piece smaller. A bigger denominator means smaller pieces, not a bigger fraction.',
        'ज़्यादा टुकड़े करने से हर टुकड़ा छोटा हुआ। बड़ा हर मतलब छोटे टुकड़े, बड़ा भिन्न नहीं।'),
    () => tr('Same denominator: the pieces are the same size, so the bigger numerator wins (3/5 > 2/5). Same numerator: the smaller denominator has bigger pieces, so it wins (1/3 > 1/8).',
        'हर एक: टुकड़े एक जितने, तो बड़ा अंश जीतता है (3/5 > 2/5)। अंश एक: छोटे हर के टुकड़े बड़े, तो वह जीतता है (1/3 > 1/8)।'),
    explore: exploreF6,
  ),
  'F7': LevelStory(
    () => tr('Riya ate 2/4 of a bar, Aman ate 1/2. Aman says he ate more. Did he?',
        'रिया ने पट्टी का 2/4 खाया, अमन ने 1/2। अमन कहता है उसने ज़्यादा खाया। क्या सच है?'),
    () => tr('Cutting the pieces smaller did not change how much was shaded. The denominator went up (more pieces), and the numerator went up the same way (you have more of them).',
        'टुकड़े छोटे करने से रंगी मात्रा नहीं बदली। हर बढ़ा (ज़्यादा टुकड़े), और अंश भी उतना ही बढ़ा (तुम्हारे पास उनमें से ज़्यादा)।'),
    () => tr('You can change the denominator without changing the amount: multiply (or divide) the numerator and the denominator by the same number. 1/2 = 2/4 = 3/6.',
        'मात्रा बदले बिना हर बदल सकते हो: अंश और हर को एक ही संख्या से गुणा (या भाग) करो। 1/2 = 2/4 = 3/6।'),
    explore: exploreF7,
  ),
  'F8': LevelStory(
    () => tr('You have 1/3 of a bar and a friend has 1/4. To put them together, the pieces must match. How?',
        'तुम्हारे पास पट्टी का 1/3 है, दोस्त के पास 1/4। साथ रखने के लिए टुकड़े मिलने चाहिए। कैसे?'),
    () => tr('Re-cutting both bars made the lines meet. Now both have the same denominator, so they are counted in the same pieces.',
        'दोनों पट्टियों को फिर काटने से रेखाएँ मिल गईं। अब दोनों का हर एक है, तो दोनों एक जैसे टुकड़ों में गिने जाते हैं।'),
    () => tr('Different denominators mean different piece sizes. To match them, re-cut both until the lines meet: that is the common denominator, the LCM of the denominators. Thirds and quarters meet at twelfths.',
        'अलग हर मतलब अलग आकार के टुकड़े। मिलाने के लिए दोनों को रेखाएँ मिलने तक काटो: वही साझा हर है, दोनों हरों का LCM। तिहाई और चौथाई बारहवें पर मिलते हैं।'),
    explore: exploreF8,
  ),
  'F9': LevelStory(
    () => tr('A friend says 1/3 + 1/4 = 2/7. But 2/7 is less than 1/3 alone! What went wrong?',
        'एक दोस्त कहता है 1/3 + 1/4 = 2/7। पर 2/7 तो अकेले 1/3 से भी कम है! गड़बड़ कहाँ है?'),
    () => tr('Once both were in twelfths, the pieces could just be counted: 4 + 3 = 7 twelfths. Adding the denominators (3 + 4) made no sense: they are piece sizes, not things you have.',
        'दोनों बारहवें में आए तो बस गिनना था: 4 + 3 = 7 बारहवें। हरों को जोड़ना (3 + 4) बेमतलब था: वे टुकड़ों का आकार हैं, तुम्हारी चीज़ें नहीं।'),
    () => tr('Only add pieces of the same size. Make the denominators match first, then add the numerators. The denominator stays: twelfths plus twelfths are still twelfths.',
        'सिर्फ़ एक जैसे टुकड़े जोड़ो। पहले हर मिलाओ, फिर अंश जोड़ो। हर वही रहता है: बारहवें और बारहवें मिलकर भी बारहवें ही हैं।'),
    explore: exploreF9,
  ),
  'F10': LevelStory(
    () => tr('There are 40 marbles and you get 1/4. Is that 1/4 of a marble?', '40 कंचे हैं और तुम्हें 1/4 मिलता है। क्या वह एक कंचे का 1/4 है?'),
    () => tr('Splitting the 40 into 4 equal groups showed what 1/4 really means: one group.',
        '40 को 4 बराबर समूहों में बाँटने से पता चला कि 1/4 का मतलब एक समूह है।'),
    () => tr('To find 3/4 of 40: split into 4 equal groups (40 ÷ 4 = 10), then take 3 groups (3 × 10 = 30).',
        '40 का 3/4 निकालने के लिए: 4 बराबर समूह (40 ÷ 4 = 10), फिर 3 समूह लो (3 × 10 = 30)।'),
    explore: exploreF10,
  ),
  'D1': LevelStory(
    () => tr('A ruler shows a pencil is 7 small marks past the 0, and 10 marks make 1 cm. How long is it?',
        'स्केल पर पेंसिल 0 से 7 छोटे निशान आगे है, और 10 निशान = 1 सेमी। लंबाई कितनी?'),
    () => tr('With the bar cut into 10, each piece is one tenth: we write it 0.1.',
        'पट्टी 10 में कटी हो तो हर टुकड़ा एक दसवाँ है: हम उसे 0.1 लिखते हैं।'),
    () => tr('The first place after the point counts tenths. 7 tenths = 0.7.', 'बिंदु के बाद पहला स्थान दसवें गिनता है। 7 दसवें = 0.7।'),
    glimpse: () => tr('A glimpse: 3/10 and 0.3 are the same amount.', 'एक झलक: 3/10 और 0.3 एक ही मात्रा हैं।'),
    explore: exploreD1,
  ),
  'D2': LevelStory(
    () => tr('A sign says the shop is 3.12 km away. Is it about 3 km or about 12 km?',
        'बोर्ड पर लिखा है दुकान 3.12 किमी दूर है। लगभग 3 किमी या 12 किमी?'),
    () => tr('Zooming in between 3 and 4 showed 3.12 sits just past 3.', '3 और 4 के बीच ज़ूम करने पर 3.12 बस 3 से थोड़ा आगे दिखा।'),
    () => tr('The number before the point is wholes, after it are parts of one more whole. 2.3 = 2 wholes and 3 tenths.',
        'बिंदु से पहले पूरे हैं, बाद में एक और पूरे के भाग। 2.3 = 2 पूरे और 3 दसवें।'),
    explore: exploreD2,
  ),
  'D3': LevelStory(
    () => tr('Tenths are too big to show 45 parts of 100. We need smaller pieces!', '100 में से 45 भाग दिखाने के लिए दसवें बहुत बड़े हैं। छोटे टुकड़े चाहिए!'),
    () => tr('The grid cut each tenth into 10: now every square is a hundredth.', 'ग्रिड ने हर दसवें को 10 में काटा: अब हर खाना एक सौवाँ है।'),
    () => tr('The second place after the point counts hundredths. 0.45 = 4 tenths and 5 hundredths = 45 squares. 0.07 is only 7 squares.',
        'बिंदु के बाद दूसरा स्थान सौवें गिनता है। 0.45 = 4 दसवें और 5 सौवें = 45 खाने। 0.07 सिर्फ़ 7 खाने।'),
    explore: exploreD3,
  ),
  'M3': LevelStory(
    () => tr('A tag says ₹3.5. Is that 3 rupees and 5 paise?', 'एक टैग पर ₹3.5 लिखा है। क्या यह 3 रुपये 5 पैसे है?'),
    () => tr('₹1 is 100 paise, so paise are hundredths of a rupee.', '₹1 = 100 पैसे, तो पैसे रुपये के सौवें भाग हैं।'),
    () => tr('Prices use 2 places for paise. ₹3.5 = ₹3.50 = 3 rupees 50 paise. 3 rupees 5 paise is ₹3.05.',
        'कीमत में पैसों के लिए 2 स्थान। ₹3.5 = ₹3.50 = 3 रुपये 50 पैसे। 3 रुपये 5 पैसे = ₹3.05।'),
    explore: exploreM3,
  ),
  'D4': LevelStory(
    () => tr('A cricket bowler\'s time is 0.125 seconds faster. How small is that?', 'गेंदबाज़ का समय 0.125 सेकंड कम है। यह कितना छोटा है?'),
    () => tr('One more zoom cut each hundredth into 10 more: thousandths.', 'एक और ज़ूम से हर सौवाँ 10 में कटा: हज़ारवें।'),
    () => tr('The third place counts thousandths. 0.125 = 125 thousandths, which is less than 0.13 = 130 thousandths.',
        'तीसरा स्थान हज़ारवें गिनता है। 0.125 = 125 हज़ारवें, जो 0.13 = 130 हज़ारवें से कम है।'),
    explore: exploreD4,
  ),
  'D5': LevelStory(
    () => tr('Aman says 0.45 m is longer than 0.5 m because 45 is bigger than 5. Is he right?',
        'अमन कहता है 0.45 मी, 0.5 मी से लंबा है क्योंकि 45, 5 से बड़ा है। क्या वह सही है?'),
    () => tr('Shading both showed 0.5 covers 50 squares and 0.45 only 45.', 'दोनों रंगने पर 0.5 = 50 खाने और 0.45 = सिर्फ़ 45।'),
    () => tr('Compare place by place from the left: tenths first. Or write both with the same number of digits: 0.50 > 0.45.',
        'बाएँ से स्थान-दर-स्थान मिलाओ: पहले दसवें। या दोनों को उतने ही अंकों में लिखो: 0.50 > 0.45।'),
    explore: exploreD5,
  ),
  'D6': LevelStory(
    () => tr('0.6 L of juice plus 0.5 L. A friend says 0.11 L. That is less than either jug!',
        '0.6 ली जूस और 0.5 ली। दोस्त कहता है 0.11 ली। यह तो दोनों जग से कम है!'),
    () => tr('11 tenths would not fit in one grid: 10 of them made a whole.', '11 दसवें एक ग्रिड में नहीं समाए: उनमें से 10 ने एक पूरा बनाया।'),
    () => tr('Line up the points and add place by place. 10 tenths make 1 whole, so carry it: 0.6 + 0.5 = 1.1.',
        'बिंदु एक सीध में रखो और स्थान-दर-स्थान जोड़ो। 10 दसवें = 1 पूरा, हासिल ले जाओ: 0.6 + 0.5 = 1.1।'),
    explore: exploreD6,
  ),
  'M4': LevelStory(
    () => tr('Your bill is ₹63.50 and you give ₹100. How much should come back?', 'बिल ₹63.50 है और तुम ₹100 देते हो। कितना वापस आना चाहिए?'),
    () => tr('Counting up the paise to the next rupee first made it easy.', 'पहले पैसे अगले रुपये तक गिनने से आसान हुआ।'),
    () => tr('With paise: count up to the next rupee (₹63.50 → ₹64 is 50 paise), then to the note (₹64 → ₹100 is ₹36). Change = ₹36.50.',
        'पैसों के साथ: पहले अगले रुपये तक गिनो (₹63.50 → ₹64 = 50 पैसे), फिर नोट तक (₹64 → ₹100 = ₹36)। बाक़ी = ₹36.50।'),
    explore: exploreM4,
  ),
  'D7': LevelStory(
    () => tr('One notebook costs ₹3.60. How much do 10 cost? A friend says ₹3.600.', 'एक कॉपी ₹3.60 की है। 10 कितने की? दोस्त कहता है ₹3.600।'),
    () => tr('×10 slid every digit one place to the left: 3.6 became 36.', '×10 ने हर अंक को एक स्थान बाएँ खिसकाया: 3.6 बना 36।'),
    () => tr('×10 moves every digit one place left; ÷10 moves it one place right. Adding a zero after the point changes nothing.',
        '×10 हर अंक को एक स्थान बाएँ ले जाता है; ÷10 दाएँ। बिंदु के बाद शून्य लगाने से कुछ नहीं बदलता।'),
    explore: exploreD7,
  ),
  'D8': LevelStory(
    () => tr('The scale says 2.76 kg. Grandma just wants to know "about how much". What do we tell her?',
        'तराज़ू पर 2.76 किग्रा है। दादी बस जानना चाहती हैं "लगभग कितना"। क्या बताएँ?'),
    () => tr('On the zoomed line, 2.76 is closer to 2.8 than to 2.7.', 'ज़ूम की हुई रेखा पर 2.76, 2.7 से ज़्यादा 2.8 के पास है।'),
    () => tr('To round, find the two neighbours and pick the nearer one. Halfway (5) or more goes up.',
        'पूर्णांकन के लिए दोनों पड़ोसी ढूँढो और पास वाला चुनो। बीच (5) या ज़्यादा हो तो ऊपर।'),
    explore: exploreD8,
  ),
  'P1': LevelStory(
    () => tr('Riya scored 18 out of 20 and Aman 40 out of 50. Different totals — how can we compare?',
        'रिया ने 20 में से 18 और अमन ने 50 में से 40 पाए। कुल अलग हैं — तुलना कैसे करें?'),
    () => tr('With every whole cut into 100, amounts are easy to compare.', 'हर पूरे को 100 में काटें तो तुलना आसान है।'),
    () => tr('Per cent means "out of 100". 37% is 37 of the 100 squares.', 'प्रतिशत यानी "100 में से"। 37% = 100 में से 37 खाने।'),
    explore: exploreP1,
  ),
  'P2': LevelStory(
    () => tr('A sale sign says 50% off. Without counting squares, how much is that?', 'सेल में 50% छूट। बिना खाने गिने, यह कितना है?'),
    () => tr('50% filled half the grid and 10% one column. So 50% off takes away half the price.', '50% से आधी ग्रिड भरी और 10% से एक स्तंभ। तो 50% छूट में आधी कीमत घटती है।'),
    () => tr('Landmarks: 100% = all, 50% = half, 25% = a quarter, 10% = a tenth, 1% = one square.',
        'निशान: 100% = सब, 50% = आधा, 25% = चौथाई, 10% = दसवाँ, 1% = एक खाना।'),
    glimpse: () => tr('A glimpse: 50% and 1/2 are the same amount.', 'एक झलक: 50% और 1/2 एक ही मात्रा हैं।'),
    explore: exploreP2,
  ),
  'P3': LevelStory(
    () => tr('How do you find 35% quickly in your head?', '35% जल्दी से मन में कैसे निकालें?'),
    () => tr('Columns of 10% and a half column of 5% built it fast.', '10% के स्तंभ और 5% के आधे स्तंभ से जल्दी बना।'),
    () => tr('Build any percent from landmarks: 35% = 10% + 10% + 10% + 5%. 65% = 50% + 10% + 5%.',
        'कोई भी प्रतिशत निशानों से बनाओ: 35% = 10% + 10% + 10% + 5%। 65% = 50% + 10% + 5%।'),
    explore: exploreP3,
  ),
  'P4': LevelStory(
    () => tr('25% of the class is 10 children. 25% of the school is 200. How can 25% be both?',
        'कक्षा का 25% = 10 बच्चे। स्कूल का 25% = 200। 25% दोनों कैसे?'),
    () => tr('25% of 40 marbles came out as one of 4 equal groups.', '40 कंचों का 25% = 4 बराबर समूहों में से एक।'),
    () => tr('A percent of a quantity depends on the whole. 25% = 1/4, so 25% of 40 = 40 ÷ 4 = 10.',
        'किसी मात्रा का प्रतिशत पूरे पर निर्भर है। 25% = 1/4, तो 40 का 25% = 40 ÷ 4 = 10।'),
    explore: exploreP4,
  ),
  'M5': LevelStory(
    () => tr('A ₹250 toy is 10% off. The shopkeeper takes off ₹10. Is that right?', '₹250 के खिलौने पर 10% छूट। दुकानदार ₹10 घटाता है। क्या सही है?'),
    () => tr('10% of ₹250 is ₹25, not ₹10.', '₹250 का 10% = ₹25, ₹10 नहीं।'),
    () => tr('Discount = percent of the price. New price = price − discount. 10% off ₹250 = ₹250 − ₹25 = ₹225.',
        'छूट = कीमत का प्रतिशत। नई कीमत = कीमत − छूट। ₹250 पर 10% छूट = ₹250 − ₹25 = ₹225।'),
    explore: exploreM5,
  ),
  'P5': LevelStory(
    () => tr('Your phone shows 3 of 4 battery bars. What percent is left?', 'फ़ोन में 4 में से 3 बैटरी बार हैं। कितना प्रतिशत बचा?'),
    () => tr('Each bar was 25 out of 100, so 3 bars made 75%.', 'हर बार 100 में से 25 था, तो 3 बार = 75%।'),
    () => tr('To make a percent, scale to 100: 18/20 = 90/100 = 90%. 3/4 = 75/100 = 75%.',
        'प्रतिशत बनाने के लिए 100 तक बढ़ाओ: 18/20 = 90/100 = 90%। 3/4 = 75/100 = 75%।'),
    explore: exploreP5,
  ),
  'P6': LevelStory(
    () => tr('A coach says "give 110%!" Is more than 100% even possible?', 'कोच कहता है "110% दो!" क्या 100% से ज़्यादा भी हो सकता है?'),
    () => tr('One whole grid was 100%; the rest spilled into a second grid.', 'एक पूरी ग्रिड 100% थी; बाक़ी दूसरी ग्रिड में गया।'),
    () => tr('100% is one whole. More than 100% means more than one whole: 150% = 1½ wholes.',
        '100% एक पूरा है। 100% से ज़्यादा मतलब एक से ज़्यादा पूरे: 150% = 1½ पूरे।'),
    explore: exploreP6,
  ),
  'M6': LevelStory(
    () => tr('You keep ₹200 in a bank that adds 5% every year. How much after one year?', 'तुम ₹200 बैंक में रखते हो जो हर साल 5% जोड़ता है। एक साल बाद कितना?'),
    () => tr('5% of ₹200 is ₹10, added on top.', '₹200 का 5% = ₹10, ऊपर से जुड़ा।'),
    () => tr('Interest is a percent of what you saved, added to it. ₹200 + 5% = ₹200 + ₹10 = ₹210. Your piggy bank grows the same way!',
        'ब्याज तुम्हारी बचत का प्रतिशत है, जो उसमें जुड़ता है। ₹200 + 5% = ₹200 + ₹10 = ₹210। तुम्हारी गुल्लक भी ऐसे ही बढ़ती है!'),
    explore: exploreM6,
  ),
  'C1': LevelStory(
    () => tr('3 rotis for 4 children. Nobody gets a whole one. How much does each get?', '4 बच्चों के लिए 3 रोटियाँ। किसी को पूरी नहीं मिलती। हर एक को कितना?'),
    () => tr('Cutting each roti into 4 and giving one piece from each gave everyone 3/4.', 'हर रोटी को 4 में काटकर हर एक से एक टुकड़ा देने पर सबको 3/4 मिला।'),
    () => tr('A fraction is a division: 3/4 = 3 ÷ 4. The top is shared among the bottom.', 'भिन्न एक भाग है: 3/4 = 3 ÷ 4। ऊपर वाला नीचे वालों में बँटता है।'),
    explore: exploreC1,
  ),
  'C2': LevelStory(
    () => tr('A calculator shows 0.75 for 3/4. Where does 0.75 come from?', 'कैलकुलेटर 3/4 के लिए 0.75 दिखाता है। 0.75 कहाँ से आया?'),
    () => tr('Re-cutting quarters into hundredths gave 75 squares: 0.75.', 'चौथाई को सौवें में काटने से 75 खाने मिले: 0.75।'),
    () => tr('To turn a fraction into a decimal, re-cut it into 10 or 100 pieces: 3/4 = 75/100 = 0.75. If it never fits (1/3), the decimal never ends.',
        'भिन्न को दशमलव बनाने के लिए 10 या 100 में फिर काटो: 3/4 = 75/100 = 0.75। अगर कभी न बैठे (1/3), तो दशमलव कभी ख़त्म नहीं होता।'),
    explore: exploreC2,
  ),
  'C3': LevelStory(
    () => tr('Half, 0.5 and 50% — are these three different amounts?', 'आधा, 0.5 और 50% — क्या ये तीन अलग मात्राएँ हैं?'),
    () => tr('One shaded grid showed all three names at once.', 'एक रंगी ग्रिड ने तीनों नाम एक साथ दिखाए।'),
    () => tr('One amount, three names: 2/5 = 0.4 = 40%. Fraction → make it /100 → that is the percent and the decimal.',
        'एक मात्रा, तीन नाम: 2/5 = 0.4 = 40%। भिन्न → /100 बनाओ → वही प्रतिशत और दशमलव है।'),
    explore: exploreC3,
  ),
  'C4': LevelStory(
    () => tr('Which is the biggest slice of the same cake: 1/2, 0.45 or 40%?', 'एक ही केक का सबसे बड़ा टुकड़ा कौन: 1/2, 0.45 या 40%?'),
    () => tr('Shaded on the same grid, the biggest was easy to see.', 'एक ही ग्रिड पर रंगने से सबसे बड़ा साफ़ दिखा।'),
    () => tr('To compare different forms, write them all in one form first (percent is easiest), then compare.',
        'अलग रूपों की तुलना के लिए पहले सबको एक रूप में लिखो (प्रतिशत सबसे आसान), फिर तुलना करो।'),
    explore: exploreC4,
  ),
};
