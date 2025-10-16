import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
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
  
  // Controllers
  final _fullNameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  final _licenseNumberController = TextEditingController();
  final _vehicleNumberController = TextEditingController();
  final _yearsOfExperienceController = TextEditingController();
  final _adminCodeController = TextEditingController();
  
  // UI State
  bool _isLoading = false;
  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;
  bool _showDriverFields = true;
  bool _showAdminCodeField = false;
  UserType _userType = UserType.driver;
  
  // Form Validation
  final _emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
  final _phoneRegex = RegExp(r'^[0-9]{10,15}$');
  final _licenseRegex = RegExp(r'^[A-Z0-9]{6,20}$');
  final _vehicleRegex = RegExp(r'^[A-Z0-9\s-]{5,15}$');

  @override
  void dispose() {
    _fullNameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _licenseNumberController.dispose();
    _vehicleNumberController.dispose();
    _yearsOfExperienceController.dispose();
    _adminCodeController.dispose();
    super.dispose();
  }

  // Validation Methods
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

    setState(() => _isLoading = true);

    try {
      // Prepare user data
      final userData = {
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

      // TODO: Implement actual registration logic
      await Future.delayed(const Duration(seconds: 2));

      if (!mounted) return;
      
      // Show success message
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Registration successful!')),
      );
      
      // Navigate back to login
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Create Account'),
        elevation: 0,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.all(24.0),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Header
                _buildHeader(),
                const SizedBox(height: 32),
                
                // User Type Selector
                _buildUserTypeSelector(),
                const SizedBox(height: 24),
                
                // Personal Information
                _buildSectionHeader('Personal Information'),
                const SizedBox(height: 16),
                
                // Full Name
                CustomTextField(
                  controller: _fullNameController,
                  label: 'Full Name',
                  prefixIconData: Icons.person_outline,
                  validator: (value) => value?.isEmpty ?? true ? 'Please enter your full name' : null,
                ),
                const SizedBox(height: 16),
                
                // Email
                CustomTextField(
                  controller: _emailController,
                  label: 'Email',
                  keyboardType: TextInputType.emailAddress,
                  prefixIconData: Icons.email_outlined,
                  validator: _validateEmail,
                ),
                const SizedBox(height: 16),
                
                // Phone Number
                CustomTextField(
                  controller: _phoneController,
                  label: 'Phone Number',
                  keyboardType: TextInputType.phone,
                  prefixIconData: Icons.phone_outlined,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                    LengthLimitingTextInputFormatter(15),
                  ],
                  validator: _validatePhone,
                ),
                const SizedBox(height: 16),
                
                // Password
                CustomTextField(
                  controller: _passwordController,
                  label: 'Password',
                  isPassword: true,
                  obscureText: _obscurePassword,
                  onToggleVisibility: () => setState(() => _obscurePassword = !_obscurePassword),
                  validator: _validatePassword,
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
                    prefixIconData: Icons.card_membership_outlined,
                    textCapitalization: TextCapitalization.characters,
                    validator: _validateLicenseNumber,
                  ),
                  const SizedBox(height: 16),
                  
                  // Vehicle Number
                  CustomTextField(
                    controller: _vehicleNumberController,
                    label: 'Vehicle Registration Number',
                    prefixIconData: Icons.directions_car_outlined,
                    textCapitalization: TextCapitalization.characters,
                    validator: _validateVehicleNumber,
                  ),
                  const SizedBox(height: 16),
                  
                  // Years of Experience
                  CustomTextField(
                    controller: _yearsOfExperienceController,
                    label: 'Years of Driving Experience',
                    keyboardType: TextInputType.number,
                    prefixIconData: Icons.work_history_outlined,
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
                  const SizedBox(height: 24),
                  CustomTextField(
                    controller: _adminCodeController,
                    label: 'Admin Access Code',
                    isPassword: true,
                    prefixIconData: Icons.security_outlined,
                    validator: (value) {
                      if (_userType == UserType.admin && (value?.isEmpty ?? true)) {
                        return 'Admin code is required';
                      }
                      return null;
                    },
                  ),
                ],
                
                // Register Button
                const SizedBox(height: 32),
                PrimaryButton(
                  onPressed: _isLoading ? null : _register,
                  isLoading: _isLoading,
                  label: 'Create Account',
                ),
                
                // Login Link
                const SizedBox(height: 24),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text('Already have an account? '),
                    TextButton(
                      onPressed: _isLoading ? null : () => Navigator.of(context).pop(),
                      child: const Text('Sign In'),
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

  Widget _buildHeader() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Create Account',
          style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.bold,
                color: Theme.of(context).primaryColor,
              ),
        ),
        const SizedBox(height: 8),
        Text(
          'Fill in your details to create an account',
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Colors.grey[600],
              ),
        ),
      ],
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Text(
        title,
        style: Theme.of(context).textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
              color: Theme.of(context).primaryColor,
            ),
      ),
    );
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
              color: isSelected ? Theme.of(context).primaryColor : Colors.grey[700],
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
      selectedColor: Theme.of(context).primaryColor.withOpacity(0.1),
      labelStyle: TextStyle(
        color: isSelected ? Theme.of(context).primaryColor : Colors.grey[800],
        fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: isSelected ? Theme.of(context).primaryColor : Colors.grey[300]!,
        ),
      ),
      elevation: 0,
      pressElevation: 0,
    );
  }
}
