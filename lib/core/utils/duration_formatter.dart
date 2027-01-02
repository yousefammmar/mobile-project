// Joanne (Task 2) | Screens 1–2, 13, 16–17 | Widgets pp. 11–13, 24, 27–28 (durations pp. 35–36) | Format service estimates and elapsed minutes. | Shared with Member 3, Member 4

class DurationFormatter
{
  static String formatMinutes(int minutes)
  {
    if (minutes < 60)
    {
      return '$minutes min';
    }
    final hours = minutes ~/ 60;
    final mins = minutes % 60;
    if (mins == 0)
    {
      return '$hours hr${hours > 1 ? 's' : ''}';
    }
    return '$hours hr ${mins}m';
  }

  static String formatDuration(Duration duration)
  {
    final hours = duration.inHours;
    final minutes = duration.inMinutes % 60;
    final seconds = duration.inSeconds % 60;

    if (hours > 0)
    {
      return '$hours:${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
    }
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }
}
