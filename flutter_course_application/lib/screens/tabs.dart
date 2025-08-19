import 'package:flutter/material.dart';
import 'package:flutter_course_application/providers/filters_provider.dart';
import 'package:flutter_course_application/screens/categories.dart';
import 'package:flutter_course_application/screens/filters.dart';
import 'package:flutter_course_application/screens/meals.dart';
import 'package:flutter_course_application/widgets/main_drawer.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

enum DrawerLink { meals, filters }

class TabsScreen extends ConsumerStatefulWidget {
  const TabsScreen({super.key});

  @override
  TabsScreenState createState() {
    return TabsScreenState();
  }
}

class TabsScreenState extends ConsumerState<TabsScreen> {
  int _selectedPageIndex = 0;

  void _selectPage(int index) {
    setState(() {
      _selectedPageIndex = index;
    });
  }

  void _setScreen(DrawerLink identifier) {
    Navigator.of(context).pop();
    switch (identifier) {
      case DrawerLink.meals:
        break;
      case DrawerLink.filters:
        Navigator.of(context).push<Map<Filter, bool>>(
          MaterialPageRoute(builder: (meal) => const FiltersScreen()),
        );

        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final meals = ref.watch(filteredMealsProvider);
    Widget activePage;
    String activePageTitle;
    switch (_selectedPageIndex) {
      case 0:
        activePageTitle = "Categories";
        activePage = CategoriesScreen(
          meals: meals,
        );
        break;
      case 1:
        activePageTitle = "Favorites";
        activePage = MealsScreen(
          meals: meals,
        );
        break;
      default:
        throw Exception();
    }

    return Scaffold(
      body: activePage,
      appBar: AppBar(
        title: Text(activePageTitle),
      ),
      drawer: MainDrawer(
        onSelectScreen: _setScreen,
      ),
      bottomNavigationBar: BottomNavigationBar(
        onTap: _selectPage,
        currentIndex: _selectedPageIndex,
        items: const [
          BottomNavigationBarItem(
              icon: Icon(Icons.set_meal), label: 'Categories'),
          BottomNavigationBarItem(icon: Icon(Icons.star), label: 'Favorites'),
        ],
      ),
    );
  }
}
