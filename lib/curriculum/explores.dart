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

/// F1: four friends share a bar, but Riya's cut has one huge piece.
List<Question> exploreF1() => [
  Question(
    prompt: tr('This is Riya\'s cut. It has 4 pieces. Does each friend get one quarter?',
        'यह रिया का काटा हुआ है। इसमें 4 टुकड़े हैं। क्या हर दोस्त को एक चौथाई मिलता है?'),
    kind: QKind.choice,
    visual: BarsVisual(const [(Fraction.zero, 4)], unequal: const {0}),
    options: [
      tr('No: the pieces are not the same size', 'नहीं: टुकड़े एक जितने नहीं हैं'),
      tr('Yes: there are 4 pieces', 'हाँ: 4 टुकड़े हैं'),
    ],
    answer: 0,
    optionMc: const {1: 'MC12'},
    hints: [
      tr('Look at the size of each piece, not how many there are.', 'टुकड़ों की गिनती नहीं, हर टुकड़े का आकार देखो।'),
      tr('The friend with the big piece gets more.', 'बड़े टुकड़े वाले दोस्त को ज़्यादा मिलता है।'),
    ],
  ),
  Question(
    prompt: tr('Now you cut it fairly. Cut the bar into 4 equal pieces and shade one friend\'s share.',
        'अब तुम ठीक से काटो। पट्टी को 4 बराबर टुकड़ों में काटो और एक दोस्त का हिस्सा रंगो।'),
    kind: QKind.shadeBar,
    barCuts: const [0],
    barTargets: [Fraction(1, 4)],
    hints: [
      tr('Press + until the bar has 4 pieces.', '+ दबाओ जब तक पट्टी में 4 टुकड़े न हों।'),
      tr('Tap one piece.', 'एक टुकड़ा दबाओ।'),
    ],
    explain: tr('4 equal pieces: now each one really is a quarter, 1/4.', '4 बराबर टुकड़े: अब हर एक सच में चौथाई, 1/4, है।'),
  ),
];

/// F3: half and a quarter of a pizza are gone. How much more makes 1?
List<Question> exploreF3() => [
  Question(
    prompt: tr('Cut the pizza bar into quarters. Shade the half and the quarter that are gone.',
        'पिज़्ज़ा की पट्टी चौथाई में काटो। जो आधा और एक चौथाई चले गए, उन्हें रंगो।'),
    kind: QKind.shadeBar,
    barCuts: const [0],
    barTargets: [Fraction(3, 4)],
    hints: [
      tr('Cut the bar into 4. A half is 2 of those quarters.', 'पट्टी 4 में काटो। आधा उन चौथाई के 2 टुकड़े है।'),
      tr('2 quarters for the half, 1 more for the quarter: shade 3.', 'आधे के 2 चौथाई, चौथाई का 1 और: 3 रंगो।'),
    ],
    explain: tr('The half is 2 quarters. With 1 more quarter, 3 quarters are gone.', 'आधा = 2 चौथाई। 1 चौथाई और, तो 3 चौथाई गए।'),
  ),
  typed(
    tr('How much more makes the whole pizza? 1/2 + 1/4 + ? = 1', 'पूरा पिज़्ज़ा बनने के लिए और कितना? 1/2 + 1/4 + ? = 1'),
    Fraction(1, 4),
    forms: const {NumForm.fraction},
    visual: BarsVisual([(Fraction(3, 4), 4)]),
    hints: [
      tr('How many quarters are still empty?', 'कितने चौथाई अभी खाली हैं?'),
      tr('1 empty quarter: 1/4.', '1 खाली चौथाई: 1/4।'),
    ],
    explain: tr('1/2 + 1/4 + 1/4 = 1: all the pieces make one whole.', '1/2 + 1/4 + 1/4 = 1: सारे टुकड़े मिलकर एक पूरा।'),
  ),
];

