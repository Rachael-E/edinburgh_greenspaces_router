import 'package:flutter/material.dart';

class RouteInfoRow extends StatelessWidget {
  final String label;
  final bool selected;
  final Color color;
  final double? walkingTimeMinutes;
  final double? lengthKm;
  final double percentGreen;
  final VoidCallback? onTap;
  final IconData icon;
  final bool isDisabled;

  const RouteInfoRow({
    super.key,
    required this.label,
    required this.selected,
    required this.color,
    required this.walkingTimeMinutes,
    required this.lengthKm,
    required this.percentGreen,
    required this.onTap,
    required this.icon,
    this.isDisabled = false,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: isDisabled ? null : onTap,
      child: Opacity(
        opacity: isDisabled ? 0.5 : 1.0,
        child: Container(
          decoration: BoxDecoration(
            color: Colors.transparent,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: selected ? color : Colors.grey[300]!,
              width: 2,
            ),
            boxShadow:
                selected
                    ? [
                      BoxShadow(
                        color: color.withOpacity(0.25),
                        blurRadius: 2,
                        offset: Offset(0, 2),
                        spreadRadius: 0,
                      ),
                    ]
                    : [],
          ),
          padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
          child: Row(
            children: [
              Icon(icon, color: color, size: 20),
              const SizedBox(width: 8),
              Text(
                label,
                style: const TextStyle(
                  color: Colors.black,
                  fontWeight: FontWeight.bold,
                  fontSize: 13,
                ),
              ),
              const SizedBox(width: 9),
              Container(width: 1, height: 24, color: Colors.grey[400]),
              const SizedBox(width: 8),
              Icon(Icons.directions_walk, color: color, size: 16),
              const SizedBox(width: 4),
              Text(
                walkingTimeMinutes != null
                    ? '${walkingTimeMinutes!.toStringAsFixed(0)} min walk'
                    : '---',
                style: const TextStyle(
                  color: Colors.black,
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(width: 8),
              Icon(Icons.linear_scale, color: color, size: 16),
              const SizedBox(width: 4),
              Text(
                lengthKm != null ? '${lengthKm!.toStringAsFixed(2)} km' : '---',
                style: const TextStyle(
                  color: Colors.black,
                  fontWeight: FontWeight.w500,
                  fontSize: 12,
                ),
              ),
              const SizedBox(width: 8),
              Icon(Icons.park, color: color, size: 16),
              const SizedBox(width: 4),
              Text(
                percentGreen > 0
                    ? '${percentGreen.toStringAsFixed(1)}% green'
                    : '---',
                style: const TextStyle(
                  color: Colors.black,
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
