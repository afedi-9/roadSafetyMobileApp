import 'package:flutter/material.dart';
import 'package:myfirst_app/config/supabase_config.dart';

class SafetyTipsManagementScreen extends StatefulWidget {
  const SafetyTipsManagementScreen({super.key});

  @override
  State<SafetyTipsManagementScreen> createState() => _SafetyTipsManagementScreenState();
}

class _SafetyTipsManagementScreenState extends State<SafetyTipsManagementScreen> {
  List<Map<String, dynamic>> _tips = [];
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadTips();
  }

  Future<void> _loadTips() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final response = await supabase
          .from('safety_tips')
          .select()
          .order('priority', ascending: true);

      setState(() {
        _tips = List<Map<String, dynamic>>.from(response);
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _error = 'Failed to load tips: $e';
        _isLoading = false;
      });
      debugPrint('❌ Error loading tips: $e');
    }
  }

  Future<void> _deleteTip(String id) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Tip'),
        content: const Text('Are you sure you want to delete this safety tip?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('CANCEL'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('DELETE'),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    try {
      await supabase.from('safety_tips').delete().eq('id', id);
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('✅ Tip deleted successfully')),
        );
      }
      
      await _loadTips();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('❌ Error: $e')),
        );
      }
    }
  }

  Future<void> _toggleActive(String id, bool currentStatus) async {
    try {
      await supabase
          .from('safety_tips')
          .update({'is_active': !currentStatus})
          .eq('id', id);
      
      await _loadTips();
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(!currentStatus ? '✅ Tip activated' : '⚠️ Tip deactivated'),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('❌ Error: $e')),
        );
      }
    }
  }

  void _showAddEditDialog({Map<String, dynamic>? tip}) {
    showDialog(
      context: context,
      builder: (context) => AddEditTipDialog(
        tip: tip,
        onSaved: () {
          Navigator.pop(context);
          _loadTips();
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Manage Safety Tips'),
        elevation: 0,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.error_outline, size: 64, color: Colors.red),
                      const SizedBox(height: 16),
                      Text(_error!),
                      const SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: _loadTips,
                        child: const Text('Retry'),
                      ),
                    ],
                  ),
                )
              : _tips.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.lightbulb_outline, size: 64, color: Colors.grey),
                          const SizedBox(height: 16),
                          const Text('No safety tips yet'),
                          const SizedBox(height: 16),
                          ElevatedButton.icon(
                            onPressed: () => _showAddEditDialog(),
                            icon: const Icon(Icons.add),
                            label: const Text('Add First Tip'),
                          ),
                        ],
                      ),
                    )
                  : RefreshIndicator(
                      onRefresh: _loadTips,
                      child: ListView.builder(
                        padding: const EdgeInsets.all(16),
                        itemCount: _tips.length,
                        itemBuilder: (context, index) {
                          final tip = _tips[index];
                          final isActive = tip['is_active'] ?? true;
                          
                          return Card(
                            margin: const EdgeInsets.only(bottom: 12),
                            child: ListTile(
                              leading: CircleAvatar(
                                backgroundColor: _getCategoryColor(tip['category']),
                                child: Icon(
                                  _getCategoryIcon(tip['category']),
                                  color: Colors.white,
                                ),
                              ),
                              title: Text(
                                tip['title'],
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: isActive ? Colors.black : Colors.grey,
                                ),
                              ),
                              subtitle: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const SizedBox(height: 4),
                                  Text(
                                    tip['content'],
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      color: isActive ? Colors.grey[700] : Colors.grey,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Row(
                                    children: [
                                      Chip(
                                        label: Text(
                                          tip['category'].toString().toUpperCase(),
                                          style: const TextStyle(fontSize: 10),
                                        ),
                                        backgroundColor: _getCategoryColor(tip['category']).withOpacity(0.2),
                                        padding: EdgeInsets.zero,
                                        materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                      ),
                                      const SizedBox(width: 8),
                                      Text(
                                        'Priority: ${tip['priority']}',
                                        style: TextStyle(
                                          fontSize: 12,
                                          color: Colors.grey[600],
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      if (!isActive)
                                        const Chip(
                                          label: Text('INACTIVE', style: TextStyle(fontSize: 10)),
                                          backgroundColor: Colors.red,
                                          labelStyle: TextStyle(color: Colors.white),
                                          padding: EdgeInsets.zero,
                                          materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                        ),
                                    ],
                                  ),
                                ],
                              ),
                              trailing: PopupMenuButton(
                                itemBuilder: (context) => [
                                  const PopupMenuItem(
                                    value: 'edit',
                                    child: Row(
                                      children: [
                                        Icon(Icons.edit, size: 20),
                                        SizedBox(width: 8),
                                        Text('Edit'),
                                      ],
                                    ),
                                  ),
                                  PopupMenuItem(
                                    value: 'toggle',
                                    child: Row(
                                      children: [
                                        Icon(
                                          isActive ? Icons.visibility_off : Icons.visibility,
                                          size: 20,
                                        ),
                                        const SizedBox(width: 8),
                                        Text(isActive ? 'Deactivate' : 'Activate'),
                                      ],
                                    ),
                                  ),
                                  const PopupMenuItem(
                                    value: 'delete',
                                    child: Row(
                                      children: [
                                        Icon(Icons.delete, size: 20, color: Colors.red),
                                        SizedBox(width: 8),
                                        Text('Delete', style: TextStyle(color: Colors.red)),
                                      ],
                                    ),
                                  ),
                                ],
                                onSelected: (value) {
                                  switch (value) {
                                    case 'edit':
                                      _showAddEditDialog(tip: tip);
                                      break;
                                    case 'toggle':
                                      _toggleActive(tip['id'].toString(), isActive);
                                      break;
                                    case 'delete':
                                      _deleteTip(tip['id'].toString());
                                      break;
                                  }
                                },
                              ),
                              isThreeLine: true,
                            ),
                          );
                        },
                      ),
                    ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddEditDialog(),
        icon: const Icon(Icons.add),
        label: const Text('Add Tip'),
      ),
    );
  }

  IconData _getCategoryIcon(String? category) {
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

  Color _getCategoryColor(String? category) {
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
}

// ============================================
// ADD/EDIT TIP DIALOG
// ============================================

class AddEditTipDialog extends StatefulWidget {
  final Map<String, dynamic>? tip;
  final VoidCallback onSaved;

  const AddEditTipDialog({
    super.key,
    this.tip,
    required this.onSaved,
  });

  @override
  State<AddEditTipDialog> createState() => _AddEditTipDialogState();
}

class _AddEditTipDialogState extends State<AddEditTipDialog> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _titleController;
  late TextEditingController _contentController;
  late TextEditingController _priorityController;
  String _selectedCategory = 'general';
  bool _isActive = true;
  bool _isSaving = false;

  final List<String> _categories = [
    'general',
    'driving',
    'vehicle',
    'weather',
    'emergency',
  ];

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.tip?['title'] ?? '');
    _contentController = TextEditingController(text: widget.tip?['content'] ?? '');
    _priorityController = TextEditingController(
      text: widget.tip?['priority']?.toString() ?? '10',
    );
    _selectedCategory = widget.tip?['category'] ?? 'general';
    _isActive = widget.tip?['is_active'] ?? true;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _contentController.dispose();
    _priorityController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSaving = true);

    try {
      final data = {
        'title': _titleController.text.trim(),
        'content': _contentController.text.trim(),
        'category': _selectedCategory,
        'priority': int.parse(_priorityController.text),
        'is_active': _isActive,
        'updated_at': DateTime.now().toIso8601String(),
      };

      if (widget.tip == null) {
        // Add new tip
        await supabase.from('safety_tips').insert(data);
      } else {
        // Update existing tip
        await supabase
            .from('safety_tips')
            .update(data)
            .eq('id', widget.tip!['id'].toString());
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              widget.tip == null
                  ? '✅ Tip added successfully'
                  : '✅ Tip updated successfully',
            ),
          ),
        );
        widget.onSaved();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('❌ Error: $e')),
        );
      }
      setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      child: Container(
        constraints: const BoxConstraints(maxWidth: 600),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.tip == null ? 'Add Safety Tip' : 'Edit Safety Tip',
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: 24),
                
                // Title
                TextFormField(
                  controller: _titleController,
                  decoration: const InputDecoration(
                    labelText: 'Title',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.title),
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Title is required';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                
                // Content
                TextFormField(
                  controller: _contentController,
                  decoration: const InputDecoration(
                    labelText: 'Content',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.description),
                  ),
                  maxLines: 4,
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Content is required';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                
                // Category
                DropdownButtonFormField<String>(
                  value: _selectedCategory,
                  decoration: const InputDecoration(
                    labelText: 'Category',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.category),
                  ),
                  items: _categories.map((category) {
                    return DropdownMenuItem(
                      value: category,
                      child: Text(category.toUpperCase()),
                    );
                  }).toList(),
                  onChanged: (value) {
                    if (value != null) {
                      setState(() => _selectedCategory = value);
                    }
                  },
                ),
                const SizedBox(height: 16),
                
                // Priority
                TextFormField(
                  controller: _priorityController,
                  decoration: const InputDecoration(
                    labelText: 'Priority (lower = higher priority)',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.low_priority),
                  ),
                  keyboardType: TextInputType.number,
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Priority is required';
                    }
                    if (int.tryParse(value) == null) {
                      return 'Must be a number';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                
                // Active status
                SwitchListTile(
                  title: const Text('Active'),
                  subtitle: const Text('Inactive tips won\'t be shown to users'),
                  value: _isActive,
                  onChanged: (value) {
                    setState(() => _isActive = value);
                  },
                ),
                const SizedBox(height: 24),
                
                // Buttons
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton(
                      onPressed: _isSaving ? null : () => Navigator.pop(context),
                      child: const Text('CANCEL'),
                    ),
                    const SizedBox(width: 8),
                    ElevatedButton(
                      onPressed: _isSaving ? null : _save,
                      child: _isSaving
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : Text(widget.tip == null ? 'ADD' : 'SAVE'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
