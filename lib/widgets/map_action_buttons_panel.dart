import 'package:flutter/material.dart';

class MapActionButton extends StatelessWidget {
  final Color backgroundColor;
  final Color borderColor;
  final Icon icon;
  final VoidCallback? onPressed;
  final double size;
  final bool isDisabled;

  const MapActionButton({
    super.key,
    required this.backgroundColor,
    required this.borderColor,
    required this.icon,
    required this.onPressed,
    this.size = 40,
    this.isDisabled = false,
  });

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: isDisabled ? 0.4 : 1.0,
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
    );
  }
}

class MapActionButtonsPanel extends StatelessWidget {
  final bool hasSelectedGraphic;
  final bool hasAnyGraphics;
  final VoidCallback? onDeleteMarker;
  final VoidCallback? onReset;
  final VoidCallback? onShowInfo;
  final String? mapName;

  const MapActionButtonsPanel({
    super.key,
    required this.hasSelectedGraphic,
    required this.hasAnyGraphics,
    required this.onDeleteMarker,
    required this.onReset,
    required this.onShowInfo,
    this.mapName,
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
                      ? Colors.green.withOpacity(0.8)
                      : Colors.purple.withOpacity(0.6),
              icon: const Icon(
                Icons.edit_location_alt,
                size: 26,
                color: Colors.purple,
              ),
              onPressed: hasSelectedGraphic ? onDeleteMarker : null,
              isDisabled: !hasSelectedGraphic,
            ),
            const SizedBox(height: 8),
            MapActionButton(
              backgroundColor: Colors.white,
              borderColor: Colors.purple.withOpacity(0.6),
              icon: const Icon(Icons.delete, size: 26, color: Colors.purple),
              onPressed: hasAnyGraphics ? onReset : null,
              isDisabled: !hasAnyGraphics,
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
            ),
          ],
        ),
      ),
    );
  }
}
