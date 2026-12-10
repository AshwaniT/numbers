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

// ------------------------------------------------------------- Decimals

Fraction _dec(int n, int places) => Fraction.decimal(n, places);

/// D1: a pencil is 7 small marks past 0, and 10 marks make 1 cm.
List<Question> exploreD1() => [
  Question(
    prompt: tr('This bar is 1 cm, cut into 10 small marks. Shade the 7 marks the pencil covers.',
        'यह पट्टी 1 सेमी है, 10 छोटे निशानों में कटी। पेंसिल जितने 7 निशान ढकती है, रंगो।'),
    kind: QKind.shadeBar,
    barCuts: const [10],
    barTargets: [_dec(7, 1)],
    readout: NumForm.decimal,
    hints: [
      tr('Each mark is one tenth of a cm.', 'हर निशान एक सेमी का दसवाँ भाग है।'),
      tr('Tap 7 pieces.', '7 टुकड़े दबाओ।'),
    ],
  ),
  Question(
    prompt: tr('So how long is the pencil?', 'तो पेंसिल कितनी लंबी है?'),
    kind: QKind.choice,
    visual: BarsVisual([(_dec(7, 1), 10)]),
    options: ['0.7 cm', '7 cm', '0.07 cm'],
    answer: 0,
    hints: [
      tr('It is less than 1 cm: only 7 of the 10 marks.', 'यह 1 सेमी से कम है: 10 में से सिर्फ़ 7 निशान।'),
      tr('7 tenths is written 0.7.', '7 दसवें = 0.7।'),
    ],
    explain: tr('7 tenths of a cm = 0.7 cm. The first place after the point counts tenths.',
        '7 दसवें सेमी = 0.7 सेमी। बिंदु के बाद पहला स्थान दसवें गिनता है।'),
  ),
];

/// D2: the shop is 3.12 km away. About 3 km or about 12 km?
List<Question> exploreD2() => [
  Question(
    prompt: tr('Put 3.12 on the line. Tap between 3 and 4 to zoom in, then between 3.1 and 3.2.',
        'रेखा पर 3.12 रखो। 3 और 4 के बीच दबाकर ज़ूम करो, फिर 3.1 और 3.2 के बीच।'),
    kind: QKind.line,
    line: LineSpec(Fraction.zero, Fraction(5, 1), 5, zoom: true, labels: NumForm.decimal),
    lineTarget: _dec(312, 2),
    readout: NumForm.decimal,
    hints: [
      tr('3.12 is between 3 and 4. Zoom in there first.', '3.12, 3 और 4 के बीच है। पहले वहाँ ज़ूम करो।'),
      tr('Then zoom between 3.1 and 3.2 and count 2 small steps.', 'फिर 3.1 और 3.2 के बीच ज़ूम करो और 2 छोटे कदम गिनो।'),
    ],
  ),
  Question(
    prompt: tr('So is the shop about 3 km or about 12 km away?', 'तो दुकान लगभग 3 किमी दूर है या 12 किमी?'),
    kind: QKind.choice,
    visual: LineVisual(Fraction(3, 1), Fraction(4, 1), 10, [(_dec(312, 2), '3.12')]),
    options: [tr('About 3 km', 'लगभग 3 किमी'), tr('About 12 km', 'लगभग 12 किमी')],
    answer: 0,
    optionMc: const {1: 'MC5'},
    hints: [
      tr('3.12 sat just past 3, before 4.', '3.12 बस 3 से थोड़ा आगे था, 4 से पहले।'),
      tr('The 12 after the point is a part of one more km, not 12 km.', 'बिंदु के बाद का 12 एक और किमी का भाग है, 12 किमी नहीं।'),
    ],
    explain: tr('3.12 = 3 whole km and a small part of the next one.', '3.12 = 3 पूरे किमी और अगले का छोटा भाग।'),
  ),
];

