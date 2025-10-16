import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import 'package:myfirst_app/theme/app_theme.dart';

class ReportHazardScreen extends StatefulWidget {
  const ReportHazardScreen({super.key});

  @override
  _ReportHazardScreenState createState() => _ReportHazardScreenState();
}

class _ReportHazardScreenState extends State<ReportHazardScreen> {
  final _formKey = GlobalKey<FormState>();
  String _hazardType = 'pothole';
  final TextEditingController _descriptionController = TextEditingController();
  XFile? _hazardImage;
  bool _isLoading = false;
  Position? _currentPosition;
  final ImagePicker _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    _getCurrentLocation();
  }

  @override
  void dispose() {
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _getCurrentLocation() async {
    try {
      final position = await Geolocator.getCurrentPosition();
      setState(() {
        _currentPosition = position;
      });
    } catch (e) {
      print('Error getting location: $e');
    }
  }

  Future<void> _pickImage() async {
    final XFile? image = await _picker.pickImage(
      source: ImageSource.camera,
      imageQuality: 80,
    );
    if (image != null) {
      setState(() => _hazardImage = image);
    }
  }

  void _submitReport() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);
    
    try {
      // TODO: Implement actual hazard submission logic
      await Future.delayed(const Duration(seconds: 2)); // Simulate API call
      
      if (!mounted) return;
      
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Hazard reported successfully!'),
          backgroundColor: Colors.green,
        ),
      );
      
      Navigator.pop(context, true); // Return success
    } catch (e) {
      if (!mounted) return;
      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to submit report: ${e.toString()}'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Report Hazard'),
        backgroundColor: AppTheme.primaryColor,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Hazard Type Selection
              Text('Hazard Type', style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 8),
              _buildHazardTypeSelector(),
              const SizedBox(height: 24),
              
              // Photo Section
              Text('Add Photo', style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 8),
              _buildImagePicker(),
              const SizedBox(height: 24),
              
              // Description
              Text('Description (Optional)', style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 8),
              TextFormField(
                decoration: InputDecoration(
                  hintText: 'Describe the hazard...',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  filled: true,
                  fillColor: Colors.grey[100],
                ),
                maxLines: 4,
                controller: _descriptionController,
              ),
              const SizedBox(height: 24),
              
              // Location
              _buildLocationInfo(),
              const SizedBox(height: 32),
              
              // Submit Button
              ElevatedButton(
                onPressed: _isLoading ? null : _submitReport,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: _isLoading
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                        ),
                      )
                    : const Text(
                        'SUBMIT REPORT',
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHazardTypeSelector() {
    final List<Map<String, dynamic>> hazardTypes = [
      {'icon': Icons.public, 'label': 'Pothole', 'value': 'pothole', 'color': Colors.orange},
      {'icon': Icons.warning, 'label': 'Road Damage', 'value': 'road_damage', 'color': Colors.amber},
      {'icon': Icons.block, 'label': 'Obstruction', 'value': 'obstruction', 'color': Colors.red},
      {'icon': Icons.car_repair, 'label': 'Accident', 'value': 'accident', 'color': Colors.red},
      {'icon': Icons.water_drop, 'label': 'Flooding', 'value': 'flooding', 'color': Colors.blue},
    ];

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: hazardTypes.map((type) {
        final isSelected = _hazardType == type['value'];
        return ChoiceChip(
          label: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(type['icon'] as IconData, color: type['color'] as Color, size: 18),
              const SizedBox(width: 8),
              Text(type['label'] as String),
            ],
          ),
          selected: isSelected,
          onSelected: (selected) {
            setState(() => _hazardType = type['value'] as String);
          },
          backgroundColor: Colors.grey[200],
          selectedColor: Colors.blue[50],
          labelStyle: TextStyle(
            color: isSelected ? Colors.red[800] : Colors.grey[800],
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
          ),
          side: BorderSide(
            color: isSelected ? Colors.red[300]! : Colors.grey[300]!,
          ),
        );
      }).toList(),
    );
  }

  Widget _buildImagePicker() {
    return GestureDetector(
      onTap: _pickImage,
      child: Container(
        height: 200,
        decoration: BoxDecoration(
          color: Colors.grey[200],
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.grey[300]!),
        ),
        child: _hazardImage == null
            ? Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.camera_alt, size: 48, color: Colors.grey),
                  const SizedBox(height: 12),
                  Text(
                    'Tap to take a photo',
                    style: TextStyle(color: Colors.grey[600], fontSize: 16),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Recommended for better reporting',
                    style: TextStyle(color: Colors.grey[500], fontSize: 12),
                  ),
                ],
              )
            : ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.file(
                  File(_hazardImage!.path),
                  fit: BoxFit.cover,
                  width: double.infinity,
                ),
              ),
      ),
    );
  }

  Widget _buildLocationInfo() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.blue[50],
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.blue[100]!),
      ),
      child: Row(
        children: [
          const Icon(Icons.location_on, color: Colors.blue, size: 24),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Your Location',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Colors.blue,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  _currentPosition != null
                      ? '${_currentPosition!.latitude.toStringAsFixed(6)}, ${_currentPosition!.longitude.toStringAsFixed(6)}'
                      : 'Fetching location...',
                  style: const TextStyle(fontSize: 13, color: Colors.blueGrey),
                ),
                if (_currentPosition == null) ...[
                  const SizedBox(height: 8),
                  LinearProgressIndicator(
                    backgroundColor: Colors.blue[100],
                    valueColor: const AlwaysStoppedAnimation<Color>(Colors.blue),
                    minHeight: 2,
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
