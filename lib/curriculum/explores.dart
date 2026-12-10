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

// -------------------------------------------------------------- Percent

/// P1: Riya 18 of 20, Aman 40 of 50. Different totals: who did better?
List<Question> exploreP1() => [
  Question(
    prompt: tr('Riya scored 18 out of 20. Each of her 20 marks is worth 5 squares of the 100. Shade her score.',
        'रिया ने 20 में से 18 पाए। उसका हर अंक 100 में से 5 खानों के बराबर है। उसका स्कोर रंगो।'),
    kind: QKind.shadeGrid,
    gridTarget: 90,
    readout: NumForm.percent,
    hints: [
      tr('18 marks × 5 squares each.', '18 अंक × हर एक के 5 खाने।'),
      tr('That is 90 squares: 9 columns.', 'यह 90 खाने हैं: 9 स्तंभ।'),
    ],
  ),
  Question(
    prompt: tr('Aman scored 40 out of 50. Each of his 50 marks is worth 2 squares. Shade his score.',
        'अमन ने 50 में से 40 पाए। उसका हर अंक 2 खानों के बराबर है। उसका स्कोर रंगो।'),
    kind: QKind.shadeGrid,
    gridTarget: 80,
    readout: NumForm.percent,
    hints: [
      tr('40 marks × 2 squares each.', '40 अंक × हर एक के 2 खाने।'),
      tr('That is 80 squares: 8 columns.', 'यह 80 खाने हैं: 8 स्तंभ।'),
    ],
  ),
  Question(
    prompt: tr('Now both scores are out of 100. Who did better?', 'अब दोनों स्कोर 100 में से हैं। किसने बेहतर किया?'),
    kind: QKind.choice,
    visual: GridVisual([90, 80], labels: [tr('Riya', 'रिया'), tr('Aman', 'अमन')]),
    options: [
      tr('Riya: 90 out of 100 beats 80', 'रिया: 100 में से 90, 80 से ज़्यादा'),
      tr('Aman: he got 40 marks, Riya only 18', 'अमन: उसके 40 अंक, रिया के सिर्फ़ 18'),
      tr('They did the same', 'दोनों बराबर'),
    ],
    answer: 0,
    hints: [
      tr('Count the shaded squares on each grid.', 'हर ग्रिड के रंगे खाने गिनो।'),
      tr('Aman had more marks, but his test had more marks too.', 'अमन के अंक ज़्यादा, पर उसकी परीक्षा भी बड़ी थी।'),
    ],
    explain: tr('Riya got 90% and Aman 80%. Out of 100, the totals are the same, so we can compare.',
        'रिया 90%, अमन 80%। 100 में से कुल बराबर है, इसलिए तुलना हो सकती है।'),
  ),
];

/// P2: a sale sign says 50% off. How much is that?
List<Question> exploreP2() => [
  Question(
    prompt: tr('Shade 50% of the grid. How much of the grid is it?', 'ग्रिड का 50% रंगो। ग्रिड का कितना हिस्सा है?'),
    kind: QKind.shadeGrid,
    gridTarget: 50,
    readout: NumForm.percent,
    hints: [
      tr('50% is 50 squares of 100.', '50% = 100 में से 50 खाने।'),
      tr('That is 5 of the 10 columns.', 'यह 10 में से 5 स्तंभ है।'),
    ],
    explain: tr('50 of 100 squares is exactly half the grid.', '100 में से 50 खाने ठीक आधी ग्रिड है।'),
  ),
  Question(
    prompt: tr('Now shade 10%.', 'अब 10% रंगो।'),
    kind: QKind.shadeGrid,
    gridTarget: 10,
    readout: NumForm.percent,
    hints: [
      tr('10% is 10 squares.', '10% = 10 खाने।'),
      tr('That is one full column.', 'यानी एक पूरा स्तंभ।'),
    ],
    explain: tr('10% is one column: a tenth of the grid.', '10% एक स्तंभ है: ग्रिड का दसवाँ हिस्सा।'),
  ),
  Question(
    prompt: tr('A ₹400 shirt is 50% off. How much comes off?', '₹400 की कमीज़ पर 50% छूट। कितना कम होगा?'),
    kind: QKind.choice,
    visual: const MoneyVisual(tags: [('50% off', 40000)]),
    options: ['₹200', '₹50', '₹350'],
    answer: 0,
    optionMc: const {1: 'MC9'},
    hints: [
      tr('50% is half of the whole.', '50% पूरे का आधा है।'),
      tr('Half of ₹400?', '₹400 का आधा?'),
    ],
    explain: tr('50% is half, so half of ₹400 comes off: ₹200.', '50% आधा है, तो ₹400 का आधा कम होगा: ₹200।'),
  ),
];

