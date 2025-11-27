import 'package:flutter/material.dart';

class NotificationTile extends StatelessWidget {
  final Color color;
  final String title;
  final String subtitle;
  final String time;
  final String attendance;
  final String? moreInfo;

  const NotificationTile({
    super.key,
    required this.color,
    required this.title,
    required this.subtitle,
    required this.time,
    required this.attendance,
    this.moreInfo,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade300, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 🔹 Title + Attendance Badge
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  attendance,
                  style: TextStyle(color: color, fontWeight: FontWeight.w600),
                ),
              ),
            ],
          ),

          const SizedBox(height: 6),

          // 🔹 Subtitle
          Text(subtitle, style: const TextStyle(color: Colors.black87)),

          const SizedBox(height: 6),

          // 🔹 Time with calendar icon
          Row(
            children: [
              const Icon(Icons.calendar_today, size: 14, color: Colors.black54),
              const SizedBox(width: 4),
              Text(
                time,
                style: const TextStyle(fontSize: 12, color: Colors.black54),
              ),
            ],
          ),

          if (moreInfo != null) ...[
            const SizedBox(height: 6),
            Text(
              moreInfo!,
              style: const TextStyle(fontSize: 12, color: Colors.blueGrey),
            ),
          ],
        ],
      ),
    );
  }
}
