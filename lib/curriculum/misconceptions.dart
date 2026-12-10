import '../l10n/lang.dart';

/// A mistake children really make. Question generators predict the wrong
/// answer each one produces; when a child gives it, the feedback shows the
/// tool proving it wrong, and the parent screen tracks it.
class Misconception {
  final String id;

  /// What the child believes, for the parent screen.
  final String Function() belief;

  /// What the child sees right after making it: why it can't be right.
  final String Function() feedback;

  const Misconception(this.id, this.belief, this.feedback);
}

final Map<String, Misconception> misconceptions = {
  for (final m in _all) m.id: m,
};

final List<Misconception> _all = [
  Misconception(
    'MC1',
    () => tr('Thinks a bigger bottom number means a bigger fraction',
        'सोचता है कि नीचे की बड़ी संख्या मतलब बड़ा भिन्न'),
    () => tr(
        'More cuts make smaller pieces! A bigger denominator means smaller pieces: eighths are smaller than quarters.',
        'ज़्यादा कट से टुकड़े छोटे होते हैं! बड़ा हर मतलब छोटे टुकड़े: आठवाँ भाग चौथाई से छोटा है।'),
  ),
  Misconception(
    'MC2',
    () => tr('Adds tops and bottoms (1/3 + 1/4 = 2/7)',
        'ऊपर-ऊपर और नीचे-नीचे जोड़ता है (1/3 + 1/4 = 2/7)'),
    () => tr(
        'Look at the bar: 2/7 is even less than 1/3 on its own. Adding can\'t make it smaller! The denominators are piece sizes, so don\'t add them: make them the same first.',
        'पट्टी देखो: 2/7 तो अकेले 1/3 से भी छोटा है। जोड़ने से कम नहीं हो सकता! हर टुकड़ों का आकार है, उन्हें मत जोड़ो: पहले उन्हें एक जैसा बनाओ।'),
  ),
  Misconception(
    'MC3',
    () => tr('Thinks fractions can never add up to more than 1',
        'सोचता है कि भिन्नों का जोड़ 1 से ज़्यादा नहीं हो सकता'),
    () => tr(
        'The pieces don\'t fit in one bar: they spill into a second bar. That is more than 1 whole.',
        'टुकड़े एक पट्टी में नहीं समाते: दूसरी पट्टी में चले जाते हैं। यह 1 पूरे से ज़्यादा है।'),
  ),
  Misconception(
    'MC4',
    () => tr('Still thinks longer decimals are bigger',
        'अब भी सोचता है कि लंबा दशमलव बड़ा होता है'),
    () => tr(
        'Shade both on the grid: 0.5 is 50 squares, 0.45 is only 45. More digits is not more!',
        'दोनों को ग्रिड पर रंगो: 0.5 = 50 खाने, 0.45 = सिर्फ़ 45। ज़्यादा अंक का मतलब ज़्यादा नहीं!'),
  ),
  Misconception(
    'MC5',
    () => tr('Reads the point as splitting two whole numbers (3.12 = "3 and 12")',
        'दशमलव बिंदु को दो पूरी संख्याओं का बँटवारा समझता है (3.12 = "3 और 12")'),
    () => tr(
        'Zoom in: 3.12 is just a little past 3, nowhere near 12.',
        'ज़ूम करो: 3.12 तो 3 से बस थोड़ा आगे है, 12 के पास बिल्कुल नहीं।'),
  ),
  Misconception(
    'MC6',
    () => tr('Does not regroup past the point (0.6 + 0.5 = 0.11)',
        'दशमलव के बाद हासिल नहीं लेता (0.6 + 0.5 = 0.11)'),
    () => tr(
        '6 tenths and 5 tenths make 11 tenths. 10 tenths bundle into 1 whole, so it is 1.1.',
        '6 दसवें और 5 दसवें = 11 दसवें। 10 दसवें मिलकर 1 पूरा बनते हैं, तो उत्तर 1.1 है।'),
  ),
  Misconception(
    'MC7',
    () => tr('Thinks ×10 means "add a zero" (3.6 × 10 = 3.60)',
        'सोचता है ×10 मतलब "एक शून्य लगा दो" (3.6 × 10 = 3.60)'),
    () => tr(
        '3.60 is still 3.6 — nothing changed! ×10 moves every digit one place to the left.',
        '3.60 तो अब भी 3.6 ही है — कुछ नहीं बदला! ×10 हर अंक को एक स्थान बाईं ओर खिसकाता है।'),
  ),
  Misconception(
    'MC8',
    () => tr('Reads ₹3.5 as 3 rupees 5 paise',
        '₹3.5 को 3 रुपये 5 पैसे पढ़ता है'),
    () => tr(
        '₹3.5 is ₹3.50: the 5 is 5 tenths of a rupee, that is 50 paise.',
        '₹3.5 = ₹3.50: 5 का मतलब रुपये के 5 दसवें, यानी 50 पैसे।'),
  ),
  Misconception(
    'MC9',
    () => tr('Thinks a percent is a fixed amount, whatever the whole',
        'सोचता है कि प्रतिशत हमेशा एक तय मात्रा है, पूरा चाहे कुछ भी हो'),
    () => tr(
        'A percent depends on the whole. 50% of a small bar is less than 25% of a big bar.',
        'प्रतिशत पूरे पर निर्भर करता है। छोटी पट्टी का 50% बड़ी पट्टी के 25% से कम हो सकता है।'),
  ),
  Misconception(
    'MC10',
    () => tr('Thinks a percent can\'t be more than 100%',
        'सोचता है कि प्रतिशत 100% से ज़्यादा नहीं हो सकता'),
    () => tr(
        '150% is one full bar and half of another. More than the whole is fine!',
        '150% = एक पूरी पट्टी और दूसरी की आधी। पूरे से ज़्यादा भी हो सकता है!'),
  ),
  Misconception(
    'MC11',
    () => tr('Thinks a fraction of a group is the fraction itself (1/4 of 40 = 1/4)',
        'सोचता है कि समूह का भिन्न वही भिन्न है (40 का 1/4 = 1/4)'),
    () => tr(
        'Split the 40 counters into 4 equal groups. One group is 10 counters.',
        '40 गोटियों को 4 बराबर समूहों में बाँटो। एक समूह में 10 गोटियाँ हैं।'),
  ),
  Misconception(
    'MC13',
    () => tr('Compares fractions by the top number only, ignoring the denominator (3/4 = 3/8)',
        'केवल ऊपर की संख्या से तुलना करता है, हर को नहीं देखता (3/4 = 3/8)'),
    () => tr(
        'Same number of pieces, but not the same pieces! The denominator tells the size: the smaller denominator has bigger pieces.',
        'टुकड़े उतने ही, पर एक जैसे टुकड़े नहीं! हर आकार बताता है: छोटे हर के टुकड़े बड़े होते हैं।'),
  ),
  Misconception(
    'MC12',
    () => tr('Thinks unequal pieces can still be quarters',
        'सोचता है कि असमान टुकड़े भी चौथाई हो सकते हैं'),
    () => tr(
        'Fractions need equal pieces. If one piece is bigger, they are not quarters.',
        'भिन्न के लिए टुकड़े बराबर होने चाहिए। एक टुकड़ा बड़ा हो तो वह चौथाई नहीं।'),
  ),
];