/// F4: 3 of 8 slices of cake are eaten. How much is left?
List<Question> exploreF4() => [
  Question(
    prompt: tr('The cake is cut into 8 slices and 3 are eaten. Shade the slices left for the guests.',
        'केक 8 टुकड़ों में कटा है और 3 खा लिए। मेहमानों के लिए बचे टुकड़े रंगो।'),
    kind: QKind.shadeBar,
    barCuts: const [8],
    barTargets: [Fraction(5, 8)],
    hints: [
      tr('8 slices, 3 gone. How many are still there?', '8 टुकड़े, 3 गए। कितने बचे?'),
      tr('Shade 5 slices.', '5 टुकड़े रंगो।'),
    ],
  ),
  typed(
    tr('The whole cake is 8/8 and 3/8 is eaten. Take it away: 8/8 − 3/8 = ?', 'पूरा केक 8/8 है और 3/8 खा लिया। घटाओ: 8/8 − 3/8 = ?'),
    Fraction(5, 8),
    forms: const {NumForm.fraction},
    visual: BarsVisual([(Fraction(5, 8), 8)]),
    hints: [
      tr('Take 3 eighths away from 8 eighths.', '8 आठवें में से 3 आठवें हटाओ।'),
      tr('The slices are still eighths, so the denominator stays 8.', 'टुकड़े अब भी आठवें हैं, तो हर 8 ही रहता है।'),
    ],
    explain: tr('8/8 − 3/8 = 5/8: what is left = 1 − what is gone.', '8/8 − 3/8 = 5/8: बचा = 1 − गया।'),
  ),
];

/// F5: a recipe needs 5 quarter-cups of flour. More or less than 1 cup?
List<Question> exploreF5() => [
  Question(
    prompt: tr('Each small step on the line is a quarter-cup. Hop 5 steps from 0 and tap where you land.',
        'रेखा पर हर छोटा कदम एक चौथाई कप है। 0 से 5 कदम कूदो और जहाँ पहुँचो वहाँ दबाओ।'),
    kind: QKind.line,
    line: LineSpec(Fraction.zero, Fraction(2, 1), 8),
    lineTarget: Fraction(5, 4),
    hints: [
      tr('Each whole cup is cut into 4 quarters.', 'हर पूरा कप 4 चौथाई में कटा है।'),
      tr('Count 5 quarter steps from 0.', '0 से 5 चौथाई कदम गिनो।'),
    ],
  ),
  Question(
    prompt: tr('So is 5 quarter-cups more or less than one cup?', 'तो 5 चौथाई कप एक कप से ज़्यादा है या कम?'),
    kind: QKind.choice,
    visual: BarsVisual([(Fraction(5, 4), 4)]),
    options: [
      tr('More: 1 cup and 1/4 more', 'ज़्यादा: 1 कप और 1/4 और'),
      tr('Less: quarters are small', 'कम: चौथाई छोटे होते हैं'),
      tr('Exactly 1 cup', 'ठीक 1 कप'),
    ],
    answer: 0,
    optionMc: const {1: 'MC3', 2: 'MC3'},
    hints: [
      tr('4 quarters fill one cup.', '4 चौथाई से एक कप भरता है।'),
      tr('The 5th quarter spills into a second cup.', '5वाँ चौथाई दूसरे कप में जाता है।'),
    ],
    explain: tr('5/4 = 1 1/4: the numerator is bigger than the denominator, so it is more than 1.',
        '5/4 = 1 1/4: अंश हर से बड़ा है, तो यह 1 से ज़्यादा है।'),
  ),
];

/// F10: 40 marbles, and you get 1/4. Is that 1/4 of a marble?
List<Question> exploreF10() => [
  Question(
    prompt: tr('Share the 40 marbles into 4 equal groups, and take 1 group for you.',
        '40 कंचों को 4 बराबर समूहों में बाँटो, और अपने लिए 1 समूह लो।'),
    kind: QKind.counters,
    counters: 40,
    counterTarget: 10,
    hints: [
      tr('Make 4 equal groups.', '4 बराबर समूह बनाओ।'),
      tr('Each group has 40 ÷ 4 marbles. Take one.', 'हर समूह में 40 ÷ 4 कंचे हैं। एक लो।'),
    ],
  ),
  Question(
    prompt: tr('So what is 1/4 of 40 marbles?', 'तो 40 कंचों का 1/4 क्या है?'),
    kind: QKind.choice,
    visual: const CountersVisual(40, groups: 4, taken: 1),
    options: [
      tr('10 marbles', '10 कंचे'),
      tr('1/4 of a marble', 'एक कंचे का 1/4'),
      tr('4 marbles', '4 कंचे'),
    ],
    answer: 0,
    optionMc: const {1: 'MC11'},
    hints: [
      tr('1/4 means one of 4 equal groups.', '1/4 मतलब 4 बराबर समूहों में से एक।'),
      tr('Count the marbles in your group.', 'अपने समूह के कंचे गिनो।'),
    ],
    explain: tr('1/4 of 40 is one group of 4 equal groups: 40 ÷ 4 = 10 marbles.',
        '40 का 1/4 = 4 बराबर समूहों में से एक: 40 ÷ 4 = 10 कंचे।'),
  ),
];