/// D3: tenths are too big to show 45 parts of 100.
List<Question> exploreD3() => [
  Question(
    prompt: tr('The grid cuts every tenth (a column) into 10 squares. Shade 45 squares of the 100.',
        'ग्रिड हर दसवें (एक स्तंभ) को 10 खानों में काटता है। 100 में से 45 खाने रंगो।'),
    kind: QKind.shadeGrid,
    gridTarget: 45,
    readout: NumForm.decimal,
    hints: [
      tr('Shade 4 full columns: that is 40.', '4 पूरे स्तंभ रंगो: वह 40 है।'),
      tr('Then 5 more squares.', 'फिर 5 खाने और।'),
    ],
  ),
  Question(
    prompt: tr('Each square is one hundredth. How do we write 45 hundredths?', 'हर खाना एक सौवाँ है। 45 सौवें कैसे लिखें?'),
    kind: QKind.choice,
    visual: const GridVisual([45]),
    options: ['0.45', '4.5', '0.045'],
    answer: 0,
    hints: [
      tr('It is less than 1 whole grid.', 'यह 1 पूरे ग्रिड से कम है।'),
      tr('4 tenths (columns) and 5 hundredths (squares).', '4 दसवें (स्तंभ) और 5 सौवें (खाने)।'),
    ],
    explain: tr('0.45 = 4 tenths and 5 hundredths. The second place after the point counts hundredths.',
        '0.45 = 4 दसवें और 5 सौवें। बिंदु के बाद दूसरा स्थान सौवें गिनता है।'),
  ),
  Question(
    prompt: tr('Which one is only 7 squares?', 'कौन-सा सिर्फ़ 7 खाने है?'),
    kind: QKind.choice,
    visual: const GridVisual([70, 7], labels: ['?', '?']),
    options: ['0.07', '0.7'],
    answer: 0,
    hints: [
      tr('0.7 is 7 tenths: 7 whole columns.', '0.7 = 7 दसवें: 7 पूरे स्तंभ।'),
      tr('7 hundredths needs a 0 in the tenths place.', '7 सौवें में दसवें के स्थान पर 0 चाहिए।'),
    ],
    proof: const GridVisual([70, 7], labels: ['0.7', '0.07']),
  ),
];

/// D4: a bowler is 0.125 seconds faster. How small is that?
List<Question> exploreD4() => [
  Question(
    prompt: tr('Find 0.125 on the line. Zoom in twice: first between 0.1 and 0.2, then between 0.12 and 0.13.',
        'रेखा पर 0.125 ढूँढो। दो बार ज़ूम करो: पहले 0.1 और 0.2 के बीच, फिर 0.12 और 0.13 के बीच।'),
    kind: QKind.line,
    line: const LineSpec(Fraction.zero, Fraction.one, 10, zoom: true, labels: NumForm.decimal),
    lineTarget: _dec(125, 3),
    readout: NumForm.decimal,
    hints: [
      tr('0.125 starts with 1 tenth: zoom between 0.1 and 0.2.', '0.125 में 1 दसवाँ है: 0.1 और 0.2 के बीच ज़ूम करो।'),
      tr('Then 2 hundredths: zoom between 0.12 and 0.13 and go halfway.', 'फिर 2 सौवें: 0.12 और 0.13 के बीच ज़ूम करो और बीच तक जाओ।'),
    ],
  ),
  Question(
    prompt: tr('Which is smaller: 0.125 or 0.13?', 'कौन छोटा है: 0.125 या 0.13?'),
    kind: QKind.choice,
    options: ['0.125', '0.13', tr('They are equal', 'दोनों बराबर')],
    answer: 0,
    optionMc: const {1: 'MC4'},
    hints: [
      tr('Both have 1 tenth. Compare the hundredths: 2 or 3?', 'दोनों में 1 दसवाँ है। सौवें मिलाओ: 2 या 3?'),
      tr('Write both with 3 digits: 0.125 and 0.130.', 'दोनों 3 अंकों में लिखो: 0.125 और 0.130।'),
    ],
    proof: LineVisual(_dec(12, 2), _dec(13, 2), 10, [(_dec(125, 3), '0.125'), (_dec(13, 2), '0.13')]),
    explain: tr('0.125 = 125 thousandths, less than 0.130 = 130 thousandths. A longer decimal is not a bigger one.',
        '0.125 = 125 हज़ारवें, जो 0.130 = 130 हज़ारवें से कम है। लंबा दशमलव बड़ा नहीं होता।'),
  ),
];

