// ignore_for_file: use_build_context_synchronously

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';  // ← ADD THIS
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../theme.dart';
import '../../routes.dart';
import '../../widgets/app_dropdown.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> with TickerProviderStateMixin {
  int _currentStep = 0;
  bool _isLoading = false;

  // Step 1 — Shop Info
  final _shopNameCtrl  = TextEditingController();
  final _phoneCtrl     = TextEditingController();
  final _logoCtrl      = TextEditingController();
  final _bannerCtrl    = TextEditingController();
  String? _selectedCategory;
  final _step1Key = GlobalKey<FormState>();

  // Step 2 — Account
  final _nameCtrl     = TextEditingController();
  final _emailCtrl    = TextEditingController();
  final _passCtrl     = TextEditingController();
  bool _obscurePass   = true;
  final _step2Key     = GlobalKey<FormState>();

  final _categories = [
    'Grocery / Supermarket',
    'Clothing / Boutique',
    'Electronics / Gadgets',
    'Pharmacy / Health',
    'Automotive / Hardware',
    'Other Retail',
  ];

  @override
  void dispose() {
    _shopNameCtrl.dispose();
    _phoneCtrl.dispose();
    _logoCtrl.dispose();
    _bannerCtrl.dispose();
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _passCtrl.dispose();
    super.dispose();
  }

  void _nextStep() {
    if (_currentStep == 0 && !_step1Key.currentState!.validate()) return;
    if (_currentStep == 1 && !_step2Key.currentState!.validate()) return;
    if (_currentStep < 2) setState(() => _currentStep++);
  }

  void _prevStep() {
    if (_currentStep > 0) setState(() => _currentStep--);
  }

  Future<void> _register() async {
    setState(() => _isLoading = true);
    try {
      final cred = await FirebaseAuth.instance.createUserWithEmailAndPassword(
        email: _emailCtrl.text.trim(),
        password: _passCtrl.text.trim(),
      );
      final user = cred.user;
      if (user != null) {
        // ✅ Set display name BEFORE sending verification email
        await user.updateDisplayName(_nameCtrl.text.trim());
        
        // ✅ Force refresh token to update display name
        await user.reload();
        
        // ✅ Save to Firestore
        await FirebaseFirestore.instance.collection('shops').doc(user.uid).set({
          'ownerName': _nameCtrl.text.trim(),
          'shopName': _shopNameCtrl.text.trim(),
          'phone': _phoneCtrl.text.trim(),
          'category': _selectedCategory,
          'logoUrl': _logoCtrl.text.trim(),
          'bannerUrl': _bannerCtrl.text.trim(),
          'email': _emailCtrl.text.trim(),
          'currencySymbol': '\$',
          'taxRate': 0.08,
          'createdAt': FieldValue.serverTimestamp(),
        });
        
        // ✅ Send verification email (optional but recommended)
        await user.sendEmailVerification();
      }
      if (mounted) Navigator.pushReplacementNamed(context, AppRoutes.dashboard);
    } on FirebaseAuthException catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        _showError(_mapError(e.code));
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        _showError('Registration failed. Please try again.');
      }
    }
  }

  String _mapError(String code) {
    switch (code) {
      case 'email-already-in-use': return 'An account already exists for this email.';
      case 'weak-password': return 'Password is too weak. Use at least 6 characters.';
      case 'invalid-email': return 'Invalid email address.';
      default: return 'Registration failed. Please try again.';
    }
  }

  void _showError(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(children: [
          const Icon(Icons.error_outline_rounded, color: Colors.white, size: 18),
          const SizedBox(width: 10),
          Expanded(child: Text(msg))
        ]),
        backgroundColor: AppColors.red500,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        leading: BackButton(color: cs.onSurface),
        title: const Text('Create Account'),
        centerTitle: false,
      ),
      body: Column(
        children: [
          // Step Indicator
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
            child: _StepIndicator(currentStep: _currentStep),
          ),
          // Content
          Expanded(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 300),
              transitionBuilder: (child, anim) => SlideTransition(
                position: Tween<Offset>(begin: const Offset(0.08, 0), end: Offset.zero).animate(
                  CurvedAnimation(parent: anim, curve: Curves.easeOut),
                ),
                child: FadeTransition(opacity: anim, child: child),
              ),
              child: SingleChildScrollView(
                key: ValueKey(_currentStep),
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: _currentStep == 0 ? _step1(theme) : _currentStep == 1 ? _step2(theme) : _step3(theme, cs),
              ),
            ),
          ),
          // Navigation buttons
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
            child: SafeArea(
              top: false,
              child: _currentStep < 2
                ? Row(
                    children: [
                      if (_currentStep > 0)
                        Expanded(
                          child: OutlinedButton(
                            onPressed: _prevStep,
                            child: const Text('Back'),
                          ),
                        ),
                      if (_currentStep > 0) const SizedBox(width: 12),
                      Expanded(
                        flex: 2,
                        child: ElevatedButton(
                          onPressed: _nextStep,
                          child: Text(_currentStep == 1 ? 'Review' : 'Continue'),
                        ),
                      ),
                    ],
                  )
                : Column(
                    children: [
                      SizedBox(
                        width: double.infinity,
                        height: 52,
                        child: ElevatedButton(
                          onPressed: _isLoading ? null : _register,
                          child: _isLoading
                              ? const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2.5, color: Colors.white))
                              : const Text('Create Account & Get Started'),
                        ),
                      ),
                      const SizedBox(height: 12),
                      OutlinedButton(onPressed: _prevStep, child: const Text('Go Back & Edit')),
                    ],
                  ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _step1(ThemeData theme) {
    return Form(
      key: _step1Key,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 8),
          Text('Shop Information', style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w700)),
          const SizedBox(height: 6),
          Text('Tell us about your shop so we can set things up.', style: theme.textTheme.bodyMedium),
          const SizedBox(height: 28),
          TextFormField(
            controller: _shopNameCtrl,
            autofillHints: const [AutofillHints.organizationName],  // ← ADDED
            decoration: const InputDecoration(
              labelText: 'Shop Name',
              prefixIcon: Icon(Icons.storefront_rounded),
            ),
            validator: (v) => v == null || v.isEmpty ? 'Please enter your shop name' : null,
          ),
          const SizedBox(height: 16),
          AppDropdown<String>(
            value: _selectedCategory,
            label: 'Shop Category',
            prefixIcon: Icons.category_outlined,
            hint: 'Select your shop type',
            items: _categories.map((c) => AppDropdownItem(
              value: c,
              label: c,
              icon: Icons.store_outlined,
            )).toList(),
            onChanged: (v) => setState(() => _selectedCategory = v),
            validator: (v) => v == null ? 'Please select a category' : null,
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _phoneCtrl,
            keyboardType: TextInputType.phone,
            autofillHints: const [AutofillHints.telephoneNumber],  // ← ADDED
            decoration: const InputDecoration(
              labelText: 'Phone Number (optional)',
              prefixIcon: Icon(Icons.phone_outlined),
            ),
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _logoCtrl,
            decoration: InputDecoration(
              labelText: 'Logo Image URL (optional)',
              prefixIcon: const Icon(Icons.image_outlined),
              suffixIcon: _logoCtrl.text.isNotEmpty
                  ? IconButton(icon: const Icon(Icons.clear_rounded), onPressed: () => setState(() => _logoCtrl.clear()))
                  : null,
            ),
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _bannerCtrl,
            decoration: InputDecoration(
              labelText: 'Banner Image URL (optional)',
              prefixIcon: const Icon(Icons.panorama_outlined),
              suffixIcon: _bannerCtrl.text.isNotEmpty
                  ? IconButton(icon: const Icon(Icons.clear_rounded), onPressed: () => setState(() => _bannerCtrl.clear()))
                  : null,
            ),
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Widget _step2(ThemeData theme) {
    return Form(
      key: _step2Key,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 8),
          Text('Account Details', style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w700)),
          const SizedBox(height: 6),
          Text('Secure your account with a strong password.', style: theme.textTheme.bodyMedium),
          const SizedBox(height: 28),
          TextFormField(
            controller: _nameCtrl,
            autofillHints: const [AutofillHints.name],  // ← ADDED
            decoration: const InputDecoration(
              labelText: 'Owner Full Name',
              prefixIcon: Icon(Icons.person_outline_rounded),
            ),
            validator: (v) => v == null || v.isEmpty ? 'Please enter your name' : null,
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _emailCtrl,
            keyboardType: TextInputType.emailAddress,
            autofillHints: const [AutofillHints.email],  // ← ADDED
            decoration: const InputDecoration(
              labelText: 'Business Email',
              prefixIcon: Icon(Icons.email_outlined),
            ),
            validator: (v) {
              if (v == null || v.isEmpty) return 'Please enter your email';
              if (!RegExp(r'^[\w\-.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(v)) return 'Invalid email address';
              return null;
            },
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _passCtrl,
            obscureText: _obscurePass,
            autofillHints: const [AutofillHints.password],  // ← ADDED
            decoration: InputDecoration(
              labelText: 'Password',
              prefixIcon: const Icon(Icons.lock_outline_rounded),
              suffixIcon: IconButton(
                icon: Icon(_obscurePass ? Icons.visibility_off_outlined : Icons.visibility_outlined),
                onPressed: () => setState(() => _obscurePass = !_obscurePass),
              ),
            ),
            validator: (v) => v == null || v.length < 6 ? 'Password must be at least 6 characters' : null,
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Widget _step3(ThemeData theme, ColorScheme cs) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 8),
        Text('Review & Confirm', style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w700)),
        const SizedBox(height: 6),
        Text("Everything look good? Hit Create to launch your shop!", style: theme.textTheme.bodyMedium),
        const SizedBox(height: 28),
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: theme.brightness == Brightness.dark ? AppColors.darkCard : AppColors.indigo50,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: cs.primary.withOpacity(0.2)),
          ),
          child: Column(
            children: [
              _reviewRow(theme, Icons.storefront_rounded, 'Shop Name', _shopNameCtrl.text),
              _reviewRow(theme, Icons.category_outlined, 'Category', _selectedCategory ?? '—'),
              _reviewRow(theme, Icons.phone_outlined, 'Phone', _phoneCtrl.text.isEmpty ? 'Not provided' : _phoneCtrl.text),
              _reviewRow(theme, Icons.person_outline_rounded, 'Owner', _nameCtrl.text),
              _reviewRow(theme, Icons.email_outlined, 'Email', _emailCtrl.text),
              _reviewRow(theme, Icons.image_outlined, 'Logo', _logoCtrl.text.isEmpty ? 'Not provided' : _logoCtrl.text),
              _reviewRow(theme, Icons.panorama_outlined, 'Banner', _bannerCtrl.text.isEmpty ? 'Not provided' : _bannerCtrl.text, isLast: true),
            ],
          ),
        ),
        const SizedBox(height: 24),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text("Already have an account? ", style: theme.textTheme.bodyMedium),
            GestureDetector(
              onTap: () => Navigator.pop(context),
              child: Text('Sign In', style: TextStyle(color: cs.primary, fontWeight: FontWeight.w700, fontSize: 14)),
            ),
          ],
        ),
        const SizedBox(height: 24),
      ],
    );
  }

  Widget _reviewRow(ThemeData theme, IconData icon, String label, String value, {bool isLast = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          Icon(icon, size: 18, color: theme.colorScheme.primary),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: theme.textTheme.labelSmall),
              Text(value, style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600)),
            ],
          ),
        ],
      ),
    );
  }
}

