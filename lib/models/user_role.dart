// Yousef (Task 1) | Screens 1, 7–9, 12, 14, 19–21 | Widgets pp. 11, 18–20, 23, 25, 30–32 (users p. 33) | Firebase p. 2 | Customer, manager and mechanic roles. | Shared with Joanne, Member 3, Member 4
enum UserRole
{
  customer,
  manager,
  mechanic;

  static UserRole? fromString(String? role)
  {
    switch(role)
    {
      case 'customer':
        return UserRole.customer;

      case 'manager':
        return UserRole.manager;

      case 'mechanic':
        return UserRole.mechanic;

      default:
        return null;
    }
  }
}