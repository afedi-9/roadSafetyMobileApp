import 'package:flutter/material.dart';
import 'package:google_maps_webservice/places.dart';
import 'package:flutter_typeahead/flutter_typeahead.dart';
import '../../services/location_service.dart';
import '../../theme/app_theme.dart';

class LocationSearchScreen extends StatefulWidget {
  final String initialQuery;
  final bool isOrigin;
  
  const LocationSearchScreen({
    super.key,
    this.initialQuery = '',
    required this.isOrigin,
  });

  @override
  _LocationSearchScreenState createState() => _LocationSearchScreenState();
}

class _LocationSearchScreenState extends State<LocationSearchScreen> {
  final TextEditingController _searchController = TextEditingController();
  final LocationService _locationService = LocationService();

  @override
  void initState() {
    super.initState();
    _searchController.text = widget.initialQuery;
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.isOrigin ? 'Pickup Location' : 'Destination'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            TypeAheadField<Prediction>(
              textFieldConfiguration: TextFieldConfiguration(
                controller: _searchController,
                autofocus: true,
                decoration: InputDecoration(
                  hintText: 'Search location',
                  prefixIcon: const Icon(Icons.search),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
              suggestionsCallback: (pattern) async {
                if (pattern.length > 2) {
                  return await _locationService.getPlaceSuggestions(pattern);
                }
                return [];
              },
              itemBuilder: (context, suggestion) {
                return ListTile(
                  leading: const Icon(Icons.location_on),
                  title: Text(suggestion.description ?? ''),
                );
              },
              onSuggestionSelected: (suggestion) {
                Navigator.pop(context, {
                  'description': suggestion.description,
                  'placeId': suggestion.placeId,
                });
              },
            ),
            const SizedBox(height: 16),
            ListTile(
              leading: const Icon(Icons.my_location, color: AppTheme.primaryColor),
              title: const Text('Use current location'),
              onTap: () {
                Navigator.pop(context, {
                  'description': 'Current Location',
                  'isCurrentLocation': true,
                });
              },
            ),
          ],
        ),
      ),
    );
  }
}
