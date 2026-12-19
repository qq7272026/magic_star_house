/// 拼音四阶段课程结构（第二阶段由 Trae CLI 填充详细互动内容）
enum PinyinStage {
  singleVowels(
    id: 'single_vowels',
    title: '第一关 · 单韵母与四声调',
    subtitle: 'a o e i u ü 与声调过山车',
    symbols: ['a', 'o', 'e', 'i', 'u', 'ü'],
  ),
  initials(
    id: 'initials',
    title: '第二关 · 声母与拼读小火车',
    subtitle: '23 个声母 + 两拼音节拖拽拼读',
    symbols: ['b', 'p', 'm', 'f', 'd', 't', 'n', 'l', 'g', 'k', 'h'],
  ),
  compoundVowels(
    id: 'compound_vowels',
    title: '第三关 · 复韵母与三拼音节',
    subtitle: 'ai ei ui 等复韵母 + j q x 遇 ü 规则',
    symbols: ['ai', 'ei', 'ui', 'ao', 'ou', 'iu', 'ie', 'üe', 'er'],
  ),
  wholeSyllables(
    id: 'whole_syllables',
    title: '第四关 · 整体认读与四线描红',
    subtitle: '16 个整体认读音节 + b/d/p/q 辨析与描红',
    symbols: ['zhi', 'chi', 'shi', 'ri', 'zi', 'ci', 'si', 'yi', 'wu', 'yu'],
  );

  const PinyinStage({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.symbols,
  });

  final String id;
  final String title;
  final String subtitle;
  final List<String> symbols;
}
