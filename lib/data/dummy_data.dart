import 'package:flutter/material.dart';
import '../models/category.dart';
import '../models/city.dart';

const availableCategories = [
  Category(id: 'c1', title: 'Ukraine', color: Colors.blue, icon: Icons.flag),
  Category(
    id: 'c2',
    title: 'Poland',
    color: Colors.red,
    icon: Icons.location_city,
  ),
  Category(
    id: 'c3',
    title: 'France',
    color: Colors.purple,
    icon: Icons.local_cafe,
  ),
  Category(id: 'c4', title: 'USA', color: Colors.green, icon: Icons.business),
];

final List<City> initialCities = [
  City(
    id: '1',
    categoryId: 'c1',
    name: 'Kyiv',
    country: 'Ukraine',
    population: 2952000,
  ),
  City(
    id: '2',
    categoryId: 'c1',
    name: 'Lviv',
    country: 'Ukraine',
    population: 717000,
  ),
  City(
    id: '3',
    categoryId: 'c2',
    name: 'Warsaw',
    country: 'Poland',
    population: 1765000,
  ),
  City(
    id: '4',
    categoryId: 'c2',
    name: 'Krakow',
    country: 'Poland',
    population: 769000,
  ),
  City(
    id: '5',
    categoryId: 'c3',
    name: 'Paris',
    country: 'France',
    population: 2161000,
  ),
  City(
    id: '6',
    categoryId: 'c4',
    name: 'New York',
    country: 'USA',
    population: 8468000,
  ),
];
