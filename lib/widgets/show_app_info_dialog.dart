import 'package:flutter/material.dart';

class ShowAppInfoDialog extends StatelessWidget {
  const ShowAppInfoDialog({super.key});

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('App Information'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(Icons.info_outline, color: Colors.blue, size: 20),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'This app allows you to find greener walking routes in Edinburgh. Compare them with the shortest route available and choose the best option for your journey - you may be surprised by how little further you have to travel to spend more time in urban green space!',
                  style: const TextStyle(fontSize: 14),
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(
                Icons.warning_amber_rounded,
                color: Colors.orange,
                size: 20,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Disclaimer: This app is for inspiration and planning only. Route results may not reflect real-world walkability. The routing does not account for elevation differences (e.g. bridges or underpasses) or whether streets are pedestrian-only or vehicle-accessible.',
                  style: const TextStyle(fontSize: 13, color: Colors.black87),
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(Icons.info_outline, color: Colors.purple, size: 20),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Powered by Esri. This app was built with the ArcGIS Maps SDK for Flutter. It uses a network dataset customised to calculate routes through green spaces, authored in ArcGIS Pro.',
                  style: const TextStyle(fontSize: 13, color: Colors.black87),
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(Icons.attribution, color: Colors.purple, size: 20),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Contains OS data © Crown copyright and database right 2025 (network and openspace data), green space data from OpenStreetMap, tree data Copyright City of Edinburgh Council, contains Ordnance Survey data © Crown copyright and database right 2025.',
                  style: const TextStyle(fontSize: 13, color: Colors.black87),
                ),
              ),
            ],
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('OK'),
        ),
      ],
    );
  }
}
