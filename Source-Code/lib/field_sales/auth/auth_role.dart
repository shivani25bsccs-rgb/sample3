enum AuthRole { salesExecutive, manager }

extension AuthRoleLabel on AuthRole {
  String get label => switch (this) {
        AuthRole.salesExecutive => 'Sales Executive',
        AuthRole.manager => 'Manager',
      };

  bool get canManageTeam => this == AuthRole.manager;
}
