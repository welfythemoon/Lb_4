import 'package:flutter/material.dart';
import '../data/dummy_data.dart';
import '../models/city.dart';
import '../models/category.dart';
import '../widgets/category_grid_item.dart';
import 'city_list_screen.dart';

class CategoriesScreen extends StatelessWidget {
  const CategoriesScreen({
    super.key,
    required this.cities,
    required this.onRemoveCity,
    required this.onUndoCity,
    required this.onEditCity,
  });

  final List<City> cities;
  final void Function(City city) onRemoveCity;
  final void Function(City city) onUndoCity;
  final void Function(City city) onEditCity;

  void _selectCategory(BuildContext context, Category category) {
    final filteredCities = cities
        .where((city) => city.categoryId == category.id)
        .toList();

    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (ctx) => CityListScreen(
          cities: filteredCities,
          title: category.title,
          onRemoveCity: onRemoveCity,
          onUndoCity: onUndoCity,
          onEditCity: onEditCity,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return GridView(
      padding: const EdgeInsets.all(24),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 3 / 2,
        crossAxisSpacing: 20,
        mainAxisSpacing: 20,
      ),
      children: [
        for (final category in availableCategories)
          CategoryGridItem(
            category: category,
            cityCount: cities.where((c) => c.categoryId == category.id).length,
            onSelectCategory: () {
              _selectCategory(context, category);
            },
          ),
      ],
    );
  }
}
