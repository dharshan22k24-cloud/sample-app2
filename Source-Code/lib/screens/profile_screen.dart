import 'package:material_ui/material_ui.dart';

import '../core/app_constants.dart';
import '../providers/genie_store.dart';
import '../services/auth_service.dart';
import '../theme/app_theme.dart';

/// Allows users to view and update profile details and account settings.
class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key, required this.store});

  final GenieStore store;

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameCtrl;
  late final TextEditingController _emailCtrl;
  late final TextEditingController _householdCtrl;
  late String _currency;

  @override
  void initState() {
    super.initState();
    final user = widget.store.currentUser;
    final settings = widget.store.profileSettings;
    _nameCtrl = TextEditingController(text: user?.name ?? 'Alex Morgan');
    _emailCtrl =
        TextEditingController(text: user?.email ?? 'alex@grocerygenie.app');
    _householdCtrl = TextEditingController(text: settings.householdName);
    _currency = settings.currencySymbol;
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _householdCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    await widget.store.updateProfile(
      name: _nameCtrl.text,
      email: _emailCtrl.text,
    );
    widget.store.updateProfileSettings(
      widget.store.profileSettings.copyWith(
        householdName: _householdCtrl.text.trim().isEmpty
            ? 'My Household'
            : _householdCtrl.text.trim(),
        currencySymbol: _currency,
      ),
    );
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Profile & settings updated')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.store,
      builder: (context, _) {
        final settings = widget.store.profileSettings;
        final initials = (_nameCtrl.text.trim().isNotEmpty
                ? _nameCtrl.text.trim()[0]
                : 'U')
            .toUpperCase();

        return Scaffold(
          appBar: AppBar(title: const Text('Profile & Settings')),
          body: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 720),
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
                children: [
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Row(
                        children: [
                          CircleAvatar(
                            radius: 30,
                            backgroundColor: AppTheme.mintTint,
                            child: Text(
                              initials,
                              style: const TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.w800,
                                color: AppTheme.primaryGreen,
                              ),
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  widget.store.currentUser?.name ??
                                      'GroceryGenie User',
                                  style: const TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                Text(
                                  widget.store.currentUser?.email ?? '',
                                  style: TextStyle(
                                    color: Theme.of(context)
                                        .colorScheme
                                        .onSurfaceVariant,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  '${AppConstants.appName} (${AppConstants.appId})',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                    color: AppTheme.primaryGreen,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Form(
                        key: _formKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            const Text(
                              'Account Information',
                              style: TextStyle(
                                fontWeight: FontWeight.w800,
                                fontSize: 16,
                                color: AppTheme.deepGreen,
                              ),
                            ),
                            const SizedBox(height: 14),
                            TextFormField(
                              controller: _nameCtrl,
                              validator: (v) => (v?.trim() ?? '').isEmpty
                                  ? 'Full name is required'
                                  : null,
                              decoration: const InputDecoration(
                                labelText: 'Full Name',
                                prefixIcon: Icon(Icons.person_outline),
                                border: OutlineInputBorder(),
                              ),
                            ),
                            const SizedBox(height: 12),
                            TextFormField(
                              controller: _emailCtrl,
                              keyboardType: TextInputType.emailAddress,
                              validator: (v) => AuthService.isValidEmail(v ?? '')
                                  ? null
                                  : 'Enter a valid email address',
                              decoration: const InputDecoration(
                                labelText: 'Email Address',
                                prefixIcon: Icon(Icons.email_outlined),
                                border: OutlineInputBorder(),
                              ),
                            ),
                            const SizedBox(height: 12),
                            TextFormField(
                              controller: _householdCtrl,
                              decoration: const InputDecoration(
                                labelText: 'Household Name',
                                prefixIcon: Icon(Icons.home_outlined),
                                border: OutlineInputBorder(),
                              ),
                            ),
                            const SizedBox(height: 12),
                            DropdownButtonFormField<String>(
                              initialValue: _currency,
                              decoration: const InputDecoration(
                                labelText: 'Currency Symbol',
                                prefixIcon: Icon(Icons.attach_money),
                                border: OutlineInputBorder(),
                              ),
                              items: const [
                                DropdownMenuItem(value: '\$', child: Text('USD (\$)')),
                                DropdownMenuItem(value: '₹', child: Text('INR (₹)')),
                                DropdownMenuItem(value: '€', child: Text('EUR (€)')),
                                DropdownMenuItem(value: '£', child: Text('GBP (£)')),
                              ],
                              onChanged: (v) {
                                if (v != null) setState(() => _currency = v);
                              },
                            ),
                            const SizedBox(height: 16),
                            FilledButton(
                              onPressed: _save,
                              style: FilledButton.styleFrom(
                                backgroundColor: AppTheme.primaryGreen,
                                foregroundColor: Colors.white,
                              ),
                              child: const Text('Save Profile'),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Card(
                    child: Column(
                      children: [
                        SwitchListTile.adaptive(
                          title: const Text('Low-Stock Alerts'),
                          subtitle: const Text('Notify when pantry items run low'),
                          value: settings.lowStockAlerts,
                          onChanged: (v) => widget.store.updateProfileSettings(
                            settings.copyWith(lowStockAlerts: v),
                          ),
                        ),
                        const Divider(height: 1),
                        SwitchListTile.adaptive(
                          title: const Text('Budget Alerts'),
                          subtitle: const Text('Alert at 80% and 100% spend'),
                          value: settings.budgetAlerts,
                          onChanged: (v) => widget.store.updateProfileSettings(
                            settings.copyWith(budgetAlerts: v),
                          ),
                        ),
                        const Divider(height: 1),
                        SwitchListTile.adaptive(
                          title: const Text('Dark Theme'),
                          subtitle: const Text('Switch app appearance mode'),
                          value: settings.preferDarkMode,
                          onChanged: (v) => widget.store.updateProfileSettings(
                            settings.copyWith(preferDarkMode: v),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  OutlinedButton.icon(
                    onPressed: () async {
                      await widget.store.logout();
                      if (context.mounted) Navigator.pop(context);
                    },
                    icon: const Icon(Icons.logout_rounded),
                    label: const Text('Sign Out'),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
