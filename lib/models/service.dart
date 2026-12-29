// Member 3 (Task 3) | Screens 1–2, 13 | Widgets pp. 11–13, 24 (services p. 35) | Firebase p. 5 | Service name, icon, duration and availability. | Shared with Joanne
class Service
{
  final String id;
  final String name;
  final String icon;
  final int durationMin;
  final bool enabled;
  final int sortOrder;

  const Service({
    required this.id,
    required this.name,
    required this.icon,
    required this.durationMin,
    required this.enabled,
    required this.sortOrder,
  });

  //The document ID stays outside the stored fields.
  factory Service.fromMap(String id, Map<String, dynamic> data)
  {
    return Service(
      id: id,
      name: data['name'] as String,
      icon: data['icon'] as String,
      durationMin: data['durationMin'] as int,
      enabled: data['enabled'] as bool,
      sortOrder: data['sortOrder'] as int,
    );
  }

  Map<String, dynamic> toMap()
  {
    return {
      'name': name.trim(),
      'icon': icon.trim(),
      'durationMin': durationMin,
      'enabled': enabled,
      'sortOrder': sortOrder,
    };
  }

  String get durationLabel
  {
    final hours = durationMin ~/ 60;
    final minutes = durationMin % 60;
    if(hours == 0) return 'About $minutes min';
    if(minutes == 0) return 'About $hours hr';
    return 'About $hours hr $minutes min';
  }
}