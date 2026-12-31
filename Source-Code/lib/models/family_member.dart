/// Access role for members inside a GroceryGenie household.
enum FamilyRole { owner, editor, viewer }

/// Represents a family member collaborating on the shared shopping list.
class FamilyMember {
  const FamilyMember({
    required this.id,
    required this.name,
    required this.email,
    this.role = FamilyRole.editor,
    this.isPending = false,
  });

  final String id;
  final String name;
  final String email;
  final FamilyRole role;
  final bool isPending;

  bool get canEdit => role == FamilyRole.owner || role == FamilyRole.editor;

  FamilyMember copyWith({FamilyRole? role, bool? isPending}) {
    return FamilyMember(
      id: id,
      name: name,
      email: email,
      role: role ?? this.role,
      isPending: isPending ?? this.isPending,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'email': email,
        'role': role.name,
        'isPending': isPending,
      };

  factory FamilyMember.fromJson(Map<String, dynamic> json) {
    final roleName = json['role'] as String? ?? 'editor';
    final role = FamilyRole.values.firstWhere(
      (r) => r.name == roleName,
      orElse: () => FamilyRole.editor,
    );
    return FamilyMember(
      id: json['id'] as String,
      name: json['name'] as String? ?? 'Member',
      email: json['email'] as String? ?? '',
      role: role,
      isPending: json['isPending'] as bool? ?? false,
    );
  }
}