class _StepIndicator extends StatelessWidget {
  final int currentStep;
  const _StepIndicator({required this.currentStep});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final labels = ['Shop Info', 'Account', 'Review'];

    return Row(
      children: List.generate(labels.length, (i) {
        final isDone = i < currentStep;
        final isActive = i == currentStep;
        final color = (isActive || isDone) ? cs.primary : cs.outline;

        return Expanded(
          child: Column(
            children: [
              Row(
                children: [
                  if (i > 0) Expanded(child: Container(height: 2, color: isDone ? cs.primary : cs.outline)),
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      color: (isActive || isDone) ? cs.primary : Colors.transparent,
                      shape: BoxShape.circle,
                      border: Border.all(color: color, width: 2),
                    ),
                    child: Center(
                      child: isDone
                          ? const Icon(Icons.check_rounded, size: 16, color: Colors.white)
                          : Text('${i + 1}', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: isActive ? Colors.white : cs.outline)),
                    ),
                  ),
                  if (i < labels.length - 1) Expanded(child: Container(height: 2, color: isDone ? cs.primary : cs.outline)),
                ],
              ),
              const SizedBox(height: 6),
              Text(labels[i], style: TextStyle(fontSize: 11, fontWeight: isActive ? FontWeight.w700 : FontWeight.w400, color: (isActive || isDone) ? cs.primary : cs.outline)),
            ],
          ),
        );
      }),
    );
  }
}