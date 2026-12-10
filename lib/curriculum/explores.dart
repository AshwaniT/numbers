import '../l10n/lang.dart';
import '../model/fraction.dart';
import 'generators.dart';
import 'level.dart';

List<String> _topBottom() => [tr('Top', 'ऊपर'), tr('Bottom', 'नीचे')];

/// Try-it steps made for each level's own problem. The child works the
/// problem on the tool first, then answers it, before any rule is given.

/// F6: 1/3 or 1/8 of a pizza? Aman says 1/8 because 8 is bigger.
List<Question> exploreF6() => [
  Question(
    prompt: tr('Cut the top bar into 3 and the bottom bar into 8. Shade 1 piece of each.',
        'ऊपर की पट्टी 3 में और नीचे की 8 में काटो। हर एक का 1 टुकड़ा रंगो।'),
    kind: QKind.shadeBar,
    barCuts: const [0, 0],
    barTargets: [Fraction(1, 3), Fraction(1, 8)],
    barLabels: _topBottom(),
    hints: [
      tr('Press + under each bar to cut it: 3 pieces on top, 8 below.', 'हर पट्टी के नीचे + दबाओ: ऊपर 3 टुकड़े, नीचे 8।'),
      tr('Now tap one piece on each bar.', 'अब हर पट्टी का एक टुकड़ा दबाओ।'),
    ],
  ),
  Question(
    prompt: tr('Aman says 1/8 is bigger because 8 is bigger. Which piece of pizza is bigger?',
        'अमन कहता है 1/8 बड़ा है क्योंकि 8 बड़ा है। पिज़्ज़ा का कौन-सा टुकड़ा बड़ा है?'),
    kind: QKind.choice,
    visual: BarsVisual([(Fraction(1, 3), 3), (Fraction(1, 8), 8)], labels: const ['1/3', '1/8']),
    options: ['1/3', '1/8', tr('They are equal', 'दोनों बराबर')],
    answer: 0,
    optionMc: const {1: 'MC1', 2: 'MC13'},
    hints: [
      tr('Compare the shaded parts, not the numbers 3 and 8.', 'रंगे भाग देखो, 3 और 8 संख्याएँ नहीं।'),
      tr('Cutting into 8 makes many small pieces. Cutting into 3 makes a few big ones.', '8 में काटने से बहुत छोटे टुकड़े बनते हैं, 3 में काटने से कम पर बड़े।'),
    ],
    proof: BarsVisual([(Fraction(1, 3), 3), (Fraction(1, 8), 8)], labels: const ['1/3', '1/8']),
  ),
];

/// F7: Riya ate 2/4, Aman ate 1/2. Aman says he ate more.
List<Question> exploreF7() => [
  Question(
    prompt: tr('Riya cut her bar into 4 and ate 2 pieces. Aman cut his into 2 and ate 1. Cut and shade both bars.',
        'रिया ने पट्टी 4 में काटी और 2 टुकड़े खाए। अमन ने 2 में काटी और 1 खाया। दोनों पट्टियाँ काटो और रंगो।'),
    kind: QKind.shadeBar,
    barCuts: const [0, 0],
    barTargets: [Fraction(2, 4), Fraction(1, 2)],
    barLabels: [tr('Riya', 'रिया'), tr('Aman', 'अमन')],
    hints: [
      tr('Riya\'s bar needs 4 pieces, Aman\'s needs 2.', 'रिया की पट्टी में 4 टुकड़े, अमन की में 2।'),
      tr('Shade 2 of Riya\'s pieces and 1 of Aman\'s.', 'रिया के 2 टुकड़े और अमन का 1 रंगो।'),
    ],
  ),
  Question(
    prompt: tr('Aman says he ate more. Did he?', 'अमन कहता है उसने ज़्यादा खाया। क्या सच है?'),
    kind: QKind.choice,
    visual: BarsVisual([(Fraction(2, 4), 4), (Fraction(1, 2), 2)], labels: [tr('Riya', 'रिया'), tr('Aman', 'अमन')]),
    options: [
      tr('No, they ate the same', 'नहीं, दोनों ने बराबर खाया'),
      tr('Yes, Aman ate more', 'हाँ, अमन ने ज़्यादा खाया'),
      tr('No, Riya ate more: 2 is more than 1', 'नहीं, रिया ने ज़्यादा: 2, 1 से ज़्यादा है'),
    ],
    answer: 0,
    optionMc: const {2: 'MC13'},
    hints: [
      tr('Look where each shaded part ends.', 'देखो हर रंगा भाग कहाँ खत्म होता है।'),
      tr('Riya has twice as many pieces, but each is half the size.', 'रिया के टुकड़े दोगुने हैं, पर हर एक आधा।'),
    ],
    proof: BarsVisual([(Fraction(2, 4), 4), (Fraction(1, 2), 2)], labels: const ['2/4', '1/2']),
  ),
];

