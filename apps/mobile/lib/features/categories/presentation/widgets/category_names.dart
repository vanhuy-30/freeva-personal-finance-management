import '../../../../core/l10n/generated/app_localizations.dart';
import '../../domain/category_rules.dart';

/// Icon tokens in picker order, in the four groups of the icon sheet.
const categoryIconGroups = <List<String>>[
  ['food', 'coffee', 'groceries', 'shopping', 'clothes', 'gifts'],
  [
    'transport',
    'bus',
    'fuel',
    'travel',
    'housing',
    'repair',
    'electricity',
    'water',
    'internet',
    'phone',
  ],
  [
    'health',
    'medicine',
    'sports',
    'family',
    'pets',
    'beauty',
    'education',
    'books',
    'music',
    'entertainment',
    'games',
  ],
  [
    'salary',
    'bonus',
    'investment',
    'work',
    'other_income',
    'bills',
    'insurance',
    'subscription',
    'other_expense',
  ],
];

/// Quick picks on the add form, before "…" opens every icon.
const categoryQuickIcons = [
  'food',
  'coffee',
  'groceries',
  'transport',
  'housing',
  'electricity',
  'shopping',
  'health',
  'music',
  'gifts',
  'salary',
];

List<String> categoryIconGroupTitles(S s) => [
  s.categoryIconGroupFood,
  s.categoryIconGroupHome,
  s.categoryIconGroupLife,
  s.categoryIconGroupMoney,
];

/// Spoken and searchable name of an icon token; older tokens share a name.
String categoryIconLabel(S s, String? token) =>
    categoryEmoji(token) ?? _catalogIconLabel(s, token);

String _catalogIconLabel(S s, String? token) => switch (token) {
  'food' => s.categoryIconFood,
  'coffee' => s.categoryIconCoffee,
  'groceries' => s.categoryIconGroceries,
  'shopping' => s.categoryIconShopping,
  'clothes' => s.categoryIconClothes,
  'gifts' => s.categoryIconGifts,
  'transport' => s.categoryIconTransport,
  'bus' => s.categoryIconBus,
  'fuel' => s.categoryIconFuel,
  'travel' => s.categoryIconTravel,
  'housing' => s.categoryIconHousing,
  'repair' => s.categoryIconRepair,
  'electricity' => s.categoryIconElectricity,
  'water' => s.categoryIconWater,
  'internet' => s.categoryIconInternet,
  'phone' => s.categoryIconPhone,
  'health' => s.categoryIconHealth,
  'medicine' => s.categoryIconMedicine,
  'sports' => s.categoryIconSports,
  'family' => s.categoryIconFamily,
  'pets' => s.categoryIconPets,
  'beauty' => s.categoryIconBeauty,
  'education' => s.categoryIconEducation,
  'books' => s.categoryIconBooks,
  'music' => s.categoryIconMusic,
  'entertainment' => s.categoryIconEntertainment,
  'games' => s.categoryIconGames,
  'salary' => s.categoryIconSalary,
  'bonus' => s.categoryIconBonus,
  'investment' => s.categoryIconInvestment,
  'work' => s.categoryIconWork,
  'other_income' => s.categoryIconOtherIncome,
  'bills' => s.categoryIconBills,
  'insurance' => s.categoryIconInsurance,
  'subscription' => s.categoryIconSubscription,
  'other_expense' => s.categoryIconOtherExpense,
  _ => s.categoryIconOtherExpense,
};

/// Name of a palette colour, for screen readers.
String categoryColorLabel(S s, String? token) => switch (token) {
  null => s.categoryColorNone,
  'color.brand.primary' => s.categoryColorBrandPrimary,
  'color.category.blueDeep' => s.categoryColorBlueDeep,
  'color.brand.secondary' => s.categoryColorBrandSecondary,
  'color.category.oceanDeep' => s.categoryColorOceanDeep,
  'color.brand.accent' => s.categoryColorBrandAccent,
  'color.category.violetDeep' => s.categoryColorVioletDeep,
  'color.semantic.success' => s.categoryColorSuccess,
  'color.semantic.warning' => s.categoryColorWarning,
  'color.category.blueLight' => s.categoryColorBlueLight,
  'color.brand.highlight' => s.categoryColorBrandHighlight,
  'color.category.violetLight' => s.categoryColorVioletLight,
  'color.category.greenLight' => s.categoryColorGreenLight,
  'color.category.yellowLight' => s.categoryColorYellowLight,
  'color.category.pink' => s.categoryColorPink,
  'color.category.orange' => s.categoryColorOrange,
  'color.category.brown' => s.categoryColorBrown,
  'color.category.lime' => s.categoryColorLime,
  'color.category.olive' => s.categoryColorOlive,
  'color.category.plum' => s.categoryColorPlum,
  'color.category.gray' => s.categoryColorGray,
  _ => s.categoryColorNone,
};