/// P3: 35% quickly, in your head.
List<Question> exploreP3() => [
  Question(
    prompt: tr('Build 35%: shade 3 columns of 10%, then half a column for 5%.', '35% बनाओ: 10% के 3 स्तंभ रंगो, फिर 5% के लिए आधा स्तंभ।'),
    kind: QKind.shadeGrid,
    gridTarget: 35,
    readout: NumForm.percent,
    hints: [
      tr('Use the "10 at a time" button for the columns.', 'स्तंभों के लिए "10 एक साथ" बटन लो।'),
      tr('3 columns is 30. 5 more squares make 35.', '3 स्तंभ = 30। 5 खाने और = 35।'),
    ],
    explain: tr('35% = 10% + 10% + 10% + 5%.', '35% = 10% + 10% + 10% + 5%।'),
  ),
  typed(
    tr('10% of ₹200 is ₹20, and 5% is half of that. So 35% of ₹200 = ?', '₹200 का 10% = ₹20, और 5% उसका आधा। तो ₹200 का 35% = ?'),
    Fraction(70, 1),
    prefix: '₹',
    mc: {Fraction(35, 1): 'MC9'},
    visual: const GridVisual([35]),
    hints: [
      tr('3 lots of 10%: ₹20 + ₹20 + ₹20.', '10% के 3 गुना: ₹20 + ₹20 + ₹20।'),
      tr('5% is ₹10. Add it on.', '5% = ₹10। उसे जोड़ो।'),
    ],
    explain: tr('₹20 + ₹20 + ₹20 + ₹10 = ₹70. No counting squares needed!', '₹20 + ₹20 + ₹20 + ₹10 = ₹70। खाने गिनने की ज़रूरत नहीं!'),
  ),
];

/// P4: 25% of the class is 10, 25% of the school is 200.
List<Question> exploreP4() => [
  Question(
    prompt: tr('The class has 40 children. 25% is one of 4 equal groups. Find 25% of the class.',
        'कक्षा में 40 बच्चे हैं। 25% = 4 बराबर समूहों में से एक। कक्षा का 25% निकालो।'),
    kind: QKind.counters,
    counters: 40,
    counterTarget: 10,
    hints: [
      tr('Make 4 equal groups.', '4 बराबर समूह बनाओ।'),
      tr('Take 1 group: 40 ÷ 4.', '1 समूह लो: 40 ÷ 4।'),
    ],
  ),
  Question(
    prompt: tr('The school has 800 children. Is 25% of the school also 10 children?', 'स्कूल में 800 बच्चे हैं। क्या स्कूल का 25% भी 10 बच्चे हैं?'),
    kind: QKind.choice,
    proof: BarsVisual([(Fraction(1, 4), 4), (Fraction(1, 4), 4)], labels: [tr('Class: 40', 'कक्षा: 40'), tr('School: 800', 'स्कूल: 800')], widths: const [0.2, 1]),
    options: [
      tr('No: 25% of 800 is 200', 'नहीं: 800 का 25% = 200'),
      tr('Yes: 25% is always 10', 'हाँ: 25% हमेशा 10 है'),
    ],
    answer: 0,
    optionMc: const {1: 'MC9'},
    hints: [
      tr('25% is a quarter of the whole. Which whole?', '25% पूरे का चौथाई है। कौन सा पूरा?'),
      tr('800 ÷ 4 = ?', '800 ÷ 4 = ?'),
    ],
    explain: tr('25% is a quarter of whatever the whole is. A quarter of 40 is 10; a quarter of 800 is 200.',
        '25% पूरे का चौथाई है, पूरा चाहे जो हो। 40 का चौथाई 10; 800 का चौथाई 200।'),
  ),
];

/// M5: a ₹250 toy is 10% off; the shopkeeper takes off ₹10.
List<Question> exploreM5() => [
  Question(
    prompt: tr('The whole grid is the ₹250 price. Shade 10% of it.', 'पूरी ग्रिड ₹250 की कीमत है। उसका 10% रंगो।'),
    kind: QKind.shadeGrid,
    gridTarget: 10,
    readout: NumForm.percent,
    hints: [
      tr('10% is one column.', '10% एक स्तंभ है।'),
      tr('That is 1 of 10 equal columns.', 'यह 10 बराबर स्तंभों में से 1 है।'),
    ],
    explain: tr('One column is a tenth of the grid, so 10% is a tenth of the price.', 'एक स्तंभ ग्रिड का दसवाँ है, तो 10% कीमत का दसवाँ है।'),
  ),
  Question(
    prompt: tr('The shopkeeper took off ₹10. Is that right?', 'दुकानदार ने ₹10 घटाए। क्या यह सही है?'),
    kind: QKind.choice,
    visual: const MoneyVisual(tags: [('10% off', 25000)]),
    options: [
      tr('No: 10% of ₹250 is ₹25', 'नहीं: ₹250 का 10% = ₹25'),
      tr('Yes: 10% means ₹10', 'हाँ: 10% मतलब ₹10'),
    ],
    answer: 0,
    optionMc: const {1: 'MC9'},
    hints: [
      tr('10% is a tenth of the price.', '10% कीमत का दसवाँ है।'),
      tr('₹250 ÷ 10 = ?', '₹250 ÷ 10 = ?'),
    ],
    explain: tr('10% of ₹250 is ₹25. ₹10 would only be right for a ₹100 toy.', '₹250 का 10% = ₹25। ₹10 सिर्फ़ ₹100 के खिलौने पर सही होता।'),
  ),
  typed(
    tr('So what should the toy cost? ₹250 − ₹25 = ?', 'तो खिलौना कितने का होना चाहिए? ₹250 − ₹25 = ?'),
    Fraction(225, 1),
    prefix: '₹',
    mc: {Fraction(240, 1): 'MC9'},
    hints: [
      tr('Take the discount away from the price.', 'कीमत में से छूट घटाओ।'),
      tr('₹250 − ₹20 = ₹230, then ₹5 less.', '₹250 − ₹20 = ₹230, फिर ₹5 कम।'),
    ],
    explain: tr('₹250 − ₹25 = ₹225. The shopkeeper charged ₹240: ₹15 too much!', '₹250 − ₹25 = ₹225। दुकानदार ने ₹240 लिए: ₹15 ज़्यादा!'),
  ),
];

