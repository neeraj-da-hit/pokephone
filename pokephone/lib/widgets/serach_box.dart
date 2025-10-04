import 'package:flutter/material.dart';

class SearchBox extends StatelessWidget {
  final TextEditingController? controller;
  final double borderWidth;
  final ValueChanged<String>? onChanged; // ✅ Add this

  const SearchBox({
    super.key,
    this.controller,
    this.borderWidth = 4.0,
    this.onChanged, // ✅ Accept callback
  });

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      onChanged: onChanged, // ✅ Call it on text change
      decoration: InputDecoration(
        prefixIcon: const Icon(Icons.search),
        hintText: 'Search Pokémon...',
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(50),
          borderSide: BorderSide(color: Colors.black, width: borderWidth),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(50),
          borderSide: BorderSide(color: Colors.black, width: borderWidth),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(50),
          borderSide: BorderSide(color: Colors.brown, width: borderWidth),
        ),
      ),
    );
  }
}
