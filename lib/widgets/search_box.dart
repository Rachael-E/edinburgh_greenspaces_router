import 'package:flutter/material.dart';

class SearchBox extends StatelessWidget {
  final TextEditingController controller;
  final String hintText;
  final IconData prefixIcon;
  final void Function(String) onChanged;
  final bool showSuggestions;
  final List<String> suggestions;
  final void Function(String) onSuggestionTap;

  const SearchBox({
    super.key,
    required this.controller,
    required this.hintText,
    required this.prefixIcon,
    required this.onChanged,
    required this.showSuggestions,
    required this.suggestions,
    required this.onSuggestionTap,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        TextField(
          controller: controller,
          style: const TextStyle(fontSize: 13),
          decoration: InputDecoration(
            hintText: hintText,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
            prefixIcon: Icon(prefixIcon, size: 20),
            isDense: true,
            contentPadding: const EdgeInsets.all(5.0),
          ),
          onChanged: onChanged,
        ),
        if (showSuggestions)
          SuggestionsList(
            suggestions: suggestions,
            onSuggestionTap: onSuggestionTap,
          ),
      ],
    );
  }
}

class SuggestionsList extends StatelessWidget {
  final List<String> suggestions;
  final void Function(String) onSuggestionTap;

  const SuggestionsList({
    super.key,
    required this.suggestions,
    required this.onSuggestionTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(maxHeight: 150),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        boxShadow: const [
          BoxShadow(color: Colors.black12, blurRadius: 4, offset: Offset(0, 2)),
        ],
      ),
      child: ListView.builder(
        shrinkWrap: true,
        itemCount: suggestions.length,
        itemBuilder: (context, index) {
          final suggestion = suggestions[index];
          return ListTile(
            title: Text(suggestion),
            onTap: () => onSuggestionTap(suggestion),
          );
        },
      ),
    );
  }
}