/// P5: 3 of 4 battery bars. What percent is left?
List<Question> exploreP5() => [
  Question(
    prompt: tr('The battery has 4 equal bars. Shade the 3 that are full.', 'बैटरी में 4 बराबर बार हैं। जो 3 भरे हैं, उन्हें रंगो।'),
    kind: QKind.shadeBar,
    barCuts: const [4],
    barTargets: [Fraction(3, 4)],
    hints: [
      tr('Tap 3 of the 4 pieces.', '4 में से 3 टुकड़े दबाओ।'),
      tr('3 full, 1 empty.', '3 भरे, 1 खाली।'),
    ],
  ),
  typed(
    tr('A full battery is 100%. What percent is each bar?', 'पूरी बैटरी 100% है। हर बार कितना प्रतिशत है?'),
    Fraction(25, 1),
    suffix: '%',
    visual: BarsVisual([(Fraction(3, 4), 4)]),
    hints: [
      tr('Share 100% into 4 equal bars.', '100% को 4 बराबर बार में बाँटो।'),
      tr('100 ÷ 4 = ?', '100 ÷ 4 = ?'),
    ],
  ),
  typed(
    tr('So 3 bars = ?%', 'तो 3 बार = ?%'),
    Fraction(75, 1),
    suffix: '%',
    mc: {Fraction(3, 1): 'MC9'},
    visual: BarsVisual([(Fraction(3, 4), 4)]),
    hints: [
      tr('Each bar is 25%.', 'हर बार 25% है।'),
      tr('25% + 25% + 25% = ?', '25% + 25% + 25% = ?'),
    ],
    explain: tr('3/4 = 75/100 = 75%.', '3/4 = 75/100 = 75%।'),
  ),
];

/// P6: "Give 110%!" Is more than 100% possible?
List<Question> exploreP6() => [
  Question(
    prompt: tr('One grid is 100%. Shade 110%: fill the first grid, then keep going on the second.',
        'एक ग्रिड 100% है। 110% रंगो: पहली ग्रिड भरो, फिर दूसरी पर आगे बढ़ो।'),
    kind: QKind.shadeGrid,
    gridTarget: 110,
    grids: 2,
    readout: NumForm.percent,
    hints: [
      tr('100% fills the whole first grid.', '100% से पूरी पहली ग्रिड भरती है।'),
      tr('Then 10% more: one column on the second grid.', 'फिर 10% और: दूसरी ग्रिड पर एक स्तंभ।'),
    ],
  ),
  Question(
    prompt: tr('So can something be more than 100%?', 'तो क्या कुछ 100% से ज़्यादा हो सकता है?'),
    kind: QKind.choice,
    visual: const GridVisual([100, 10], labels: ['100%', '10%']),
    options: [
      tr('Yes: one whole and 10% more', 'हाँ: एक पूरा और 10% और'),
      tr('No: 100% is the most', 'नहीं: 100% ही सबसे ज़्यादा है'),
    ],
    answer: 0,
    optionMc: const {1: 'MC10'},
    hints: [
      tr('Look at your two grids.', 'अपनी दोनों ग्रिड देखो।'),
      tr('100% is one whole. Can you have more than one whole?', '100% एक पूरा है। क्या एक से ज़्यादा पूरे हो सकते हैं?'),
    ],
    explain: tr('110% is one whole and a tenth more. A plant 110% of last year\'s height grew a little taller.',
        '110% = एक पूरा और दसवाँ हिस्सा और। जो पौधा पिछले साल का 110% है, वह थोड़ा और बढ़ गया।'),
  ),
];

/// M6: ₹200 in a bank that adds 5% a year.
List<Question> exploreM6() => [
  Question(
    prompt: tr('The whole grid is your ₹200. Shade the 5% the bank adds.', 'पूरी ग्रिड तुम्हारे ₹200 हैं। बैंक जो 5% जोड़ता है, वह रंगो।'),
    kind: QKind.shadeGrid,
    gridTarget: 5,
    readout: NumForm.percent,
    hints: [
      tr('5% is 5 squares of 100.', '5% = 100 में से 5 खाने।'),
      tr('Half a column.', 'आधा स्तंभ।'),
    ],
    explain: tr('Each square is ₹200 ÷ 100 = ₹2, so 5 squares are ₹10.', 'हर खाना ₹200 ÷ 100 = ₹2, तो 5 खाने = ₹10।'),
  ),
  typed(
    tr('The bank adds ₹10. How much do you have after one year?', 'बैंक ₹10 जोड़ता है। एक साल बाद तुम्हारे पास कितने?'),
    Fraction(210, 1),
    prefix: '₹',
    mc: {Fraction(205, 1): 'MC9'},
    hints: [
      tr('You keep your ₹200, and the extra is added on top.', 'तुम्हारे ₹200 रहते हैं, और ऊपर से जुड़ता है।'),
      tr('₹200 + ₹10 = ?', '₹200 + ₹10 = ?'),
    ],
    explain: tr('₹200 + ₹10 = ₹210. Next year, 5% of ₹210 is a little more than ₹10!', '₹200 + ₹10 = ₹210। अगले साल ₹210 का 5% ₹10 से थोड़ा ज़्यादा होगा!'),
  ),
];

