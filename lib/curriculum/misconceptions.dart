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
        'The denominators are piece sizes, so don\'t add them! Make the denominators the same first, add only the numerators, and keep the denominator.',
        'हर टुकड़ों का आकार है, उन्हें मत जोड़ो! पहले हर एक जैसे बनाओ, सिर्फ़ अंश जोड़ो, और हर वही रखो।'),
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
        'More digits is not more! Compare from the left: tenths first, then hundredths. Or give both the same number of digits (0.5 = 0.50) and then compare.',
        'ज़्यादा अंक का मतलब ज़्यादा नहीं! बाएँ से मिलाओ: पहले दसवें, फिर सौवें। या दोनों को उतने ही अंक दो (0.5 = 0.50), फिर मिलाओ।'),
  ),
  Misconception(
    'MC5',
    () => tr('Reads the point as splitting two whole numbers (3.12 = "3 and 12")',
        'दशमलव बिंदु को दो पूरी संख्याओं का बँटवारा समझता है (3.12 = "3 और 12")'),
    () => tr(
        'The digits after the point are parts of one more whole, not a second number. Zoom in: it sits just past the whole number before the point.',
        'बिंदु के बाद के अंक एक और पूरे के भाग हैं, दूसरी संख्या नहीं। ज़ूम करो: यह बिंदु से पहले वाली पूरी संख्या से बस थोड़ा आगे है।'),
  ),
  Misconception(
    'MC6',
    () => tr('Does not regroup past the point (0.6 + 0.5 = 0.11)',
        'दशमलव के बाद हासिल नहीं लेता (0.6 + 0.5 = 0.11)'),
    () => tr(
        'Add the tenths, then bundle: 10 tenths make 1 whole, just like 10 ones make a ten. Carry it over the point.',
        'दसवें जोड़ो, फिर गड्डी बनाओ: 10 दसवें = 1 पूरा, जैसे 10 इकाई = 1 दहाई। हासिल बिंदु के पार ले जाओ।'),
  ),
  Misconception(
    'MC7',
    () => tr('Thinks ×10 means "add a zero" (3.6 × 10 = 3.60)',
        'सोचता है ×10 मतलब "एक शून्य लगा दो" (3.6 × 10 = 3.60)'),
    () => tr(
        'A zero after the point changes nothing (3.6 = 3.60). ×10 moves every digit one place left; ÷10 moves it one place right.',
        'बिंदु के बाद शून्य लगाने से कुछ नहीं बदलता (3.6 = 3.60)। ×10 हर अंक को एक स्थान बाएँ खिसकाता है; ÷10 एक स्थान दाएँ।'),
  ),
  Misconception(
    'MC8',
    () => tr('Reads ₹3.5 as 3 rupees 5 paise',
        '₹3.5 को 3 रुपये 5 पैसे पढ़ता है'),
    () => tr(
        'Paise take 2 places after the point: 50 paise is .50 and 5 paise is .05. One digit after the point is tenths of a rupee, so .5 means 50 paise.',
        'पैसे बिंदु के बाद 2 स्थान लेते हैं: 50 पैसे = .50 और 5 पैसे = .05। बिंदु के बाद एक अंक रुपये का दसवाँ है, तो .5 मतलब 50 पैसे।'),
  ),
  Misconception(
    'MC9',
    () => tr('Thinks a percent is a fixed amount, whatever the whole',
        'सोचता है कि प्रतिशत हमेशा एक तय मात्रा है, पूरा चाहे कुछ भी हो'),
    () => tr(
        'A percent is a share of the whole, not a fixed number. 10% of something big is more than 10% of something small. Find the whole first.',
        'प्रतिशत पूरे का हिस्सा है, कोई तय संख्या नहीं। बड़ी चीज़ का 10% छोटी चीज़ के 10% से ज़्यादा है। पहले पूरा देखो।'),
  ),
  Misconception(
    'MC10',
    () => tr('Thinks a percent can\'t be more than 100%',
        'सोचता है कि प्रतिशत 100% से ज़्यादा नहीं हो सकता'),
    () => tr(
        '100% is one whole. Past 100%, you fill the whole and start a second one. More than the whole is fine!',
        '100% एक पूरा है। 100% के बाद पूरा भरता है और दूसरा शुरू होता है। पूरे से ज़्यादा भी हो सकता है!'),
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