/// D5: Aman says 0.45 m is longer than 0.5 m because 45 > 5.
List<Question> exploreD5() => [
  Question(
    prompt: tr('Shade 0.5 on the grid.', 'ग्रिड पर 0.5 रंगो।'),
    kind: QKind.shadeGrid,
    gridTarget: 50,
    readout: NumForm.decimal,
    hints: [
      tr('0.5 is 5 tenths: 5 columns.', '0.5 = 5 दसवें: 5 स्तंभ।'),
      tr('Each column is 10 squares.', 'हर स्तंभ 10 खाने।'),
    ],
  ),
  Question(
    prompt: tr('Now shade 0.45.', 'अब 0.45 रंगो।'),
    kind: QKind.shadeGrid,
    gridTarget: 45,
    readout: NumForm.decimal,
    hints: [
      tr('4 columns and 5 more squares.', '4 स्तंभ और 5 खाने।'),
      tr('That is 45 squares.', 'यह 45 खाने हैं।'),
    ],
  ),
  Question(
    prompt: tr('Aman says 0.45 m is longer than 0.5 m. Is he right?', 'अमन कहता है 0.45 मी, 0.5 मी से लंबा है। क्या वह सही है?'),
    kind: QKind.choice,
    visual: const GridVisual([50, 45], labels: ['0.5', '0.45']),
    options: [
      tr('No: 0.5 is 50 squares, more than 45', 'नहीं: 0.5 = 50 खाने, 45 से ज़्यादा'),
      tr('Yes: 45 is bigger than 5', 'हाँ: 45, 5 से बड़ा है'),
      tr('They are equal', 'दोनों बराबर'),
    ],
    answer: 0,
    optionMc: const {1: 'MC4'},
    hints: [
      tr('Count the squares on each grid.', 'हर ग्रिड के खाने गिनो।'),
      tr('0.5 = 0.50: write both with 2 places.', '0.5 = 0.50: दोनों 2 स्थानों में लिखो।'),
    ],
    explain: tr('0.50 > 0.45. Compare tenths first: 5 tenths beats 4 tenths.', '0.50 > 0.45। पहले दसवें मिलाओ: 5 दसवें, 4 दसवें से ज़्यादा।'),
  ),
];

/// D6: 0.6 L + 0.5 L. A friend says 0.11 L.
List<Question> exploreD6() => [
  Question(
    prompt: tr('Shade 0.6 for the first jug, then 0.5 more for the second. Use both grids if it does not fit.',
        'पहले जग का 0.6 रंगो, फिर दूसरे का 0.5 और। न समाए तो दोनों ग्रिड लो।'),
    kind: QKind.shadeGrid,
    gridTarget: 110,
    grids: 2,
    readout: NumForm.decimal,
    hints: [
      tr('That is 6 columns and then 5 more: 11 columns.', 'यह 6 स्तंभ और फिर 5 और: 11 स्तंभ।'),
      tr('Fill the first grid (10 columns), then 1 column on the second.', 'पहला ग्रिड भरो (10 स्तंभ), फिर दूसरे पर 1 स्तंभ।'),
    ],
    explain: tr('10 tenths filled a whole grid, and 1 tenth spilled over.', '10 दसवों से एक पूरा ग्रिड भरा, और 1 दसवाँ बाहर गया।'),
  ),
  Question(
    prompt: tr('Your friend said 0.6 + 0.5 = 0.11 L. How much juice is there really?', 'दोस्त ने कहा 0.6 + 0.5 = 0.11 ली। असल में कितना जूस है?'),
    kind: QKind.choice,
    visual: const GridVisual([100, 10], labels: ['1', '0.1']),
    options: ['1.1 L', '0.11 L', '11 L'],
    answer: 0,
    optionMc: const {1: 'MC6'},
    hints: [
      tr('One whole grid and one more column.', 'एक पूरा ग्रिड और एक स्तंभ।'),
      tr('11 tenths = 1 whole and 1 tenth.', '11 दसवें = 1 पूरा और 1 दसवाँ।'),
    ],
    explain: tr('0.6 + 0.5 = 1.1 L, more than either jug. 0.11 L would be less than both!',
        '0.6 + 0.5 = 1.1 ली, दोनों जग से ज़्यादा। 0.11 ली तो दोनों से कम होता!'),
  ),
];

