import 'package:material_ui/material_ui.dart';

import '../l10n/app_strings.dart';

/// Available sliced fruit illustrations for the focus timer.
enum FruitType {
  tomato(
    id: 'tomato',
    label: 'Tomate',
    labelEn: 'Tomato',
    defaultCategory: 'Estudos',
    defaultCategoryEn: 'Study',
    accentColor: Color(0xFFE53935),
    ringColors: [
      Color(0xFFFFCA28),
      Color(0xFFFFA000),
      Color(0xFFFFD54F),
      Color(0xFFFFCA28),
    ],
    trackColor: Color(0x38FFB300),
  ),
  orange(
    id: 'orange',
    label: 'Laranja',
    labelEn: 'Orange',
    defaultCategory: 'Trabalho',
    defaultCategoryEn: 'Work',
    accentColor: Color(0xFFFB8C00),
    ringColors: [
      Color(0xFFFFFFFF),
      Color(0xFF9CCC65),
      Color(0xFFE8F5E9),
      Color(0xFFFFFFFF),
    ],
    trackColor: Color(0x33FFFFFF),
  ),
  strawberry(
    id: 'strawberry',
    label: 'Morango',
    labelEn: 'Strawberry',
    defaultCategory: 'Projetos',
    defaultCategoryEn: 'Projects',
    accentColor: Color(0xFFE91E63),
    ringColors: [
      Color(0xFF69F0AE),
      Color(0xFF26A69A),
      Color(0xFFA7FFEB),
      Color(0xFF69F0AE),
    ],
    trackColor: Color(0x3369F0AE),
  ),
  kiwi(
    id: 'kiwi',
    label: 'Kiwi',
    labelEn: 'Kiwi',
    defaultCategory: 'Leitura',
    defaultCategoryEn: 'Reading',
    accentColor: Color(0xFF7CB342),
    ringColors: [
      Color(0xFFFFF59D),
      Color(0xFFD4E157),
      Color(0xFFFFF9C4),
      Color(0xFFFFF59D),
    ],
    trackColor: Color(0x33FFF59D),
  ),
  lime(
    id: 'lime',
    label: 'Limão',
    labelEn: 'Lime',
    defaultCategory: 'Revisão',
    defaultCategoryEn: 'Review',
    accentColor: Color(0xFF66BB6A),
    ringColors: [
      Color(0xFFEEFF41),
      Color(0xFFB2FF59),
      Color(0xFFF4FF81),
      Color(0xFFEEFF41),
    ],
    trackColor: Color(0x33EEFF41),
  ),
  watermelon(
    id: 'watermelon',
    label: 'Melancia',
    labelEn: 'Watermelon',
    defaultCategory: 'Escrita',
    defaultCategoryEn: 'Writing',
    accentColor: Color(0xFFFF1744),
    ringColors: [
      Color(0xFF69F0AE),
      Color(0xFF00E676),
      Color(0xFFB9F6CA),
      Color(0xFF69F0AE),
    ],
    trackColor: Color(0x3369F0AE),
  ),
  dragonFruit(
    id: 'dragon_fruit',
    label: 'Pitaia',
    labelEn: 'Dragon Fruit',
    defaultCategory: 'Design',
    defaultCategoryEn: 'Design',
    accentColor: Color(0xFFEC407A),
    ringColors: [
      Color(0xFFFF4081),
      Color(0xFFF50057),
      Color(0xFFFF80AB),
      Color(0xFFFF4081),
    ],
    trackColor: Color(0x33FF4081),
  ),
  starfruit(
    id: 'starfruit',
    label: 'Carambola',
    labelEn: 'Starfruit',
    defaultCategory: 'Código',
    defaultCategoryEn: 'Coding',
    accentColor: Color(0xFFFFB300),
    ringColors: [
      Color(0xFFFFE57F),
      Color(0xFFFFC400),
      Color(0xFFFFF8E1),
      Color(0xFFFFE57F),
    ],
    trackColor: Color(0x33FFC400),
  ),
  passionFruit(
    id: 'passion_fruit',
    label: 'Maracujá',
    labelEn: 'Passion Fruit',
    defaultCategory: 'Planejamento',
    defaultCategoryEn: 'Planning',
    accentColor: Color(0xFFFF8F00),
    ringColors: [
      Color(0xFFFFD740),
      Color(0xFFFF9100),
      Color(0xFFFFE57F),
      Color(0xFFFFD740),
    ],
    trackColor: Color(0x33FFD740),
  ),
  pineapple(
    id: 'pineapple',
    label: 'Abacaxi',
    labelEn: 'Pineapple',
    defaultCategory: 'Energia',
    defaultCategoryEn: 'Energy',
    accentColor: Color(0xFFFFCA28),
    ringColors: [
      Color(0xFFFFEE58),
      Color(0xFFFFCA28),
      Color(0xFFFFF59D),
      Color(0xFFFFEE58),
    ],
    trackColor: Color(0x33FFEE58),
  ),
  fig(
    id: 'fig',
    label: 'Figo',
    labelEn: 'Fig',
    defaultCategory: 'Criatividade',
    defaultCategoryEn: 'Creativity',
    accentColor: Color(0xFFAB47BC),
    ringColors: [
      Color(0xFFEA80FC),
      Color(0xFFCE93D8),
      Color(0xFFF3E5F5),
      Color(0xFFEA80FC),
    ],
    trackColor: Color(0x33EA80FC),
  ),
  cucumber(
    id: 'cucumber',
    label: 'Pepino',
    labelEn: 'Cucumber',
    defaultCategory: 'Calma',
    defaultCategoryEn: 'Calm',
    accentColor: Color(0xFF4CAF50),
    ringColors: [
      Color(0xFFA5D6A7),
      Color(0xFF66BB6A),
      Color(0xFFE8F5E9),
      Color(0xFFA5D6A7),
    ],
    trackColor: Color(0x3366BB6A),
  );

  const FruitType({
    required this.id,
    required this.label,
    required this.labelEn,
    required this.defaultCategory,
    required this.defaultCategoryEn,
    required this.accentColor,
    required this.ringColors,
    required this.trackColor,
  });

  final String id;
  final String label;
  final String labelEn;
  final String defaultCategory;
  final String defaultCategoryEn;
  final Color accentColor;
  final List<Color> ringColors;
  final Color trackColor;

  String labelFor(AppLocale locale) =>
      locale == AppLocale.en ? labelEn : label;

  String defaultCategoryFor(AppLocale locale) =>
      locale == AppLocale.en ? defaultCategoryEn : defaultCategory;

  static FruitType fromId(String? id) {
    return FruitType.values.firstWhere(
      (fruit) => fruit.id == id,
      orElse: () => FruitType.tomato,
    );
  }
}
