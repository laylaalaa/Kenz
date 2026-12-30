import 'package:Kenz/l10n/app_localizations.dart';
import 'package:flutter/material.dart';

import 'category_model.dart';

class CategoryGroup {
  final String nameKey;
  final List<CategoryModel> categories;

  CategoryGroup({required this.nameKey, required this.categories});
}

const Map<String, String> _groupOfCategory = {
  'womens-dresses': 'group_women',
  'womens-bags': 'group_women',
  'womens-jewellery': 'group_women',
  'womens-shoes': 'group_women',
  'womens-watches': 'group_women',
  'tops': 'group_women',
  'mens-shirts': 'group_men',
  'mens-shoes': 'group_men',
  'mens-watches': 'group_men',
  'beauty': 'group_beauty',
  'fragrances': 'group_beauty',
  'skin-care': 'group_beauty',
  'furniture': 'group_home',
  'home-decoration': 'group_home',
  'kitchen-accessories': 'group_home',
  'groceries': 'group_home',
  'laptops': 'group_tech',
  'smartphones': 'group_tech',
  'tablets': 'group_tech',
  'mobile-accessories': 'group_tech',
  'sports-accessories': 'group_sport',
  'sunglasses': 'group_sport',
  'motorcycle': 'group_sport',
  'vehicle': 'group_sport',
};

List<CategoryGroup> buildCategoryGroups(List<CategoryModel> categories) {
  final List<CategoryModel> women = [];
  final List<CategoryModel> men = [];
  final List<CategoryModel> beauty = [];
  final List<CategoryModel> tech = [];
  final List<CategoryModel> home = [];
  final List<CategoryModel> sport = [];
  final List<CategoryModel> other = [];

  for (final category in categories) {
    if (category.slug == 'all') {
      continue;
    }

    final String group = _groupOfCategory[category.slug] ?? 'group_other';

    if (group == 'group_women') {
      women.add(category);
    } else if (group == 'group_men') {
      men.add(category);
    } else if (group == 'group_beauty') {
      beauty.add(category);
    } else if (group == 'group_tech') {
      tech.add(category);
    } else if (group == 'group_home') {
      home.add(category);
    } else if (group == 'group_sport') {
      sport.add(category);
    } else {
      other.add(category);
    }
  }

  final List<CategoryGroup> groups = [];

  if (women.isNotEmpty) {
    groups.add(CategoryGroup(nameKey: 'group_women', categories: women));
  }
  if (men.isNotEmpty) {
    groups.add(CategoryGroup(nameKey: 'group_men', categories: men));
  }
  if (beauty.isNotEmpty) {
    groups.add(CategoryGroup(nameKey: 'group_beauty', categories: beauty));
  }
  if (tech.isNotEmpty) {
    groups.add(CategoryGroup(nameKey: 'group_tech', categories: tech));
  }
  if (home.isNotEmpty) {
    groups.add(CategoryGroup(nameKey: 'group_home', categories: home));
  }
  if (sport.isNotEmpty) {
    groups.add(CategoryGroup(nameKey: 'group_sport', categories: sport));
  }
  if (other.isNotEmpty) {
    groups.add(CategoryGroup(nameKey: 'group_other', categories: other));
  }

  return groups;
}

String groupName(AppLocalizations strings, String nameKey) {
  if (nameKey == 'group_women') {
    return strings.group_women;
  } else if (nameKey == 'group_men') {
    return strings.group_men;
  } else if (nameKey == 'group_beauty') {
    return strings.group_beauty;
  } else if (nameKey == 'group_tech') {
    return strings.group_tech;
  } else if (nameKey == 'group_home') {
    return strings.group_home;
  } else if (nameKey == 'group_sport') {
    return strings.group_sport;
  } else {
    return strings.group_other;
  }
}

IconData groupIcon(String nameKey) {
  if (nameKey == 'group_women') {
    return Icons.woman;
  } else if (nameKey == 'group_men') {
    return Icons.man;
  } else if (nameKey == 'group_beauty') {
    return Icons.spa_outlined;
  } else if (nameKey == 'group_tech') {
    return Icons.devices_other;
  } else if (nameKey == 'group_home') {
    return Icons.chair_outlined;
  } else if (nameKey == 'group_sport') {
    return Icons.sports_soccer;
  } else {
    return Icons.category_outlined;
  }
}