/// F8: 1/3 and 1/4 must be in matching pieces before they go together.
List<Question> exploreF8() => [
  Question(
    prompt: tr('You have 1/3, your friend has 1/4. Split the pieces of both bars until the lines meet.',
        'तुम्हारे पास 1/3, दोस्त के पास 1/4। दोनों पट्टियों के टुकड़े तब तक काटो जब तक रेखाएँ मिल न जाएँ।'),
    kind: QKind.recut,
    barCuts: const [3, 4],
    barStart: [Fraction(1, 3), Fraction(1, 4)],
    canSplit: true,
    hints: [
      tr('Split the thirds ×2 and ×2 again, and the quarters ×3.', 'तिहाई को ×2 और फिर ×2, और चौथाई को ×3 करो।'),
      tr('Both bars need 12 pieces.', 'दोनों पट्टियों में 12 टुकड़े चाहिए।'),
    ],
    explain: tr('12 is the first number both 3 and 4 reach, like the frogs! Both bars now have the denominator 12.',
        '12 पहली संख्या है जहाँ 3 और 4 दोनों पहुँचते हैं, मेंढकों जैसा! अब दोनों पट्टियों का हर 12 है।'),
  ),
  Question(
    prompt: tr('Now both bars are in twelfths. How many twelfths is each?', 'अब दोनों पट्टियाँ बारहवें में हैं। हर एक कितने बारहवें है?'),
    kind: QKind.choice,
    visual: BarsVisual([(Fraction(1, 3), 12), (Fraction(1, 4), 12)], labels: const ['1/3', '1/4']),
    options: [
      tr('1/3 = 4/12 and 1/4 = 3/12', '1/3 = 4/12 और 1/4 = 3/12'),
      tr('1/3 = 1/12 and 1/4 = 1/12', '1/3 = 1/12 और 1/4 = 1/12'),
      tr('1/3 = 3/12 and 1/4 = 4/12', '1/3 = 3/12 और 1/4 = 4/12'),
    ],
    answer: 0,
    hints: [
      tr('Count the shaded small pieces on each bar.', 'हर पट्टी पर रंगे छोटे टुकड़े गिनो।'),
      tr('Each third became 4 twelfths; each quarter became 3.', 'हर तिहाई 4 बारहवें बनी; हर चौथाई 3।'),
    ],
  ),
];

/// F9: a friend says 1/3 + 1/4 = 2/7.
List<Question> exploreF9() => [
  Question(
    prompt: tr('Is 2/7 even as big as 1/3? Shade 1/3 on the top bar and 2/7 on the bottom bar.',
        'क्या 2/7, 1/3 जितना भी है? ऊपर की पट्टी पर 1/3 और नीचे की पर 2/7 रंगो।'),
    kind: QKind.shadeBar,
    barCuts: const [0, 0],
    barTargets: [Fraction(1, 3), Fraction(2, 7)],
    barLabels: _topBottom(),
    hints: [
      tr('Cut the top bar into 3 and the bottom into 7.', 'ऊपर की पट्टी 3 में, नीचे की 7 में काटो।'),
      tr('Shade 1 piece on top and 2 below.', 'ऊपर 1 टुकड़ा और नीचे 2 रंगो।'),
    ],
    explain: tr('2/7 is less than 1/3 alone, so 1/3 + 1/4 can\'t be 2/7!',
        '2/7 तो अकेले 1/3 से भी कम है, तो 1/3 + 1/4, 2/7 नहीं हो सकता!'),
  ),
  Question(
    prompt: tr('The pieces were different sizes. Re-cut both bars until the lines meet.',
        'टुकड़े अलग आकार के थे। दोनों पट्टियाँ रेखाएँ मिलने तक फिर काटो।'),
    kind: QKind.recut,
    barCuts: const [3, 4],
    barStart: [Fraction(1, 3), Fraction(1, 4)],
    canSplit: true,
    hints: [
      tr('Thirds and quarters meet at twelfths.', 'तिहाई और चौथाई बारहवें पर मिलते हैं।'),
      tr('Both bars need 12 pieces.', 'दोनों पट्टियों में 12 टुकड़े चाहिए।'),
    ],
  ),
  typed(
    tr('Now they are the same piece size. 4/12 + 3/12 = ?', 'अब टुकड़े एक जैसे हैं। 4/12 + 3/12 = ?'),
    Fraction(7, 12),
    forms: const {NumForm.fraction},
    mc: {Fraction(2, 7): 'MC2', Fraction(7, 24): 'MC2'},
    visual: BarsVisual([(Fraction(4, 12), 12), (Fraction(3, 12), 12)], labels: const ['1/3', '1/4']),
    hints: [
      tr('Count the twelfths: 4 + 3.', 'बारहवें गिनो: 4 + 3।'),
      tr('The pieces are still twelfths, so the denominator stays 12.', 'टुकड़े अब भी बारहवें हैं, तो हर 12 ही रहता है।'),
    ],
    explain: '1/3 + 1/4 = 4/12 + 3/12 = 7/12',
  ),
];
