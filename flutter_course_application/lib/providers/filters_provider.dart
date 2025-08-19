import 'package:flutter_course_application/providers/meals_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

enum Filter {
  glutenFree(title: "Gluten-free", subtitle: "Only include gluten-free meals."),
  lactoseFree(
    title: "Lactose-free",
    subtitle: "Only include lactose-free meals.",
  ),
  vegetarian(title: "Vegetarian", subtitle: "Only include vegetarian meals."),
  vegan(title: "Vegan", subtitle: "Only include vegan meals.");

  const Filter({required this.title, required this.subtitle});

  final String title;
  final String subtitle;
}

class FiltersNotifier extends StateNotifier<Map<Filter, bool>> {
  FiltersNotifier()
      : super({
          Filter.glutenFree: false,
          Filter.lactoseFree: false,
          Filter.vegetarian: false,
          Filter.vegan: false,
        });

  void setFilter(Filter filter, bool isActive) {
    state = {...state, filter: isActive};
  }

  void setFilters(Map<Filter, bool> chosenFilters) {
    state = chosenFilters;
  }
}

final filtersProvider =
    StateNotifierProvider<FiltersNotifier, Map<Filter, bool>>((ref) {
  return FiltersNotifier();
});

final filteredMealsProvider = Provider((ref) {
  final meals = ref.watch(mealsProvider);
  final filters = {...ref.watch(filtersProvider)};
  filters.removeWhere((_, value) => !value);
  final activeFilters = filters.keys.toList();
  final filteredMeals =
      meals.where((meal) => meal.conformsToFilters(activeFilters)).toList();
  return filteredMeals;
});
