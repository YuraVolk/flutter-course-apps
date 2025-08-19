import "package:flutter_course_application/data/dummy_data.dart";
import "package:flutter_riverpod/flutter_riverpod.dart";

final mealsProvider = Provider((ref) {
  return dummyMeals;
});
