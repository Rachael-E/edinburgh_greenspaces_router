//  Copyright [2025] [Rachael Ellen]

//  Licensed under the Apache License, Version 2.0 (the "License");
//  you may not use this file except in compliance with the License.
//  You may obtain a copy of the License at

//      http://www.apache.org/licenses/LICENSE-2.0

//  Unless required by applicable law or agreed to in writing, software
//  distributed under the License is distributed on an "AS IS" BASIS,
//  WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
//  See the License for the specific language governing permissions and
//  limitations under the License.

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
                        color: color.withValues(alpha: 0.25),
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
              const SizedBox(width: 2),
              Text(
                label,
                style: const TextStyle(
                  color: Colors.black,
                  fontWeight: FontWeight.bold,
                  fontSize: 13,
                ),
              ),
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
