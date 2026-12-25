// Yousef (Task 1) | Screens 1, 6–7, 9, 11–12, 19 | Widgets pp. 11, 17–18, 20, 22–23, 30 (L11) | Derive avatar initials from the first and last name. | Shared with Joanne, Member 3
// Yousef (Task 1) | Generate initials from the user's name.

class Initials
{
  static String generate(String fullName)
  {
    String name = fullName.trim();
    if(name.isEmpty)
    {
      return '';
    }
    List<String> names = name.split(RegExp(r'\s+'));
    if(names.length == 1)
    {
      return names.first[0].toUpperCase();
    }
    return (names.first[0] + names.last[0]).toUpperCase();
  }
}