/// D7: one notebook is ₹3.60. 10 cost? A friend says ₹3.600.
List<Question> exploreD7() => [
  Question(
    prompt: tr('A friend just added a zero: ₹3.60 became ₹3.600 for 10 notebooks. Does adding a zero after the point change the amount?',
        'दोस्त ने बस एक शून्य लगा दिया: 10 कॉपियों के लिए ₹3.60 बना ₹3.600। क्या बिंदु के बाद शून्य लगाने से राशि बदलती है?'),
    kind: QKind.choice,
    visual: const PlaceVisual(['3.6', '3.60'], labels: ['3.6', '3.60']),
    options: [
      tr('No: zeros after the last digit change nothing', 'नहीं: आख़िरी अंक के बाद शून्य से कुछ नहीं बदलता'),
      tr('Yes: it is 10 times more', 'हाँ: यह 10 गुना है'),
    ],
    answer: 0,
    optionMc: const {1: 'MC7'},
    hints: [
      tr('Look at each place: are the digits in the same places?', 'हर स्थान देखो: क्या अंक उन्हीं स्थानों पर हैं?'),
      tr('Both rows have 3 ones and 6 tenths.', 'दोनों पंक्तियों में 3 इकाई और 6 दसवें।'),
    ],
    explain: tr('3.6 = 3.60 = 3.600. Adding a zero did not make it 10 times bigger.', '3.6 = 3.60 = 3.600। शून्य जोड़ने से यह 10 गुना नहीं हुआ।'),
  ),
  typed(
    tr('Each digit slides one place left. 3.6 × 10 = ?', 'हर अंक एक स्थान बाएँ खिसकता है। 3.6 × 10 = ?'),
    Fraction(36, 1),
    forms: const {NumForm.whole, NumForm.decimal},
    mc: {_dec(36, 1): 'MC7'},
    visual: const PlaceVisual(['3.6']),
    hints: [
      tr('The 3 ones become 3 tens; the 6 tenths become 6 ones.', '3 इकाई 3 दहाई बनती हैं; 6 दसवें 6 इकाई।'),
      tr('10 notebooks at ₹3.60 is more than ₹30.', '₹3.60 की 10 कॉपियाँ ₹30 से ज़्यादा हैं।'),
    ],
    proof: const PlaceVisual(['3.6', '36'], labels: ['3.6', '3.6 × 10']),
    explain: tr('3.6 × 10 = 36, so 10 notebooks cost ₹36.', '3.6 × 10 = 36, तो 10 कॉपियाँ ₹36 की।'),
  ),
];

/// D8: the scale says 2.76 kg. What do we tell Grandma?
List<Question> exploreD8() => [
  Question(
    prompt: tr('This line is zoomed in between 2.7 and 2.8. Put 2.76 on it.', 'यह रेखा 2.7 और 2.8 के बीच ज़ूम की हुई है। इस पर 2.76 रखो।'),
    kind: QKind.line,
    line: LineSpec(_dec(27, 1), _dec(28, 1), 10, labels: NumForm.decimal),
    lineTarget: _dec(276, 2),
    readout: NumForm.decimal,
    hints: [
      tr('Each small step is 0.01.', 'हर छोटा कदम 0.01 है।'),
      tr('Count 6 steps past 2.7.', '2.7 के बाद 6 कदम गिनो।'),
    ],
  ),
  Question(
    prompt: tr('Is 2.76 nearer to 2.7 or to 2.8?', '2.76, 2.7 के पास है या 2.8 के?'),
    kind: QKind.choice,
    visual: LineVisual(_dec(27, 1), _dec(28, 1), 10, [(_dec(276, 2), '2.76')]),
    options: ['2.8', '2.7'],
    answer: 0,
    hints: [
      tr('2.75 is exactly halfway.', '2.75 ठीक बीच में है।'),
      tr('2.76 is past halfway.', '2.76 बीच से आगे है।'),
    ],
    explain: tr('2.76 rounds to 2.8: 6 hundredths is past halfway, so it goes up.', '2.76 का पूर्णांकन 2.8: 6 सौवें बीच से आगे, तो ऊपर।'),
  ),
  Question(
    prompt: tr('Grandma wants a whole number. About how many kg?', 'दादी को पूरी संख्या चाहिए। लगभग कितने किग्रा?'),
    kind: QKind.choice,
    visual: LineVisual(Fraction(2, 1), Fraction(3, 1), 10, [(_dec(276, 2), '2.76')]),
    options: [tr('About 3 kg', 'लगभग 3 किग्रा'), tr('About 2 kg', 'लगभग 2 किग्रा')],
    answer: 0,
    hints: [
      tr('Is 2.76 nearer to 2 or to 3?', '2.76, 2 के पास है या 3 के?'),
      tr('7 tenths is past halfway (5 tenths).', '7 दसवें बीच (5 दसवें) से आगे है।'),
    ],
    explain: tr('2.76 kg is about 3 kg. Just dropping the decimals (2 kg) is not rounding.',
        '2.76 किग्रा लगभग 3 किग्रा है। दशमलव हटा देना (2 किग्रा) पूर्णांकन नहीं है।'),
  ),
];