// -------------------------------------------------------------- Connect

/// C1: 3 rotis for 4 children.
List<Question> exploreC1() => [
  Question(
    prompt: tr('Each roti is cut into 4, one piece for each child. Shade the piece the first child gets from every roti.',
        'हर रोटी 4 में कटी है, हर बच्चे का एक टुकड़ा। पहले बच्चे को हर रोटी से जो टुकड़ा मिलता है, उसे रंगो।'),
    kind: QKind.shadeBar,
    barCuts: const [4, 4, 4],
    barTargets: [Fraction(1, 4), Fraction(1, 4), Fraction(1, 4)],
    barLabels: [tr('Roti 1', 'रोटी 1'), tr('Roti 2', 'रोटी 2'), tr('Roti 3', 'रोटी 3')],
    hints: [
      tr('One piece on each roti.', 'हर रोटी पर एक टुकड़ा।'),
      tr('Shade 1 of the 4 pieces on all 3 rotis.', 'तीनों रोटियों पर 4 में से 1 टुकड़ा रंगो।'),
    ],
  ),
  Question(
    prompt: tr('Put the first child\'s pieces together. How much roti is that?', 'पहले बच्चे के टुकड़े साथ रखो। कितनी रोटी हुई?'),
    kind: QKind.choice,
    visual: BarsVisual([(Fraction(3, 4), 4)]),
    options: ['3/4', '1/4', '4/3'],
    answer: 0,
    hints: [
      tr('Each piece is a quarter. How many pieces?', 'हर टुकड़ा चौथाई है। कितने टुकड़े?'),
      tr('3 quarters.', '3 चौथाई।'),
    ],
    explain: tr('3 pieces of a quarter each: 3/4 of a roti. Every child gets the same.', 'चौथाई के 3 टुकड़े: रोटी का 3/4। हर बच्चे को इतना ही।'),
  ),
  typed(
    tr('So 3 rotis ÷ 4 children = ?', 'तो 3 रोटी ÷ 4 बच्चे = ?'),
    Fraction(3, 4),
    forms: const {NumForm.fraction, NumForm.decimal},
    hints: [
      tr('You just found each child\'s share.', 'तुमने अभी हर बच्चे का हिस्सा निकाला।'),
      tr('3 ÷ 4 is the fraction 3 over 4.', '3 ÷ 4 = 3 के ऊपर 4 वाला भिन्न।'),
    ],
    explain: tr('3 ÷ 4 = 3/4. The top number is shared among the bottom number.', '3 ÷ 4 = 3/4। ऊपर वाली संख्या नीचे वाली में बँटती है।'),
  ),
];

/// C2: a calculator shows 0.75 for 3/4.
List<Question> exploreC2() => [
  Question(
    prompt: tr('The grid is one whole. Shade 3/4 of it.', 'ग्रिड एक पूरा है। उसका 3/4 रंगो।'),
    kind: QKind.shadeGrid,
    gridTarget: 75,
    readout: NumForm.fraction,
    hints: [
      tr('A quarter of 100 squares is 25 squares.', '100 खानों का चौथाई = 25 खाने।'),
      tr('3 quarters: 25 + 25 + 25.', '3 चौथाई: 25 + 25 + 25।'),
    ],
    explain: tr('3/4 re-cut into hundredths is 75/100.', '3/4 को सौवें में काटो तो 75/100।'),
  ),
  Question(
    prompt: tr('75 of 100 squares. Which decimal is that?', '100 में से 75 खाने। यह कौन सा दशमलव है?'),
    kind: QKind.choice,
    visual: const GridVisual([75]),
    options: ['0.75', '3.4', '7.5'],
    answer: 0,
    optionMc: const {1: 'MC5'},
    hints: [
      tr('Hundredths go in the second place after the point.', 'सौवें दशमलव के बाद दूसरे स्थान पर।'),
      tr('75 hundredths = 0.__', '75 सौवें = 0.__'),
    ],
    explain: tr('3/4 = 75/100 = 0.75. That is where the calculator\'s 0.75 comes from.', '3/4 = 75/100 = 0.75। कैलकुलेटर का 0.75 यहीं से आया।'),
  ),
  Question(
    prompt: tr('Now try 1/3. Can 100 squares be shared into 3 equal parts exactly?', 'अब 1/3 लो। क्या 100 खाने ठीक 3 बराबर हिस्सों में बँट सकते हैं?'),
    kind: QKind.choice,
    visual: const GridVisual([33]),
    options: [
      tr('No: 1 square is always left over, so 0.333… never ends', 'नहीं: हमेशा 1 खाना बचता है, तो 0.333… कभी ख़त्म नहीं होता'),
      tr('Yes: 1/3 is exactly 0.33', 'हाँ: 1/3 ठीक 0.33 है'),
    ],
    answer: 0,
    hints: [
      tr('33 + 33 + 33 = ?', '33 + 33 + 33 = ?'),
      tr('99 squares: one is left over. Cut it again and again…', '99 खाने: एक बचा। उसे बार-बार काटो…'),
    ],
    explain: tr('100 ÷ 3 never comes out even, so 1/3 = 0.333… with 3s forever.', '100 ÷ 3 कभी पूरा नहीं बँटता, तो 1/3 = 0.333… हमेशा 3।'),
  ),
];

