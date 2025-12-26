import 'package:flutter/material.dart';
import 'dart:math';
import '../models/city.dart';
import '../widgets/city_card.dart';
import '../widgets/new_item.dart';

class CityListScreen extends StatefulWidget {
  const CityListScreen({
    super.key,
    required this.cities,
    this.title,
    required this.onRemoveCity,
    required this.onUndoCity,
    required this.onEditCity,
  });

  final List<City> cities;
  final String? title;

  final void Function(City city) onRemoveCity;
  final void Function(City city) onUndoCity;
  final void Function(City city) onEditCity;

  @override
  State<CityListScreen> createState() => _CityListScreenState();
}

class _CityListScreenState extends State<CityListScreen> {
  late List<City> _currentCities;

  @override
  void initState() {
    super.initState();
    _currentCities = List.of(widget.cities);
  }

  @override
  void didUpdateWidget(CityListScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.cities != oldWidget.cities) {
      _currentCities = List.of(widget.cities);
    }
  }

  void _openEditOverlay(City city) async {
    final editedCity = await showModalBottomSheet<City>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => NewItem(city: city),
    );

    if (editedCity != null) {
      setState(() {
        final index = _currentCities.indexWhere((c) => c.id == city.id);
        if (index >= 0) {
          _currentCities[index] = editedCity;
        }
      });
      widget.onEditCity(editedCity);
    }
  }

  @override
  Widget build(BuildContext context) {
    Widget content = _currentCities.isEmpty
        ? const Center(child: Text('There are no cities here yet.'))
        : ListView.builder(
            itemCount: _currentCities.length,
            itemBuilder: (context, index) {
              final city = _currentCities[index];

              final maxPop = _currentCities.isEmpty
                  ? 0
                  : _currentCities.map((e) => e.population).reduce(max);
              final isLargest = city.population == maxPop;

              return Dismissible(
                key: ValueKey(city.id),
                background: Container(
                  color: Colors.red.shade100,
                  alignment: Alignment.centerRight,
                  padding: const EdgeInsets.only(right: 20),
                  child: const Icon(Icons.delete, color: Colors.red),
                ),
                direction: DismissDirection.endToStart,
                onDismissed: (direction) {
                  final removedCity = city;
                  final removedIndex = index;

                  setState(() {
                    _currentCities.removeAt(index);
                  });

                  widget.onRemoveCity(removedCity);

                  ScaffoldMessenger.of(context).clearSnackBars();
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      duration: const Duration(seconds: 3),
                      content: Text('${removedCity.name} deleted'),
                      action: SnackBarAction(
                        label: 'UNDO',
                        onPressed: () {
                          widget.onUndoCity(removedCity);

                          if (mounted) {
                            setState(() {
                              _currentCities.insert(removedIndex, removedCity);
                            });
                          }
                        },
                      ),
                    ),
                  );
                },
                child: InkWell(
                  onTap: () => _openEditOverlay(city),
                  child: CityCard(city: city, isLargest: isLargest),
                ),
              );
            },
          );

    if (widget.title != null) {
      return Scaffold(
        appBar: AppBar(title: Text(widget.title!)),
        body: content,
      );
    }

    return content;
  }
}
