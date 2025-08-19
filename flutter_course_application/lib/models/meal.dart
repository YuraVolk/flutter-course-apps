import 'package:flutter_course_application/providers/filters_provider.dart';

enum Complexity {
  simple,
  challenging,
  hard,
}

enum Affordability {
  affordable,
  pricey,
  luxurious,
}

class Meal {
  const Meal({
    required this.id,
    required this.categories,
    required this.title,
    required this.imageUrl,
    required this.ingredients,
    required this.steps,
    required this.duration,
    required this.complexity,
    required this.affordability,
    required this.isGlutenFree,
    required this.isLactoseFree,
    required this.isVegan,
    required this.isVegetarian,
  });

  final String id;
  final List<String> categories;
  final String title;
  final String imageUrl;
  final List<String> ingredients;
  final List<String> steps;
  final int duration;
  final Complexity complexity;
  final Affordability affordability;
  final bool isGlutenFree;
  final bool isLactoseFree;
  final bool isVegan;
  final bool isVegetarian;

  bool conformsToFilters(List<Filter> filters) {
    return filters.every((filter) {
      switch (filter) {
        case Filter.glutenFree:
          return isGlutenFree;
        case Filter.lactoseFree:
          return isLactoseFree;
        case Filter.vegetarian:
          return isVegetarian;
        case Filter.vegan:
          return isVegan;
      }
    });
  }
}
