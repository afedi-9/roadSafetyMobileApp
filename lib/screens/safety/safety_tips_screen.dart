import 'package:flutter/material.dart';
import 'package:myfirst_app/config/supabase_config.dart';

class SafetyTip {
  final String id;
  final String title;
  final String description;
  final IconData icon;
  final Color color;
  bool isFavorite;
  final List<String> tags;

  SafetyTip({
    required this.id,
    required this.title,
    required this.description,
    required this.icon,
    required this.color,
    this.isFavorite = false,
    List<String>? tags,
  }) : tags = tags ?? [];

  // Create a copy with method for toggling favorite
  SafetyTip copyWith({
    bool? isFavorite,
  }) {
    return SafetyTip(
      id: id,
      title: title,
      description: description,
      icon: icon,
      color: color,
      isFavorite: isFavorite ?? this.isFavorite,
      tags: tags,
    );
  }
}

class SafetyTipsScreen extends StatefulWidget {
  const SafetyTipsScreen({super.key});

  @override
  _SafetyTipsScreenState createState() => _SafetyTipsScreenState();
}

class _SafetyTipsScreenState extends State<SafetyTipsScreen> {

  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  bool _showFavoritesOnly = false;
  bool _isLoading = true;
  String? _error;
  
  List<SafetyTip> _safetyTips = [];

  @override
  void initState() {
    super.initState();
    _loadSafetyTips();
  }

  Future<void> _loadSafetyTips() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final response = await supabase
          .from('safety_tips')
          .select()
          .order('priority', ascending: true);

      final tips = (response as List).map((data) {
        return SafetyTip(
          id: data['id'].toString(),
          title: data['title'],
          description: data['content'] ?? '',
          icon: _getIconFromCategory(data['category']),
          color: _getColorFromCategory(data['category']),
          tags: [data['category']], // Use category as tag since no tags column
        );
      }).toList();