/// C3: half, 0.5 and 50%: three amounts?
List<Question> exploreC3() => [
  Question(
    prompt: tr('Shade half the grid. Watch the names under it.', 'आधी ग्रिड रंगो। नीचे के नाम देखो।'),
    kind: QKind.shadeGrid,
    gridTarget: 50,
    readoutAll: true,
    hints: [
      tr('Half of 100 squares.', '100 खानों का आधा।'),
      tr('5 columns of 10.', '10 के 5 स्तंभ।'),
    ],
  ),
  Question(
    prompt: tr('So are 1/2, 0.5 and 50% three different amounts?', 'तो क्या 1/2, 0.5 और 50% तीन अलग मात्राएँ हैं?'),
    kind: QKind.choice,
    visual: const GridVisual([50]),
    options: [
      tr('No: one amount, three names', 'नहीं: एक मात्रा, तीन नाम'),
      tr('Yes: 50% is the biggest', 'हाँ: 50% सबसे बड़ा है'),
      tr('Yes: 0.5 is the smallest', 'हाँ: 0.5 सबसे छोटा है'),
    ],
    answer: 0,
    hints: [
      tr('How many grids did you shade?', 'तुमने कितनी ग्रिड रंगीं?'),
      tr('One shading, three ways to write it.', 'एक रंगाई, लिखने के तीन तरीके।'),
    ],
    explain: tr('1/2 = 50/100 = 0.5 = 50%. Same squares, three names.', '1/2 = 50/100 = 0.5 = 50%। वही खाने, तीन नाम।'),
  ),
  typed(
    tr('Your turn: 2/5 = ?%', 'तुम्हारी बारी: 2/5 = ?%'),
    Fraction(40, 1),
    suffix: '%',
    proof: const GridVisual([40]),
    hints: [
      tr('Make the bottom 100: 5 × 20 = 100.', 'नीचे 100 बनाओ: 5 × 20 = 100।'),
      tr('2 × 20 = ?', '2 × 20 = ?'),
    ],
    explain: tr('2/5 = 40/100 = 0.4 = 40%.', '2/5 = 40/100 = 0.4 = 40%।'),
  ),
];

/// C4: biggest slice: 1/2, 0.45 or 40%?
List<Question> exploreC4() => [
  Question(
    prompt: tr('Shade 1/2 of the cake grid. What percent is it?', 'केक की ग्रिड का 1/2 रंगो। यह कितना प्रतिशत है?'),
    kind: QKind.shadeGrid,
    gridTarget: 50,
    readout: NumForm.percent,
    hints: [
      tr('Half of 100 squares.', '100 खानों का आधा।'),
      tr('5 columns.', '5 स्तंभ।'),
    ],
  ),
  Question(
    prompt: tr('Now shade 0.45.', 'अब 0.45 रंगो।'),
    kind: QKind.shadeGrid,
    gridTarget: 45,
    readout: NumForm.percent,
    hints: [
      tr('0.45 is 45 hundredths.', '0.45 = 45 सौवें।'),
      tr('4 columns and 5 squares.', '4 स्तंभ और 5 खाने।'),
    ],
  ),
  Question(
    prompt: tr('All three on the same cake. Which slice is biggest?', 'तीनों एक ही केक पर। सबसे बड़ा टुकड़ा कौन?'),
    kind: QKind.choice,
    visual: const GridVisual([50, 45, 40], labels: ['1/2', '0.45', '40%']),
    options: ['1/2', '0.45', '40%'],
    answer: 0,
    optionMc: const {1: 'MC4'},
    hints: [
      tr('Count the squares on each grid.', 'हर ग्रिड के खाने गिनो।'),
      tr('In percent: 50%, 45%, 40%.', 'प्रतिशत में: 50%, 45%, 40%।'),
    ],
    explain: tr('1/2 = 50%, 0.45 = 45%, and 40%. Written in one form, 1/2 is clearly the biggest.',
        '1/2 = 50%, 0.45 = 45%, और 40%। एक रूप में लिखो तो 1/2 साफ़ सबसे बड़ा।'),
  ),
];

// ------------------------------------------------- Multiples and money

