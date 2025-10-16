import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:myfirst_app/theme/app_theme.dart';
import 'package:myfirst_app/widgets/custom_text_field.dart';
import 'package:myfirst_app/widgets/primary_button.dart';

enum UserType { driver, officer, admin }

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  _RegisterScreenState createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  
  // Form Controllers
  final TextEditingController _fullNameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmPasswordController = TextEditingController();
  final TextEditingController _adminCodeController = TextEditingController();
  final TextEditingController _licenseNumberController = TextEditingController();
  final TextEditingController _vehicleNumberController = TextEditingController();
  final TextEditingController _yearsOfExperienceController = TextEditingController();
  
  // UI State
  bool _isLoading = false;
  final bool _obscurePassword = true;
  final bool _obscureConfirmPassword = true;
  bool _showDriverFields = false;
  bool _showAdminCodeField = false;
  UserType _userType = UserType.driver;
  
  // Form Validation
  final RegExp _emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
  final RegExp _phoneRegex = RegExp(r'^[0-9]{10,15}$');
  final RegExp _licenseRegex = RegExp(r'^[A-Z0-9]{6,20}$');
  final RegExp _vehicleRegex = RegExp(r'^[A-Z0-9\s-]{5,15}$');
  
  @override
  void dispose() {
    _fullNameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _adminCodeController.dispose();
    _licenseNumberController.dispose();
    _vehicleNumberController.dispose();
    super.dispose();
  }

  String? _validateEmail(String? value) {
    if (value == null || value.isEmpty) {
      return 'Please enter your email';
    }
    if (!_emailRegex.hasMatch(value)) {
      return 'Please enter a valid email';
    }
    return null;
  }

  String? _validatePassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Please enter a password';
    }
    if (value.length < 8) {
      return 'Password must be at least 8 characters';
    }
    return null;
  }

  String? _validatePhone(String? value) {
    if (value == null || value.isEmpty) {
      return 'Please enter your phone number';
    }
    if (!_phoneRegex.hasMatch(value)) {
      return 'Please enter a valid phone number';
    }
    return null;
  }

  String? _validateLicenseNumber(String? value) {
    if (_userType != UserType.driver) return null;
    if (value == null || value.isEmpty) {
      return 'Please enter your license number';
    }
    if (!_licenseRegex.hasMatch(value)) {
      return 'Please enter a valid license number';
    }
    return null;
  }

  String? _validateVehicleNumber(String? value) {
    if (_userType != UserType.driver) return null;
    if (value == null || value.isEmpty) {
      return 'Please enter your vehicle number';
    }
    if (!_vehicleRegex.hasMatch(value)) {
      return 'Please enter a valid vehicle number';
    }
    return null;
  }

  Future<void> _register() async {
    if (!_formKey.currentState!.validate()) return;

    if (_passwordController.text != _confirmPasswordController.text) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Passwords do not match')),
      );
      return;
    }

    if (_userType == UserType.admin && _adminCodeController.text != 'admin123') {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Invalid admin code')),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      // Prepare driver data
      final driverData = {
        'name': _fullNameController.text.trim(),
        'email': _emailController.text.trim(),
        'phone': _phoneController.text.trim(),
        'userType': _userType.toString().split('.').last,
        if (_userType == UserType.driver) ...{
          'licenseNumber': _licenseNumberController.text.trim(),
          'vehicleNumber': _vehicleNumberController.text.trim(),
          'yearsOfExperience': int.tryParse(_yearsOfExperienceController.text) ?? 0,
        },
      };

      // TODO: Replace with actual API call
      await Future.delayed(const Duration(seconds: 2));

      if (!mounted) return;
      
      // Show success message
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Registration successful!')),
      );
      
      // Navigate to login or home screen
      Navigator.of(context).pop();
      
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Registration failed: ${e.toString()}'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Widget _buildUserTypeSelector() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'I am a',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w500,
              ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _buildUserTypeChip(
                UserType.driver,
                'Driver',
                Icons.directions_car_outlined,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildUserTypeChip(
                UserType.officer,
                'Officer',
                Icons.security_outlined,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildUserTypeChip(
                UserType.admin,
                'Admin',
                Icons.admin_panel_settings_outlined,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildUserTypeChip(
    UserType userType,
    String label,
    IconData icon, {
    bool showIcon = true,
  }) {
    final isSelected = _userType == userType;
    return ChoiceChip(
      label: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (showIcon) ...[
            Icon(
              icon,
              size: 18,
              color: isSelected ? AppTheme.primaryColor : Colors.grey[700],
            ),
            const SizedBox(width: 6),
          ],
          Text(label),
        ],
      ),
      selected: isSelected,
      onSelected: (selected) {
        setState(() {
          _userType = userType;
          _showDriverFields = userType == UserType.driver;
          _showAdminCodeField = userType == UserType.admin;
        });
      },
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      backgroundColor: Colors.grey[100],
      selectedColor: AppTheme.primaryColor.withOpacity(0.1),
      labelStyle: TextStyle(
        color: isSelected ? AppTheme.primaryColor : Colors.grey[800],
        fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: isSelected ? AppTheme.primaryColor : Colors.grey[300]!,
        ),
      ),
      elevation: 0,
      pressElevation: 0,
    );
  }
        ),
      ),
    );
  }

  // Build user type chip widget
  Widget _buildUserTypeChip(UserType type, String label) {
    return ChoiceChip(
      label: Text(label),
      selected: _userType == type,
      onSelected: (selected) {
        if (selected) {
          setState(() {
            _userType = type;
            _showDriverFields = (type == UserType.driver);
            _showAdminCodeField = (type == UserType.admin);
          });
        }
      },
      selectedColor: Theme.of(context).primaryColor.withOpacity(0.2),
      labelStyle: TextStyle(
        color: _userType == type 
            ? Theme.of(context).primaryColor 
            : Theme.of(context).textTheme.bodyMedium?.color,
      ),
      selected: _userType == type,
      onSelected: (selected) {
        setState(() {
          _userType = type;
          _showDriverFields = (type == UserType.driver);
          _showAdminCodeField = (type == UserType.admin);
        });
      },
      selectedColor: Theme.of(context).primaryColor.withOpacity(0.2),
      backgroundColor: Colors.grey[200],
      labelStyle: TextStyle(
        color: _userType == type 
            ? Theme.of(context).primaryColor 
            : Colors.black87,
      ),
    );
  }

  // Form validation methods
  String? _validateEmail(String? value) {
    if (value == null || value.isEmpty) {
      return 'Please enter your email';
    }
    if (!_emailRegex.hasMatch(value)) {
      return 'Please enter a valid email address';
    }
    return null;
  }

  String? _validatePassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Please enter a password';
    }
    if (value.length < 6) {
      return 'Password must be at least 6 characters';
    }
    return null;
  }

  String? _validatePhone(String? value) {
    if (value == null || value.isEmpty) {
      return 'Please enter your phone number';
    }
    if (!_phoneRegex.hasMatch(value)) {
      return 'Please enter a valid phone number';
    }
    return null;
  }

  String? _validateLicenseNumber(String? value) {
    if (_userType == UserType.driver && (value == null || value.isEmpty)) {
      return 'Please enter your license number';
    }
    if (value != null && value.isNotEmpty && !_licenseRegex.hasMatch(value)) {
      return 'Please enter a valid license number';
    }
    return null;
  }

  String? _validateVehicleNumber(String? value) {
    if (_userType == UserType.driver && (value == null || value.isEmpty)) {
      return 'Please enter your vehicle number';
    }
    if (value != null && value.isNotEmpty && !_vehicleRegex.hasMatch(value)) {
      return 'Please enter a valid vehicle number';
    }
    return null;
  }

  // Registration function
  void _register() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      // TODO: Implement registration logic with Supabase
      // This is a placeholder for the actual implementation
      await Future.delayed(const Duration(seconds: 2));
      
      if (mounted) {
        Navigator.pushReplacementNamed(context, '/home');
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Registration failed: ${e.toString()}')),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  // Form validation methods
  String? _validateEmail(String? value) {
    if (value == null || value.isEmpty) {
      return 'Please enter your email';
    }
    if (!_emailRegex.hasMatch(value)) {
      return 'Please enter a valid email address';
    }
    return null;
  }

  String? _validatePassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Please enter a password';
    }
    if (value.length < 6) {
      return 'Password must be at least 6 characters';
    }
    return null;
  }

  String? _validatePhone(String? value) {
    if (value == null || value.isEmpty) {
      return 'Please enter your phone number';
    }
    if (!_phoneRegex.hasMatch(value)) {
      return 'Please enter a valid phone number';
    }
    return null;
  }

  // Registration function
  Future<void> _register() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      // TODO: Implement registration logic with Supabase
      await Future.delayed(const Duration(seconds: 2));
      
      if (mounted) {
        Navigator.pushReplacementNamed(context, '/home');
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Registration failed: ${e.toString()}')),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Create Account'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 24),
                // App Logo/Icon
                const Icon(
                  Icons.directions_car_rounded,
                  size: 80,
                  color: AppTheme.primaryColor,
                ),
                const SizedBox(height: 16),
                Text(
                  'Create Account',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: AppTheme.primaryColor,
                      ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                Text(
                  'Fill in your details to get started',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Colors.grey[600],
                      ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 32),

                // User Type Selection
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'I am a',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w500,
                          ),
                    ),
                    const SizedBox(height: 8),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          _buildUserTypeChip(UserType.driver, 'Driver'),
                          const SizedBox(width: 8),
                          _buildUserTypeChip(UserType.officer, 'Officer'),
                          const SizedBox(width: 8),
                          _buildUserTypeChip(UserType.admin, 'Admin'),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),

                // Full Name Field
                TextFormField(
                  controller: _fullNameController,
                  decoration: const InputDecoration(
                    labelText: 'Full Name',
                    prefixIcon: Icon(Icons.person_outline),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter your full name';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),

                // Email Field
                  controller: _fullNameController,
                  decoration: InputDecoration(
                    labelText: 'Full Name',
                    prefixIcon: const Icon(Icons.person_outline),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(color: Colors.grey[300]!),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(color: Colors.grey[300]!),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(
                          color: AppTheme.primaryColor, width: 2),
                    ),
                    contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 16),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter your full name';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),

                // Email Field
                TextFormField(
                  controller: _emailController,
                  keyboardType: TextInputType.emailAddress,
                  decoration: const InputDecoration(
                    labelText: 'Email Address',
                    prefixIcon: Icon(Icons.email_outlined),
                    prefixIcon: Icon(Icons.email_outlined),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(color: Colors.grey[300]!),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(color: Colors.grey[300]!),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(
                          color: AppTheme.primaryColor, width: 2),
                    ),
                    contentPadding: EdgeInsets.symmetric(
                        horizontal: 16, vertical: 16),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter your email';
                    }
                    if (!RegExp(r'^[^@]+@[^@]+\.[^@]+').hasMatch(value)) {
                      return 'Please enter a valid email address';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),

                // Phone Number Field
                TextFormField(
                  controller: _phoneController,
                  keyboardType: TextInputType.phone,
                  decoration: const InputDecoration(
                    labelText: 'Phone Number',
                    prefixIcon: Icon(Icons.phone_outlined),
                    hintText: 'e.g. 0244123456',
                  ),
                  validator: _validatePhone,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                    LengthLimitingTextInputFormatter(10),
                  ],
                ),
                const SizedBox(height: 16),

                // Password Field
                TextFormField(
                  controller: _passwordController,
                  obscureText: _obscurePassword,
                  decoration: InputDecoration(
                    labelText: 'Password',
                    prefixIcon: const Icon(Icons.lock_outline),
                    suffixIcon: IconButton(
                      icon: Icon(
                        _obscurePassword ? Icons.visibility_off : Icons.visibility,
                      ),
                      onPressed: () {
                        setState(() {
                          _obscurePassword = !_obscurePassword;
                        });
                      },
                    ),
                  ),
                  validator: _validatePassword,
                ),
                const SizedBox(height: 16),

                // Confirm Password Field
                TextFormField(
                  controller: _confirmPasswordController,
                  obscureText: _obscureConfirmPassword,
                  decoration: InputDecoration(
                    labelText: 'Confirm Password',
                    prefixIcon: const Icon(Icons.lock_outline),
                    suffixIcon: IconButton(
                      icon: Icon(
                        _obscureConfirmPassword ? Icons.visibility_off : Icons.visibility,
                      ),
                      onPressed: () {
                        setState(() {
                          _obscureConfirmPassword = !_obscureConfirmPassword;
                        });
                      },
                    ),
                  ),
                  validator: (value) {
                    if (value != _passwordController.text) {
                      return 'Passwords do not match';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 24),

                // Driver Specific Fields
                if (_showDriverFields) ...[
                  const Text(
                    'Driver Information',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 16),
                  
                  // License Number
                  TextFormField(
                    controller: _licenseNumberController,
                    decoration: const InputDecoration(
                      labelText: 'Driver\'s License Number',
                      prefixIcon: Icon(Icons.card_membership_outlined),
                      hintText: 'e.g. B1234567',
                    ),
                    validator: _validateLicenseNumber,
                  ),
                  const SizedBox(height: 16),
                  
                  // Vehicle Number
                  TextFormField(
                    controller: _vehicleNumberController,
                    decoration: const InputDecoration(
                      labelText: 'Vehicle Registration Number',
                      prefixIcon: Icon(Icons.directions_car_outlined),
                      hintText: 'e.g. GR 1234-20',
                    ),
                    validator: _validateVehicleNumber,
                  ),
                  const SizedBox(height: 16),
                  
                  // Years of Experience
                  TextFormField(
                    controller: _yearsOfExperienceController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Years of Experience',
                      prefixIcon: Icon(Icons.work_outline),
                      hintText: 'e.g. 5',
                    ),
                    validator: (value) {
                      if (_userType == UserType.driver && (value == null || value.isEmpty)) {
                        return 'Please enter years of experience';
                      }
                      return null;
                    },
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                    ],
                  ),
                  const SizedBox(height: 24),
                ],

                // Admin Code Field
                    prefixIcon: const Icon(Icons.phone_android_outlined),
                    hintText: 'e.g. 0244123456',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(color: Colors.grey[300]!),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(color: Colors.grey[300]!),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(
                          color: AppTheme.primaryColor, width: 2),
                    ),
                    contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 16),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter your phone number';
                    }
                    // Basic validation for Ghanaian numbers
                    if (!RegExp(r'^0[234567]\d{8}$').hasMatch(value)) {
                  ),
                  const SizedBox(height: 16),
                  
                  // Confirm Password
                  CustomTextField(
                    controller: _confirmPasswordController,
                    label: 'Confirm Password',
                    isPassword: true,
                    obscureText: _obscureConfirmPassword,
                    onToggleVisibility: () => setState(() => _obscureConfirmPassword = !_obscureConfirmPassword),
                    validator: (value) {
                      if (value != _passwordController.text) {
                        return 'Passwords do not match';
                      }
                      return null;
                    },
                  ),
                  
                  // Driver Specific Fields
                  if (_showDriverFields) ...[
                    const SizedBox(height: 24),
                    _buildSectionHeader('Driver Information'),
                    const SizedBox(height: 16),
                    
                    // License Number
                    CustomTextField(
                      controller: _licenseNumberController,
                      label: 'Driving License Number',
                      prefixIcon: Icons.card_membership_outlined,
                      textCapitalization: TextCapitalization.characters,
                      validator: _validateLicenseNumber,
                    ),
                    const SizedBox(height: 16),
                    
                    // Vehicle Number
                    CustomTextField(
                      controller: _vehicleNumberController,
                      label: 'Vehicle Registration Number',
                      prefixIcon: Icons.directions_car_outlined,
                      textCapitalization: TextCapitalization.characters,
                      validator: _validateVehicleNumber,
                    ),
                    const SizedBox(height: 16),
                    
                    // Years of Experience
                    CustomTextField(
                      controller: _yearsOfExperienceController,
                      label: 'Years of Driving Experience',
                      keyboardType: TextInputType.number,
                      prefixIcon: Icons.work_history_outlined,
                      inputFormatters: [
                        FilteringTextInputFormatter.digitsOnly,
                        LengthLimitingTextInputFormatter(2),
                      ],
                      validator: (value) {
                        if (_userType == UserType.driver && (value?.isEmpty ?? true)) {
                          return 'Please enter years of experience';
                        }
                        return null;
                      },
                    ),
                  ],
                  
                  // Admin Code Field
                  if (_showAdminCodeField) ...[
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _adminCodeController,
                      obscureText: true,
                      decoration: const InputDecoration(
                        labelText: 'Admin Access Code',
                        prefixIcon: Icon(Icons.vpn_key_outlined),
                      isPassword: true,
                      prefixIcon: Icons.security_outlined,
                      validator: (value) {
                        if (_userType == UserType.admin && (value?.isEmpty ?? true)) {
                          return 'Admin code is required';
                        }
                        return null;
                      },
                    ),
                  ],
                  
                  // Register Button
                  const SizedBox(height: 24),
                ElevatedButton(
                  onPressed: _isLoading ? null : _register,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.primaryColor,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: _isLoading
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2,
                          ),
                        )
                      : const Text(
                          'Create Account',
                          style: TextStyle(fontSize: 16, color: Colors.white),
                        ),
                ),
                const SizedBox(height: 16),

                // Login Link
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text('Already have an account? '),
                    TextButton(
                      onPressed: _isLoading
                          ? null
                          : () => Navigator.of(context).pop(),
                      child: const Text(
                        'Sign In',
                        style: TextStyle(color: AppTheme.primaryColor),
                      ),
                    ),
                  ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    )
  }
}
