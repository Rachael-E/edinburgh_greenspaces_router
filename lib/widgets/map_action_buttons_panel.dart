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

class MapActionButton extends StatelessWidget {
  final Color backgroundColor;
  final Color borderColor;
  final Icon icon;
  final VoidCallback? onPressed;
  final double size;
  final bool isDisabled;
  final String? tooltip;

  const MapActionButton({
    super.key,
    required this.backgroundColor,
    required this.borderColor,
    required this.icon,
    required this.onPressed,
    this.size = 40,
    this.isDisabled = false,
    this.tooltip,
  });

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: isDisabled ? 0.4 : 1.0,
      child: Tooltip(
        message: tooltip ?? '',
        waitDuration: const Duration(milliseconds: 400),
        decoration: BoxDecoration(
          color: const Color.fromARGB(255, 100, 86, 103), // dark green
          borderRadius: BorderRadius.circular(12),
        ),
        textStyle: const TextStyle(color: Colors.white),
        child: Container(
          decoration: BoxDecoration(
            color: backgroundColor,
            shape: BoxShape.circle,
            border: Border.all(color: borderColor, width: 2),
          ),
          width: size,
          height: size,
          child: IconButton(
            icon: icon,
            onPressed: isDisabled ? null : onPressed,
            padding: EdgeInsets.zero,
            splashRadius: size / 2,
          ),
        ),
      ),
    );
  }
}

class MapActionButtonsPanel extends StatelessWidget {
  final bool hasSelectedGraphic;
  final bool hasAnyGraphics;
  final VoidCallback? onDeleteMarker;
  final VoidCallback? onReset;
  final VoidCallback? onShowInfo;

  const MapActionButtonsPanel({
    super.key,
    required this.hasSelectedGraphic,
    required this.hasAnyGraphics,
    required this.onDeleteMarker,
    required this.onReset,
    required this.onShowInfo,
  });

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.bottomRight,
      child: Padding(
        padding: const EdgeInsets.only(bottom: 22, right: 0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            MapActionButton(
              backgroundColor: Colors.white,
              borderColor:
                  hasSelectedGraphic
                      ? Colors.green.withAlpha(0xCC)
                      : Colors.purple.withAlpha(0x99),
              icon: const Icon(
                Icons.edit_location_alt,
                size: 26,
                color: Colors.purple,
              ),
              onPressed: hasSelectedGraphic ? onDeleteMarker : null,
              isDisabled: !hasSelectedGraphic,
              tooltip: 'Edit marker location',
            ),
            const SizedBox(height: 8),
            MapActionButton(
              backgroundColor: Colors.white,
              borderColor: Colors.purple.withAlpha(0x99),
              icon: const Icon(Icons.delete, size: 26, color: Colors.purple),
              onPressed: hasAnyGraphics ? onReset : null,
              isDisabled: !hasAnyGraphics,
              tooltip: 'Start over',
            ),
            const SizedBox(height: 8),
            MapActionButton(
              backgroundColor: Colors.purple,
              borderColor: Colors.purple,
              icon: const Icon(
                Icons.info_outline,
                size: 26,
                color: Colors.white,
              ),
              onPressed: onShowInfo,
              tooltip: 'App info',
            ),
          ],
        ),
      ),
    );
  }
}
