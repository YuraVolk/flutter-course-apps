import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_course_forms/data/categories.dart';
import 'package:http/http.dart' as http;
import 'package:flutter_course_forms/models/grocery_item.dart';
import 'package:flutter_course_forms/widgets/new_item.dart';

class GroceryList extends StatefulWidget {
  const GroceryList({super.key});

  @override
  State<GroceryList> createState() => _GroceryListState();
}

class _GroceryListState extends State<GroceryList> {
  List<GroceryItem> _groceryItems = [];
  var _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadItems().then((loadedItems) {
      _groceryItems = loadedItems;
      setState(() {
        _isLoading = false;
      });
    });
  }

  Future<List<GroceryItem>> _loadItems() async {
    final url = Uri.https(
      "flutter-course-shopping-55ab9-default-rtdb.europe-west1.firebasedatabase.app",
      "shopping-list.json",
    );

    try {
      final response = await http.get(url);
      if (response.statusCode >= 400) {
        setState(() {
          _error = 'Failed to fetch data. Please try again later';
        });

        return [];
      }

      if (response.body == 'null') {
        return [];
      }

      final Map<String, dynamic> listData = json.decode(response.body);
      final List<GroceryItem> loadedItems = [];
      for (final item in listData.entries) {
        loadedItems.add(
          GroceryItem(
            id: item.key,
            name: item.value['name'],
            quantity: item.value['quantity'],
            category: categories.values.firstWhere(
              (category) => item.value['category'] == category.name,
            ),
          ),
        );
      }

      return loadedItems;
    } catch (error) {
      setState(() {
        _error = 'Something went wrong! Please try again later';
      });

      return [];
    }
  }

  void _addItem() async {
    final groceryItem = await Navigator.of(context).push<GroceryItem>(
      MaterialPageRoute(
        builder: (ctx) => const NewItem(),
      ),
    );

    if (groceryItem != null) {
      setState(() {
        _groceryItems.add(groceryItem);
      });
    }
  }

  void _deleteItem(int index) async {
    final item = _groceryItems[index];
    final url = Uri.https(
      "flutter-course-shopping-55ab9-default-rtdb.europe-west1.firebasedatabase.app",
      "shopping-list/${item.id}.json",
    );

    setState(() {
      _groceryItems.remove(item);
    });

    final response = await http.delete(url);
    if (response.statusCode >= 400) {
      setState(() {
        _groceryItems.insert(index, item);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    Widget content;
    if (_error != null) {
      content = Center(child: Text(_error!));
    } else if (_isLoading) {
      content = const Center(child: CircularProgressIndicator());
    } else if (_groceryItems.isEmpty) {
      content = const Center(
        child: Text('No grocery items added'),
      );
    } else {
      content = ListView.builder(
        itemCount: _groceryItems.length,
        itemBuilder: (ctx, index) => Dismissible(
          key: ValueKey(_groceryItems[index].id),
          child: ListTile(
            title: Text(_groceryItems[index].name),
            leading: Container(
              width: 24,
              height: 24,
              color: _groceryItems[index].category.color,
            ),
            trailing: Text(
              _groceryItems[index].quantity.toString(),
            ),
          ),
          onDismissed: (direction) {
            _deleteItem(index);
          },
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Your Groceries'),
        actions: [
          IconButton(
            onPressed: _addItem,
            icon: const Icon(Icons.add),
          ),
        ],
      ),
      body: content,
    );
  }
}
