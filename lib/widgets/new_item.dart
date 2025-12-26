import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../models/city.dart';

class NewItem extends StatefulWidget {
  const NewItem({super.key, this.city});

  final City? city;

  @override
  State<NewItem> createState() => _NewItemState();
}

class _NewItemState extends State<NewItem> {
  final _nameController = TextEditingController();
  final _populationController = TextEditingController();
  String _selectedCountry = 'Ukraine';
  bool _isSending = false;

  final _firebaseUrl =
      'city-ffaad-default-rtdb.europe-west1.firebasedatabase.app';

  @override
  void initState() {
    super.initState();
    if (widget.city != null) {
      _nameController.text = widget.city!.name;
      _populationController.text = widget.city!.population.toString();
      _selectedCountry = widget.city!.country;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _populationController.dispose();
    super.dispose();
  }

  void _saveItem() async {
    if (_nameController.text.isEmpty || _populationController.text.isEmpty) {
      return;
    }

    final enteredPopulation = int.tryParse(_populationController.text);
    if (enteredPopulation == null || enteredPopulation <= 0) {
      return;
    }

    setState(() {
      _isSending = true;
    });

    String catId = 'c1';
    if (_selectedCountry == 'Poland') catId = 'c2';
    if (_selectedCountry == 'France') catId = 'c3';
    if (_selectedCountry == 'USA') catId = 'c4';

    try {
      if (widget.city == null) {
        final url = Uri.https(_firebaseUrl, 'cities.json');
        final response = await http.post(
          url,
          headers: {'Content-Type': 'application/json'},
          body: json.encode({
            'name': _nameController.text,
            'country': _selectedCountry,
            'population': enteredPopulation,
            'categoryId': catId,
          }),
        );

        final Map<String, dynamic> resData = json.decode(response.body);

        if (!mounted) return;

        Navigator.of(context).pop(
          City(
            id: resData['name'],
            categoryId: catId,
            name: _nameController.text,
            country: _selectedCountry,
            population: enteredPopulation,
          ),
        );
      } else {
        final url = Uri.https(_firebaseUrl, 'cities/${widget.city!.id}.json');

        await http.patch(
          url,
          headers: {'Content-Type': 'application/json'},
          body: json.encode({
            'name': _nameController.text,
            'country': _selectedCountry,
            'population': enteredPopulation,
            'categoryId': catId,
          }),
        );

        if (!mounted) return;

        Navigator.of(context).pop(
          City(
            id: widget.city!.id,
            categoryId: catId,
            name: _nameController.text,
            country: _selectedCountry,
            population: enteredPopulation,
          ),
        );
      }
    } catch (error) {
      setState(() {
        _isSending = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Failed to save data. Please try again.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final keyboardSpace = MediaQuery.of(context).viewInsets.bottom;

    return Padding(
      padding: EdgeInsets.fromLTRB(16, 16, 16, keyboardSpace + 16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            widget.city == null ? 'Add City' : 'Edit City',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _nameController,
            decoration: const InputDecoration(labelText: 'City Name'),
            enabled: !_isSending,
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _populationController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Population'),
                  enabled: !_isSending,
                ),
              ),
              const SizedBox(width: 16),
              DropdownButton<String>(
                value: _selectedCountry,
                items: ['Ukraine', 'Poland', 'France', 'USA']
                    .map(
                      (country) => DropdownMenuItem(
                        value: country,
                        child: Text(country),
                      ),
                    )
                    .toList(),
                onChanged: _isSending
                    ? null
                    : (value) {
                        setState(() {
                          _selectedCountry = value!;
                        });
                      },
              ),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              TextButton(
                onPressed: _isSending ? null : () => Navigator.pop(context),
                child: const Text('Cancel'),
              ),
              const SizedBox(width: 8),
              ElevatedButton(
                onPressed: _isSending ? null : _saveItem,
                child: _isSending
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Text(widget.city == null ? 'Add' : 'Save'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
