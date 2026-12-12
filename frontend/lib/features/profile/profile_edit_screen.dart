import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/l10n/l10n.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/common.dart';
import '../../providers/auth_provider.dart';

class ProfileEditScreen extends StatefulWidget {
  const ProfileEditScreen({super.key});

  @override
  State<ProfileEditScreen> createState() => _ProfileEditScreenState();
}

class _ProfileEditScreenState extends State<ProfileEditScreen> {
  final _formKey = GlobalKey<FormState>();
  final _currentPassword = TextEditingController();
  final _newPassword = TextEditingController();
  late final _name = TextEditingController(
    text: context.read<AuthProvider>().user?.name ?? '',
  );
  late final _email = TextEditingController(
    text: context.read<AuthProvider>().user?.email ?? '',
  );
  late final _phone = TextEditingController(
    text: context.read<AuthProvider>().user?.phone ?? '',
  );
  bool _submitting = false;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _phone.dispose();
    _currentPassword.dispose();
    _newPassword.dispose();
    super.dispose();
  }

  Future<void> _saveProfile() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }
    setState(() => _submitting = true);
    final error = await context.read<AuthProvider>().updateProfile(
          name: _name.text,
          email: _email.text,
          phone: _phone.text,
        );
    if (!mounted) {
      return;
    }
    setState(() => _submitting = false);
    if (error == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.profileUpdated)),
      );
      Navigator.pop(context);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error)),
      );
    }
  }

  Future<void> _changePassword() async {
    if (_currentPassword.text.isEmpty || _newPassword.text.length < 8) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.passwordMinSnack)),
      );
      return;
    }
    setState(() => _submitting = true);
    final error = await context.read<AuthProvider>().changePassword(
          currentPassword: _currentPassword.text,
          newPassword: _newPassword.text,
        );
    if (!mounted) {
      return;
    }
    setState(() => _submitting = false);
    if (error == null) {
      _currentPassword.clear();
      _newPassword.clear();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.passwordChanged)),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error)),
      );
    }
  }

  Future<void> _deleteAccount() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(context.l10n.deleteAccountConfirm),
        content: Text(context.l10n.deleteAccountBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(context.l10n.cancel),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(context.l10n.delete),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) {
      return;
    }
    final error = await context.read<AuthProvider>().deleteAccount();
    if (!mounted) {
      return;
    }
    if (error == null) {
      Navigator.pop(context);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();

    return Scaffold(
      appBar: AppBar(title: Text(context.l10n.myInfo)),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: CenteredBox(
          maxWidth: 560,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Form(
                key: _formKey,
                child: Column(
                  children: [
                    TextFormField(
                      controller: _name,
                      textInputAction: TextInputAction.next,
                      decoration: InputDecoration(
                        labelText: context.l10n.fullName,
                        prefixIcon: const Icon(Icons.person_outline),
                      ),
                      validator: (value) =>
                          value == null || value.trim().isEmpty
                              ? context.l10n.nameRequired
                              : null,
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _email,
                      keyboardType: TextInputType.emailAddress,
                      textInputAction: TextInputAction.next,
                      decoration: InputDecoration(
                        labelText: context.l10n.emailLabel,
                        prefixIcon: const Icon(Icons.mail_outline),
                      ),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return context.l10n.emailRequired;
                        }
                        if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$')
                            .hasMatch(value.trim())) {
                          return context.l10n.emailInvalid;
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _phone,
                      keyboardType: TextInputType.phone,
                      decoration: InputDecoration(
                        labelText: context.l10n.phoneField,
                        prefixIcon: const Icon(Icons.phone_outlined),
                      ),
                    ),
                    const SizedBox(height: 18),
                    ElevatedButton(
                      onPressed:
                          (auth.busy || _submitting) ? null : _saveProfile,
                      child: Text(context.l10n.save),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 32),
              SectionTitle(context.l10n.passwordLabel),
              const SizedBox(height: 12),
              TextField(
                controller: _currentPassword,
                obscureText: true,
                decoration: InputDecoration(
                  labelText: context.l10n.currentPassword,
                  prefixIcon: const Icon(Icons.lock_outline),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _newPassword,
                obscureText: true,
                decoration: InputDecoration(
                  labelText: context.l10n.newPassword,
                  prefixIcon: const Icon(Icons.lock_reset_outlined),
                ),
              ),
              const SizedBox(height: 14),
              OutlinedButton(
                onPressed:
                    (auth.busy || _submitting) ? null : _changePassword,
                child: Text(context.l10n.changePassword),
              ),
              const SizedBox(height: 32),
              SectionTitle(context.l10n.sensitiveZone),
              const SizedBox(height: 10),
              OutlinedButton.icon(
                onPressed: _deleteAccount,
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.sale,
                  side: const BorderSide(color: AppColors.sale),
                ),
                icon: const Icon(Icons.delete_forever_outlined),
                label: Text(context.l10n.deleteAccount),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
