import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../providers/auth_provider.dart';
import '../config/theme.dart';
import '../utils/constants.dart';

class OnboardingDetailsScreen extends StatefulWidget {
  final String role;
  const OnboardingDetailsScreen({super.key, required this.role});

  @override
  State<OnboardingDetailsScreen> createState() => _OnboardingDetailsScreenState();
}

class _OnboardingDetailsScreenState extends State<OnboardingDetailsScreen> {
  String? _selectedDepartment;
  String? _selectedYear;
  String? _selectedSection;
  final _accessCodeController = TextEditingController();
  bool _isLoading = false;

  @override
  void dispose() {
    _accessCodeController.dispose();
    super.dispose();
  }

  Future<void> _handleSubmit() async {
    // Validate based on role
    if (widget.role == AppConstants.roleStudent) {
      if (_selectedDepartment == null || _selectedYear == null || _selectedSection == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Please select Department, Year, and Section'),
            backgroundColor: AppTheme.errorColor,
          ),
        );
        return;
      }
    } else {
      if (_accessCodeController.text.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Please enter access code'),
            backgroundColor: AppTheme.errorColor,
          ),
        );
        return;
      }
    }
    
    setState(() => _isLoading = true);
    
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    
    final success = await authProvider.completeOnboarding(
      role: widget.role,
      department: _selectedDepartment,
      year: _selectedYear,
      section: _selectedSection,
      accessCode: _accessCodeController.text.isNotEmpty ? _accessCodeController.text : null,
    );
    
    setState(() => _isLoading = false);
    
    if (success && mounted) {
      context.go('/app/dashboard');
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(authProvider.error ?? 'Onboarding failed'),
          backgroundColor: AppTheme.errorColor,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final roleName = widget.role == AppConstants.roleFaculty ? 'Faculty Member' : 
                     widget.role == AppConstants.roleAdmin ? 'Administrator' : 'Student';

    return Scaffold(
      appBar: AppBar(
        title: Text('Setup as $roleName'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Hero(
              tag: 'onboarding_step',
              child: Icon(
                Icons.fact_check_rounded,
                size: 64,
                color: AppTheme.primaryColor,
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'Final Steps',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: AppTheme.textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Please provide your academic details to continue.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 16,
                color: AppTheme.textSecondary,
              ),
            ),
            const SizedBox(height: 48),
            
            if (widget.role == AppConstants.roleStudent) ...[
              DropdownButtonFormField<String>(
                value: _selectedDepartment,
                decoration: const InputDecoration(
                  labelText: 'Department',
                  prefixIcon: Icon(Icons.business_rounded),
                ),
                dropdownColor: AppTheme.surfaceColor,
                items: AppConstants.departments.map((dept) {
                  return DropdownMenuItem(value: dept, child: Text(dept));
                }).toList(),
                onChanged: (value) => setState(() => _selectedDepartment = value),
              ),
              const SizedBox(height: 20),
              DropdownButtonFormField<String>(
                value: _selectedYear,
                decoration: const InputDecoration(
                  labelText: 'Academic Year',
                  prefixIcon: Icon(Icons.calendar_today_rounded),
                ),
                dropdownColor: AppTheme.surfaceColor,
                items: AppConstants.years.map((year) {
                  return DropdownMenuItem(value: year, child: Text('Year $year'));
                }).toList(),
                onChanged: (value) => setState(() => _selectedYear = value),
              ),
              const SizedBox(height: 20),
              DropdownButtonFormField<String>(
                value: _selectedSection,
                decoration: const InputDecoration(
                  labelText: 'Section',
                  prefixIcon: Icon(Icons.group_rounded),
                ),
                dropdownColor: AppTheme.surfaceColor,
                items: AppConstants.sections.map((section) {
                  return DropdownMenuItem(value: section, child: Text('Section $section'));
                }).toList(),
                onChanged: (value) => setState(() => _selectedSection = value),
              ),
            ] else ...[
              TextField(
                controller: _accessCodeController,
                decoration: const InputDecoration(
                  labelText: 'Authentication Code',
                  prefixIcon: Icon(Icons.lock_person_rounded),
                  hintText: 'Enter code provided by campus admin',
                ),
                obscureText: true,
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppTheme.warningColor.withOpacity(0.05),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppTheme.warningColor.withOpacity(0.2)),
                ),
                child: Row(
                  children: [
                    Icon(Icons.info_outline_rounded, color: AppTheme.warningColor, size: 20),
                    const SizedBox(width: 12),
                    const Expanded(
                      child: Text(
                        'This code verifies your identity as a member of staff.',
                        style: TextStyle(fontSize: 13, color: AppTheme.textSecondary),
                      ),
                    ),
                  ],
                ),
              ),
            ],
            
            const SizedBox(height: 48),
            ElevatedButton(
              onPressed: _isLoading ? null : _handleSubmit,
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 18),
              ),
              child: _isLoading
                  ? const SizedBox(
                      height: 22,
                      width: 22,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Text(
                      'Finish Setup',
                      style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
