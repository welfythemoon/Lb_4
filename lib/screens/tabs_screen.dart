import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../models/city.dart';
import 'categories_screen.dart';
import 'city_list_screen.dart';
import '../widgets/new_item.dart';

class TabsScreen extends StatefulWidget {
  final void Function() onToggleTheme;
  final bool isDarkMode;

  const TabsScreen({
    super.key,
    required this.onToggleTheme,
    required this.isDarkMode,
  });

  @override
  State<TabsScreen> createState() => _TabsScreenState();
}

class _TabsScreenState extends State<TabsScreen> {
  int _selectedPageIndex = 0;
  List<City> _cities = [];
  bool _isLoading = true;
  String? _error;

  final _firebaseUrl =
      'city-ffaad-default-rtdb.europe-west1.firebasedatabase.app';

  @override
  void initState() {
    super.initState();
    _loadItems();
  }

  void _loadItems() async {
    final url = Uri.https(_firebaseUrl, 'cities.json');

    try {
      final response = await http.get(url);

      if (response.statusCode >= 400) {
        setState(() {
          _error = 'Failed to fetch data. Please try again later.';
          _isLoading = false;
        });
        return;
      }

      if (response.body == 'null') {
        setState(() {
          _isLoading = false;
          _cities = [];
        });
        return;
      }

      final Map<String, dynamic> listData = json.decode(response.body);
      final List<City> loadedItems = [];

      for (final item in listData.entries) {
        loadedItems.add(
          City(
            id: item.key,
            categoryId: item.value['categoryId'],
            name: item.value['name'],
            country: item.value['country'],
            population: item.value['population'],
          ),
        );
      }

      setState(() {
        _cities = loadedItems;
        _isLoading = false;
      });
    } catch (error) {
      setState(() {
        _error = 'Something went wrong! Check your internet connection.';
        _isLoading = false;
      });
    }
  }

  void _addCity(City city) {
    setState(() {
      _cities.add(city);
    });
  }

  void _removeCity(City city) async {
    final cityIndex = _cities.indexOf(city);

    setState(() {
      _cities.remove(city);
    });

    ScaffoldMessenger.of(context).clearSnackBars();
    final snackBarController = ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        duration: const Duration(seconds: 3),
        content: Text('${city.name} deleted'),
        action: SnackBarAction(
          label: 'UNDO',
          onPressed: () {
            setState(() {
              _cities.insert(cityIndex, city);
            });
          },
        ),
      ),
    );

    final reason = await snackBarController.closed;

    if (reason != SnackBarClosedReason.action) {
      final url = Uri.https(_firebaseUrl, 'cities/${city.id}.json');
      try {
        final response = await http.delete(url);

        if (response.statusCode >= 400) {
          setState(() {
            _cities.insert(cityIndex, city);
          });
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Could not delete city on server.')),
            );
          }
        }
      } catch (error) {
        setState(() {
          _cities.insert(cityIndex, city);
        });
      }
    }
  }

  void _undoDeleteCity(City city) {}

  void _editCity(City updatedCity) {
    setState(() {
      final index = _cities.indexWhere((c) => c.id == updatedCity.id);
      if (index >= 0) {
        _cities[index] = updatedCity;
      }
    });
  }

  void _selectPage(int index) {
    setState(() {
      _selectedPageIndex = index;
    });
  }

  void _openAddCityOverlay() async {
    final result = await showModalBottomSheet<City>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => const NewItem(),
    );

    if (result != null) {
      _addCity(result);
    }
  }

  @override
  Widget build(BuildContext context) {
    Widget activePage;

    if (_error != null) {
      activePage = Center(child: Text(_error!));
    } else if (_isLoading) {
      activePage = const Center(child: CircularProgressIndicator());
    } else {
      activePage = CategoriesScreen(
        cities: _cities,
        onRemoveCity: _removeCity,
        onUndoCity: _undoDeleteCity,
        onEditCity: _editCity,
      );
    }

    String activePageTitle = 'Categories';

    if (_selectedPageIndex == 1) {
      if (_error != null) {
        activePage = Center(child: Text(_error!));
      } else if (_isLoading) {
        activePage = const Center(child: CircularProgressIndicator());
      } else {
        activePage = CityListScreen(
          cities: _cities,
          onRemoveCity: _removeCity,
          onUndoCity: _undoDeleteCity,
          onEditCity: _editCity,
        );
      }
      activePageTitle = 'All Cities';
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(activePageTitle),
        actions: [
          IconButton(
            onPressed: widget.onToggleTheme,
            icon: Icon(widget.isDarkMode ? Icons.light_mode : Icons.dark_mode),
          ),
          IconButton(
            onPressed: _openAddCityOverlay,
            icon: const Icon(Icons.add),
          ),
        ],
      ),
      body: activePage,
      bottomNavigationBar: BottomNavigationBar(
        onTap: _selectPage,
        currentIndex: _selectedPageIndex,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.category),
            label: 'Categories',
          ),
          BottomNavigationBarItem(icon: Icon(Icons.list), label: 'All Cities'),
        ],
      ),
    );
  }
}