      setState(() {
        _safetyTips = tips;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _error = 'Failed to load safety tips: $e';
        _isLoading = false;
      });
      debugPrint('❌ Error loading safety tips: $e');
    }
  }

  IconData _getIconFromCategory(String? category) {
    switch (category?.toLowerCase()) {
      case 'driving':
        return Icons.directions_car;
      case 'vehicle':
        return Icons.build;
      case 'weather':
        return Icons.cloud_queue;
      case 'emergency':
        return Icons.warning;
      case 'general':
        return Icons.info;
      default:
        return Icons.lightbulb;
    }
  }

  Color _getColorFromCategory(String? category) {
    switch (category?.toLowerCase()) {
      case 'driving':
        return Colors.blue;
      case 'vehicle':
        return Colors.green;
      case 'weather':
        return Colors.teal;
      case 'emergency':
        return Colors.red;
      case 'general':
        return Colors.orange;
      default:
        return Colors.grey;
    }
  }

  List<SafetyTip> get _filteredTips {
    return _safetyTips.where((tip) {
      final matchesSearch = _searchQuery.isEmpty ||
          tip.title.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          tip.description.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          tip.tags.any((tag) => tag.toLowerCase().contains(_searchQuery.toLowerCase()));
      
      if (_showFavoritesOnly) {
        return matchesSearch && tip.isFavorite;
      }
      return matchesSearch;
    }).toList();
  }

  void _toggleFavorite(String tipId) {
    setState(() {
      final index = _safetyTips.indexWhere((tip) => tip.id == tipId);
      if (index != -1) {
        _safetyTips[index] = _safetyTips[index].copyWith(
          isFavorite: !_safetyTips[index].isFavorite,
        );
      }
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final filteredTips = _filteredTips;
    
    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text('Safety Tips'),
        elevation: 0,
        actions: [
          IconButton(
            icon: Icon(
              _showFavoritesOnly ? Icons.favorite : Icons.favorite_border,
              color: _showFavoritesOnly ? Colors.red : Colors.white,
            ),
            onPressed: () {
              setState(() {
                _showFavoritesOnly = !_showFavoritesOnly;
              });
            },
            tooltip: _showFavoritesOnly ? 'Show All Tips' : 'Show Favorites Only',
          ),
        ],
      ),
      body: Column(
        children: [
          // Search Bar
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: TextField(
              controller: _searchController,
              style: theme.textTheme.bodyMedium,
              decoration: InputDecoration(
                hintText: 'Search safety tips...',
                hintStyle: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.hintColor,
                ),
                prefixIcon: Icon(Icons.search, color: theme.hintColor),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(30),
                  borderSide: BorderSide.none,
                ),
                filled: true,
                fillColor: theme.cardColor,
                contentPadding: const EdgeInsets.symmetric(vertical: 0, horizontal: 20),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _searchController.clear();
                          setState(() {
                            _searchQuery = '';
                          });
                        },
                        color: theme.hintColor,
                      )
                    : null,
              ),
              onChanged: (value) {
                setState(() {
                  _searchQuery = value;
                });
              },
            ),
          ),
          
          // Filter Chips
          SizedBox(
            height: 50,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              children: [
                _buildFilterChip('All', ''),
                _buildFilterChip('Driving', 'driving'),
                _buildFilterChip('Vehicle', 'vehicle'),
                _buildFilterChip('Weather', 'weather'),
                _buildFilterChip('Emergency', 'emergency'),
                _buildFilterChip('General', 'general'),
              ],
            ),
          ),
          
          // Tips Count
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
            child: Text(
              '${filteredTips.length} ${filteredTips.length == 1 ? 'tip' : 'tips'} found',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Colors.grey[600],
              ),
            ),
          ),
          
          // Tips List
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _error != null
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.error_outline, size: 64, color: Colors.red),
                        const SizedBox(height: 16),
                        Text(_error!, textAlign: TextAlign.center),
                        const SizedBox(height: 16),
                        ElevatedButton(
                          onPressed: _loadSafetyTips,
                          child: const Text('Retry'),
                        ),
                      ],
                    ),
                  )
                : filteredTips.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          _showFavoritesOnly ? Icons.favorite_border : Icons.search_off,
                          size: 64,
                          color: Colors.grey[400],
                        ),
                        const SizedBox(height: 16),
                        Text(
                          _showFavoritesOnly 
                              ? 'No favorite tips yet!'
                              : 'No tips found for "$_searchQuery"',
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            color: Colors.grey[600],
                          ),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.only(bottom: 16.0),
                    itemCount: filteredTips.length,
                    itemBuilder: (context, index) {
                      final tip = filteredTips[index];
                      return _buildTipCard(context, tip);
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChip(String label, String filter) {
    final theme = Theme.of(context);
    final isSelected = _searchQuery == filter;
    
    return Padding(
      padding: const EdgeInsets.only(right: 8.0),
      child: FilterChip(
        label: Text(
          label,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: isSelected ? theme.colorScheme.onPrimary : null,
          ),
        ),
        selected: isSelected,
        backgroundColor: theme.cardColor,
        selectedColor: theme.primaryColor,
        checkmarkColor: theme.colorScheme.onPrimary,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(
            color: isSelected ? theme.primaryColor : Colors.grey[300]!,
            width: 1.0,
          ),
        ),
        onSelected: (selected) {
          setState(() {
            _searchQuery = selected ? filter : '';
            _searchController.text = _searchQuery;
          });
        },
      ),
    );
  }

  Widget _buildTipCard(BuildContext context, SafetyTip tip) {
    return Card(
      elevation: 2,
      margin: const EdgeInsets.only(bottom: 16.0),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12.0),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: tip.color.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(tip.icon, color: tip.color, size: 24),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Text(
                    tip.title,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                IconButton(
                  icon: Icon(
                    tip.isFavorite ? Icons.favorite : Icons.favorite_border,
                    color: tip.isFavorite ? Colors.red : Colors.grey,
                  ),
                  onPressed: () => _toggleFavorite(tip.id),
                  tooltip: tip.isFavorite ? 'Remove from favorites' : 'Add to favorites',
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              tip.description,
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey[700],
                height: 1.5,
              ),
            ),
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: () {
                  // TODO: Navigate to detailed tip view
                  _showTipDetails(context, tip);
                },
                child: const Text('LEARN MORE'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showTipDetails(BuildContext context, SafetyTip tip) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.9,
        minChildSize: 0.5,
        maxChildSize: 0.9,
        expand: false,
        builder: (_, controller) => SingleChildScrollView(
          controller: controller,
          child: Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    margin: const EdgeInsets.only(bottom: 20),
                    decoration: BoxDecoration(
                      color: Colors.grey[300],
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: tip.color.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(tip.icon, color: tip.color, size: 32),
                    ),
                    const SizedBox(width: 16),
                    Text(
                      tip.title,
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                Text(
                  tip.description,
                  style: const TextStyle(
                    fontSize: 16,
                    height: 1.6,
                  ),
                ),
                const SizedBox(height: 24),
                const Text(
                  'Additional Tips',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),
                _buildTipBulletPoint('Always keep both hands on the wheel'),
                _buildTipBulletPoint('Use turn signals well in advance'),
                _buildTipBulletPoint('Regularly check your mirrors'),
                _buildTipBulletPoint('Avoid distractions while driving'),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () => Navigator.pop(context),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: tip.color,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text(
                      'GOT IT',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTipBulletPoint(String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.only(top: 4.0, right: 8.0),
            child: Icon(Icons.circle, size: 8, color: Colors.grey),
          ),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(fontSize: 15, height: 1.5),
            ),
          ),
        ],
      ),
    );
  }
}
