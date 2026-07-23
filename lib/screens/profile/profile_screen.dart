// ignore_for_file: use_build_context_synchronously

import 'package:flutter/material.dart';
import '../../services/database_service.dart';
import '../../theme.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _db = DatabaseService();
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _ownerCtrl;
  late TextEditingController _shopCtrl;
  late TextEditingController _phoneCtrl;
  late TextEditingController _emailCtrl;
  late TextEditingController _logoCtrl;
  late TextEditingController _bannerCtrl;
  bool _isEditing = false;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _ownerCtrl = TextEditingController(text: _db.ownerName);
    _shopCtrl = TextEditingController(text: _db.shopName);
    _phoneCtrl = TextEditingController(text: _db.shopPhone);
    _emailCtrl = TextEditingController(text: _db.userEmail);
    _logoCtrl = TextEditingController(text: _db.logoUrl);
    _bannerCtrl = TextEditingController(text: _db.bannerUrl);
    _db.addListener(_onDbChange);
  }

  @override
  void dispose() {
    _db.removeListener(_onDbChange);
    _ownerCtrl.dispose();
    _shopCtrl.dispose();
    _phoneCtrl.dispose();
    _emailCtrl.dispose();
    _logoCtrl.dispose();
    _bannerCtrl.dispose();
    super.dispose();
  }

  void _onDbChange() {
    if (mounted && !_isEditing) {
      setState(() {
        _ownerCtrl.text = _db.ownerName;
        _shopCtrl.text = _db.shopName;
        _phoneCtrl.text = _db.shopPhone;
        _emailCtrl.text = _db.userEmail;
        _logoCtrl.text = _db.logoUrl;
        _bannerCtrl.text = _db.bannerUrl;
      });
    }
  }

  String _initials(String name) {
    final parts = name.trim().split(' ');
    if (parts.isEmpty || parts[0].isEmpty) return 'S';
    if (parts.length == 1) return parts[0][0].toUpperCase();
    return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
  }

  Future<void> _saveProfile() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);
    try {
      await _db.updateShopProfile(
        ownerName: _ownerCtrl.text.trim(),
        shopName: _shopCtrl.text.trim(),
        phone: _phoneCtrl.text.trim(),
        email: _emailCtrl.text.trim(),
      );
      await _db.updateShopImages(
        logoUrl: _logoCtrl.text.trim(),
        bannerUrl: _bannerCtrl.text.trim(),
      );
      if (mounted) {
        setState(() {
          _isEditing = false;
          _isLoading = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Shop profile updated successfully!'),
            backgroundColor: AppColors.emerald500,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error updating profile: $e'),
            backgroundColor: AppColors.red500,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Shop Profile'),
        leading: const BackButton(),
        actions: [
          IconButton(
            icon: Icon(_isEditing ? Icons.close_rounded : Icons.edit_rounded),
            onPressed: () {
              setState(() {
                if (_isEditing) {
                  _ownerCtrl.text = _db.ownerName;
                  _shopCtrl.text = _db.shopName;
                  _phoneCtrl.text = _db.shopPhone;
                  _emailCtrl.text = _db.userEmail;
                  _logoCtrl.text = _db.logoUrl;
                  _bannerCtrl.text = _db.bannerUrl;
                }
                _isEditing = !_isEditing;
              });
            },
            tooltip: _isEditing ? 'Cancel Editing' : 'Edit Profile',
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.zero,
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              // Banner
              AnimatedBuilder(
                animation: _logoCtrl, // rebuild-on-typing proxy; banner also listens below
                builder: (context, _) => SizedBox(
                  height: 120,
                  width: double.infinity,
                  child: _bannerCtrl.text.isNotEmpty
                      ? Image.network(
                          _bannerCtrl.text,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => Container(color: cs.primary.withOpacity(isDark ? 0.18 : 0.10)),
                        )
                      : Container(color: cs.primary.withOpacity(isDark ? 0.18 : 0.10)),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                child: Column(
                  children: [
                    Transform.translate(
                      offset: const Offset(0, -46),
                      child: Container(
                        width: 84,
                        height: 84,
                        decoration: BoxDecoration(
                          color: cs.primary,
                          shape: BoxShape.circle,
                          border: Border.all(color: isDark ? AppColors.darkBg : AppColors.lightBg, width: 4),
                        ),
                        child: ClipOval(
                          child: AnimatedBuilder(
                            animation: _bannerCtrl,
                            builder: (context, _) => _logoCtrl.text.isNotEmpty
                                ? Image.network(
                                    _logoCtrl.text,
                                    fit: BoxFit.cover,
                                    errorBuilder: (_, __, ___) => Center(
                                      child: Text(
                                        _initials(_db.ownerName),
                                        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 32),
                                      ),
                                    ),
                                  )
                                : Center(
                                    child: Text(
                                      _initials(_db.ownerName),
                                      style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 32),
                                    ),
                                  ),
                          ),
                        ),
                      ),
                    ),
                    Transform.translate(
                      offset: const Offset(0, -30),
                      child: Column(
                        children: [
                          Text(
                            _db.shopName.isNotEmpty ? _db.shopName : 'My Shop',
                            style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800),
                          ),
                          Text(
                            _db.shopCategory,
                            style: theme.textTheme.bodyMedium,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),  

              // Card containing profile details
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: isDark ? AppColors.darkCard : Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
                  ),
                ),
                child: Column(
                  children: [
                    TextFormField(
                      controller: _ownerCtrl,
                      enabled: _isEditing,
                      decoration: const InputDecoration(
                        labelText: 'Owner Full Name',
                        prefixIcon: Icon(Icons.person_outline_rounded),
                      ),
                      validator: (v) => v == null || v.isEmpty ? 'Required' : null,
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _shopCtrl,
                      enabled: _isEditing,
                      decoration: const InputDecoration(
                        labelText: 'Shop Name',
                        prefixIcon: Icon(Icons.storefront_rounded),
                      ),
                      validator: (v) => v == null || v.isEmpty ? 'Required' : null,
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _phoneCtrl,
                      enabled: _isEditing,
                      keyboardType: TextInputType.phone,
                      decoration: const InputDecoration(
                        labelText: 'Phone Number',
                        prefixIcon: Icon(Icons.phone_outlined),
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _emailCtrl,
                      enabled: _isEditing,
                      keyboardType: TextInputType.emailAddress,
                      decoration: const InputDecoration(
                        labelText: 'Business Email',
                        prefixIcon: Icon(Icons.email_outlined),
                      ),
                      validator: (v) => v == null || v.isEmpty ? 'Required' : null,
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _logoCtrl,
                      enabled: _isEditing,
                      decoration: InputDecoration(
                        labelText: 'Logo Image URL (optional)',
                        prefixIcon: const Icon(Icons.image_outlined),
                        suffixIcon: _isEditing && _logoCtrl.text.isNotEmpty
                            ? IconButton(
                                icon: const Icon(Icons.clear_rounded),
                                onPressed: () => setState(() => _logoCtrl.clear()),
                              )
                            : null,
                      ),
                      onChanged: (_) => setState(() {}),
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _bannerCtrl,
                      enabled: _isEditing,
                      decoration: InputDecoration(
                        labelText: 'Banner Image URL (optional)',
                        prefixIcon: const Icon(Icons.panorama_outlined),
                        suffixIcon: _isEditing && _bannerCtrl.text.isNotEmpty
                            ? IconButton(
                                icon: const Icon(Icons.clear_rounded),
                                onPressed: () => setState(() => _bannerCtrl.clear()),
                              )
                            : null,
                      ),
                      onChanged: (_) => setState(() {}),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              if (_isEditing)
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton.icon(
                    onPressed: _isLoading ? null : _saveProfile,
                    icon: _isLoading
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                          )
                        : const Icon(Icons.save_rounded),
                    label: const Text('Save Profile Changes'),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}