/// W1: a frog hops 6 at a time. Will it land on 40?
List<Question> exploreW1() => [
  Question(
    prompt: tr('Make the 6-frog jump along. Tap the last stone it lands on before 40.',
        '6 वाले मेंढक को कुदाते जाओ। 40 से पहले वह जिस आख़िरी पत्थर पर पहुँचे, उसे दबाओ।'),
    kind: QKind.stone,
    stoneMax: 48,
    frogs: const [6],
    stoneTarget: 36,
    hints: [
      tr('Press Jump 6 to make it hop.', '"6 कूदो" दबाओ, वह कूदेगा।'),
      tr('6, 12, 18, 24, 30, …', '6, 12, 18, 24, 30, …'),
    ],
  ),
  Question(
    prompt: tr('So does the 6-frog ever land on 40?', 'तो क्या 6 वाला मेंढक कभी 40 पर पहुँचेगा?'),
    kind: QKind.choice,
    visual: const FrogsVisual(48, [(6, 7)]),
    options: [
      tr('No: it goes from 36 to 42', 'नहीं: वह 36 से 42 पर जाता है'),
      tr('Yes: if it keeps jumping', 'हाँ: अगर कूदता रहे'),
    ],
    answer: 0,
    hints: [
      tr('Where does it land after 36?', '36 के बाद वह कहाँ पहुँचता है?'),
      tr('36 + 6 = ?', '36 + 6 = ?'),
    ],
    explain: tr('40 is not in the 6 times table: 6 × 6 = 36 and 6 × 7 = 42. The frog jumps right over it.',
        '40, 6 के पहाड़े में नहीं: 6 × 6 = 36 और 6 × 7 = 42। मेंढक उसके ऊपर से कूद जाता है।'),
  ),
  typed(
    tr('No jumping now: the frog lands on 54. How many jumps? 6 × ? = 54', 'अब बिना कुदाए: मेंढक 54 पर पहुँचा। कितनी छलाँगें? 6 × ? = 54'),
    Fraction(9, 1),
    hints: [
      tr('Use the 6 times table.', '6 का पहाड़ा लो।'),
      tr('6 × 8 = 48. One more jump?', '6 × 8 = 48। एक और छलाँग?'),
    ],
    explain: tr('6 × 9 = 54, so 54 is a multiple of 6. The times table answers it without counting stones.',
        '6 × 9 = 54, तो 54, 6 का गुणज है। पहाड़ा बिना पत्थर गिने बता देता है।'),
  ),
];

/// W2: buses every 3 and every 4 minutes.
List<Question> exploreW2() => [
  Question(
    prompt: tr('The 3-frog is the 3-minute bus and the 4-frog is the 4-minute bus. Jump both. Tap the first stone they both land on.',
        '3 वाला मेंढक 3 मिनट वाली बस है और 4 वाला 4 मिनट वाली। दोनों को कुदाओ। पहला पत्थर दबाओ जिस पर दोनों पहुँचें।'),
    kind: QKind.stone,
    stoneMax: 24,
    frogs: const [3, 4],
    stoneTarget: 12,
    hints: [
      tr('Look for a stone with both colours.', 'दोनों रंगों वाला पत्थर ढूँढो।'),
      tr('3, 6, 9, 12… and 4, 8, 12…', '3, 6, 9, 12… और 4, 8, 12…'),
    ],
  ),
  Question(
    prompt: tr('So when do the buses leave together again?', 'तो बसें फिर साथ कब चलेंगी?'),
    kind: QKind.choice,
    visual: const FrogsVisual(24, [(3, 4), (4, 3)]),
    options: [
      tr('After 12 minutes', '12 मिनट बाद'),
      tr('After 7 minutes (3 + 4)', '7 मिनट बाद (3 + 4)'),
      tr('After 24 minutes', '24 मिनट बाद'),
    ],
    answer: 0,
    hints: [
      tr('The stone number is the minute.', 'पत्थर की संख्या ही मिनट है।'),
      tr('Is 7 in the 3 times table?', 'क्या 7, 3 के पहाड़े में है?'),
    ],
    explain: tr('12 is the first number in both the 3 and 4 times tables. 24 is shared too, but it comes later.',
        '12, 3 और 4 दोनों के पहाड़ों में पहली संख्या है। 24 भी साझा है, पर बाद में आता है।'),
  ),
];

