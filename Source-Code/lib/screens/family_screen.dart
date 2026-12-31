import 'package:material_ui/material_ui.dart';

import '../models/family_member.dart';
import '../providers/genie_store.dart';
import '../services/auth_service.dart';
import '../theme/app_theme.dart';

/// Manage household members, invitations, and shared list permissions.
class FamilyScreen extends StatelessWidget {
  const FamilyScreen({super.key, required this.store});

  final GenieStore store;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        final members = store.familyMembers;
        final sharedCount = store.sharedGroceryItems.length;

        return Scaffold(
          appBar: AppBar(title: const Text('Family Management')),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: () => _showInviteDialog(context),
            icon: const Icon(Icons.person_add_alt_1_outlined),
            label: const Text('Invite'),
          ),
          body: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 960),
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 88),
                children: [
                  Card(
                    child: ListTile(
                      leading: const CircleAvatar(
                        backgroundColor: AppTheme.mintTint,
                        child: Icon(
                          Icons.group_outlined,
                          color: AppTheme.primaryGreen,
                        ),
                      ),
                      title: Text(
                        '${members.length} household members',
                        style: const TextStyle(fontWeight: FontWeight.w800),
                      ),
                      subtitle: Text(
                        '$sharedCount shared items currently on the common shopping list',
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  ...members.map(
                    (member) => Card(
                      margin: const EdgeInsets.only(bottom: 10),
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: member.isPending
                              ? colors.surfaceContainerHighest
                              : AppTheme.mintTint,
                          child: Text(
                            member.name.isNotEmpty
                                ? member.name[0].toUpperCase()
                                : '?',
                            style: const TextStyle(
                              fontWeight: FontWeight.w800,
                              color: AppTheme.primaryGreen,
                            ),
                          ),
                        ),
                        title: Text(
                          member.name,
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                        subtitle: Text(
                          '${member.email} • ${member.role.name.toUpperCase()}${member.isPending ? ' (Invited)' : ''}',
                        ),
                        trailing: member.role == FamilyRole.owner
                            ? const Chip(label: Text('Owner'))
                            : PopupMenuButton<String>(
                                onSelected: (action) {
                                  if (action == 'editor') {
                                    store.updateFamilyRole(
                                      member.id,
                                      FamilyRole.editor,
                                    );
                                  } else if (action == 'viewer') {
                                    store.updateFamilyRole(
                                      member.id,
                                      FamilyRole.viewer,
                                    );
                                  } else if (action == 'remove') {
                                    store.removeFamilyMember(member.id);
                                  }
                                },
                                itemBuilder: (_) => const [
                                  PopupMenuItem(
                                    value: 'editor',
                                    child: Text('Set as Editor'),
                                  ),
                                  PopupMenuItem(
                                    value: 'viewer',
                                    child: Text('Set as Viewer'),
                                  ),
                                  PopupMenuItem(
                                    value: 'remove',
                                    child: Text('Remove member'),
                                  ),
                                ],
                              ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Future<void> _showInviteDialog(BuildContext context) async {
    final nameCtrl = TextEditingController();
    final emailCtrl = TextEditingController();
    FamilyRole role = FamilyRole.editor;

    await showDialog<void>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Invite Family Member'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameCtrl,
                decoration: const InputDecoration(
                  labelText: 'Full Name',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: emailCtrl,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(
                  labelText: 'Email Address',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<FamilyRole>(
                initialValue: role,
                decoration: const InputDecoration(
                  labelText: 'Permission Role',
                  border: OutlineInputBorder(),
                ),
                items: const [
                  DropdownMenuItem(
                    value: FamilyRole.editor,
                    child: Text('Editor (Can update list)'),
                  ),
                  DropdownMenuItem(
                    value: FamilyRole.viewer,
                    child: Text('Viewer (Read only)'),
                  ),
                ],
                onChanged: (v) {
                  if (v != null) setDialogState(() => role = v);
                },
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () {
                if (nameCtrl.text.trim().isEmpty ||
                    !AuthService.isValidEmail(emailCtrl.text)) {
                  return;
                }
                store.inviteFamilyMember(
                  name: nameCtrl.text,
                  email: emailCtrl.text,
                  role: role,
                );
                Navigator.pop(context);
              },
              child: const Text('Send Invite'),
            ),
          ],
        ),
      ),
    );
  }
}