/// W3: 12 chairs in neat equal rows.
List<Question> exploreW3() => [
  Question(
    prompt: tr('Set the 12 chairs in 3 equal rows.', '12 कुर्सियों को 3 बराबर पंक्तियों में रखो।'),
    kind: QKind.arrange,
    counters: 12,
    counterTarget: 3,
    hints: [
      tr('Use − and + to change the rows.', 'पंक्तियाँ बदलने के लिए − और + दबाओ।'),
      tr('3 rows of 4.', '4 की 3 पंक्तियाँ।'),
    ],
  ),
  Question(
    prompt: tr('Can 12 chairs make 5 equal rows?', 'क्या 12 कुर्सियाँ 5 बराबर पंक्तियाँ बना सकती हैं?'),
    kind: QKind.choice,
    options: [
      tr('No: 5 rows of 2 make 10, not 12', 'नहीं: 2 की 5 पंक्तियाँ = 10, 12 नहीं'),
      tr('Yes: 5 rows of 2 make 12', 'हाँ: 2 की 5 पंक्तियाँ = 12'),
    ],
    answer: 0,
    hints: [
      tr('5 × 2 = ? and 5 × 3 = ?', '5 × 2 = ? और 5 × 3 = ?'),
      tr('Neither is 12.', 'कोई भी 12 नहीं।'),
    ],
    explain: tr('5 rows of 2 is 10 and 2 chairs are left over; 5 rows of 3 would need 15. 12 is not in the 5 times table, so 5 is not a factor of 12.', '2 की 5 पंक्तियाँ = 10, 2 कुर्सियाँ बचीं; 3 की 5 पंक्तियों के लिए 15 चाहिए। 12, 5 के पहाड़े में नहीं, तो 5, 12 का गुणनखंड नहीं।'),
  ),
  Question(
    prompt: tr('Which row counts all work for 12 chairs?', '12 कुर्सियों के लिए कौन-सी पंक्ति गिनतियाँ चलती हैं?'),
    kind: QKind.choice,
    options: [
      '1, 2, 3, 4, 6, 12',
      '2, 4, 6, 8, 10, 12',
      '1, 2, 3, 4, 5, 6',
    ],
    answer: 0,
    hints: [
      tr('A row count works if 12 ÷ it leaves nothing over.', 'पंक्ति गिनती तब चलती है जब 12 ÷ उससे कुछ न बचे।'),
      tr('Try 8: 12 ÷ 8 leaves 4.', '8 लो: 12 ÷ 8 में 4 बचते हैं।'),
    ],
    explain: tr('12 = 1 × 12 = 2 × 6 = 3 × 4. Those are the factors of 12. 8 and 10 are just even numbers.',
        '12 = 1 × 12 = 2 × 6 = 3 × 4। ये 12 के गुणनखंड हैं। 8 और 10 बस सम संख्याएँ हैं।'),
  ),
];

/// M1: pay ₹287 without a big pile of coins.
List<Question> exploreM1() => [
  Question(
    prompt: tr('To pay ₹287, which note or coin do you put down first?', '₹287 देने के लिए पहले कौन-सा नोट या सिक्का रखोगे?'),
    kind: QKind.choice,
    options: ['₹200', '₹500', '₹100', '₹1'],
    answer: 0,
    hints: [
      tr('The biggest note that is not more than ₹287.', 'सबसे बड़ा नोट जो ₹287 से ज़्यादा न हो।'),
      tr('₹500 is too much.', '₹500 ज़्यादा है।'),
    ],
    explain: tr('₹200 is the biggest note that fits. Then ₹87 is left.', '₹200 सबसे बड़ा नोट है जो समाता है। फिर ₹87 बचते हैं।'),
  ),
  Question(
    prompt: tr('Now pay all of ₹287 with the fewest notes and coins.', 'अब पूरे ₹287 सबसे कम नोट और सिक्कों से दो।'),
    kind: QKind.money,
    moneyTarget: 28700,
    fewest: true,
    hints: [
      tr('After ₹200, the biggest that fits in ₹87.', '₹200 के बाद, ₹87 में समाने वाला सबसे बड़ा।'),
      tr('₹200 + ₹50 + ₹20 + ₹10 + ₹5 + ₹2: 6 pieces.', '₹200 + ₹50 + ₹20 + ₹10 + ₹5 + ₹2: 6 टुकड़े।'),
    ],
    explain: tr('6 pieces instead of 287 one-rupee coins!', '287 एक-रुपये के सिक्कों की जगह 6 टुकड़े!'),
  ),
];

/// M2: ₹500 for a ₹365 bag; the shopkeeper gives ₹125.
List<Question> exploreM2() => [
  typed(
    tr('Count up from the price. ₹365 → ₹400 is how much?', 'कीमत से आगे गिनो। ₹365 → ₹400 कितना है?'),
    Fraction(35, 1),
    prefix: '₹',
    visual: MoneyVisual(tags: [(tr('Bag', 'बैग'), 36500)], tray: const [50000]),
    hints: [
      tr('₹365 → ₹370 is ₹5.', '₹365 → ₹370 = ₹5।'),
      tr('Then ₹370 → ₹400 is ₹30.', 'फिर ₹370 → ₹400 = ₹30।'),
    ],
  ),
  typed(
    tr('Then ₹400 → ₹500 is ₹100. So the change is ?', 'फिर ₹400 → ₹500 = ₹100। तो बाक़ी कितना?'),
    Fraction(135, 1),
    prefix: '₹',
    hints: [
      tr('Add the jumps.', 'छलाँगें जोड़ो।'),
      tr('₹35 + ₹100 = ?', '₹35 + ₹100 = ?'),
    ],
    explain: tr('₹365 + ₹135 = ₹500. Check by adding back!', '₹365 + ₹135 = ₹500। वापस जोड़कर जाँचो!'),
  ),
  Question(
    prompt: tr('The shopkeeper gave ₹125. Was that right?', 'दुकानदार ने ₹125 दिए। क्या सही था?'),
    kind: QKind.choice,
    options: [
      tr('No: ₹10 too little', 'नहीं: ₹10 कम'),
      tr('Yes: ₹125 is right', 'हाँ: ₹125 सही है'),
      tr('No: ₹10 too much', 'नहीं: ₹10 ज़्यादा'),
    ],
    answer: 0,
    hints: [
      tr('The change should be ₹135.', 'बाक़ी ₹135 होने चाहिए।'),
      tr('₹135 − ₹125 = ?', '₹135 − ₹125 = ?'),
    ],
    explain: tr('₹365 + ₹125 = ₹490, not ₹500. You are owed ₹10 more.', '₹365 + ₹125 = ₹490, ₹500 नहीं। तुम्हें ₹10 और मिलने चाहिए।'),
  ),
];

/// M3: a tag says ₹3.5. Is that 3 rupees and 5 paise?
List<Question> exploreM3() => [
  Question(
    prompt: tr('The grid is ₹1: each square is 1 paisa. ₹3.5 is ₹3 and 0.5 of a rupee. Shade that 0.5.',
        'ग्रिड ₹1 है: हर खाना 1 पैसा। ₹3.5 = ₹3 और रुपये का 0.5। वह 0.5 रंगो।'),
    kind: QKind.shadeGrid,
    gridTarget: 50,
    readout: NumForm.fraction,
    hints: [
      tr('0.5 is 5 tenths: 5 columns.', '0.5 = 5 दसवें: 5 स्तंभ।'),
      tr('That is 50 squares.', 'यह 50 खाने हैं।'),
    ],
    explain: tr('0.5 of a rupee is 50 of the 100 paise.', 'रुपये का 0.5 = 100 में से 50 पैसे।'),
  ),
  Question(
    prompt: tr('So is ₹3.5 three rupees and 5 paise?', 'तो क्या ₹3.5 तीन रुपये 5 पैसे है?'),
    kind: QKind.choice,
    visual: const GridVisual([50], labels: ['₹0.5']),
    options: [
      tr('No: it is 3 rupees 50 paise', 'नहीं: यह 3 रुपये 50 पैसे है'),
      tr('Yes: 3 rupees 5 paise', 'हाँ: 3 रुपये 5 पैसे'),
    ],
    answer: 0,
    optionMc: const {1: 'MC8'},
    hints: [
      tr('How many squares did you shade?', 'तुमने कितने खाने रंगे?'),
      tr('Each square is 1 paisa.', 'हर खाना 1 पैसा।'),
    ],
    explain: tr('₹3.5 = ₹3.50 = 3 rupees 50 paise.', '₹3.5 = ₹3.50 = 3 रुपये 50 पैसे।'),
  ),
  Question(
    prompt: tr('Which price is 3 rupees and 5 paise?', '3 रुपये 5 पैसे कौन-सी कीमत है?'),
    kind: QKind.choice,
    visual: const GridVisual([5], labels: ['5 paise']),
    options: ['₹3.05', '₹3.5', '₹3.50'],
    answer: 0,
    optionMc: const {1: 'MC8'},
    hints: [
      tr('5 paise is 5 hundredths: 2 places after the point.', '5 पैसे = 5 सौवें: बिंदु के बाद 2 स्थान।'),
      tr('5 hundredths = 0.05.', '5 सौवें = 0.05।'),
    ],
    explain: tr('5 paise is 0.05 of a rupee, so it is ₹3.05.', '5 पैसे रुपये का 0.05 है, तो ₹3.05।'),
  ),
];

/// M4: bill ₹63.50, you give ₹100.
List<Question> exploreM4() => [
  typed(
    tr('Count up the paise first. ₹63.50 → ₹64 is how many paise?', 'पहले पैसे गिनो। ₹63.50 → ₹64 कितने पैसे?'),
    Fraction(50, 1),
    suffix: tr(' paise', ' पैसे'),
    visual: MoneyVisual(tags: [(tr('Bill', 'बिल'), 6350)], tray: const [10000]),
    hints: [
      tr('₹1 = 100 paise.', '₹1 = 100 पैसे।'),
      tr('You have 50 paise. How many more to make 100?', '50 पैसे हैं। 100 के लिए और कितने?'),
    ],
  ),
  typed(
    tr('Now ₹64 → ₹100 is how many rupees?', 'अब ₹64 → ₹100 कितने रुपये?'),
    Fraction(36, 1),
    prefix: '₹',
    hints: [
      tr('₹64 → ₹70 is ₹6.', '₹64 → ₹70 = ₹6।'),
      tr('Then ₹70 → ₹100 is ₹30.', 'फिर ₹70 → ₹100 = ₹30।'),
    ],
  ),
  typed(
    tr('Put them together: ₹36 and 50 paise. The change is ₹?', 'साथ रखो: ₹36 और 50 पैसे। बाक़ी ₹?'),
    Fraction.paise(3650),
    forms: const {NumForm.decimal, NumForm.whole},
    prefix: '₹',
    mc: {Fraction.paise(3605): 'MC8'},
    hints: [
      tr('50 paise is ₹0.50.', '50 पैसे = ₹0.50।'),
      tr('₹36 + ₹0.50 = ?', '₹36 + ₹0.50 = ?'),
    ],
    explain: tr('₹63.50 + ₹36.50 = ₹100.', '₹63.50 + ₹36.50 = ₹100।'),
  ),
];
