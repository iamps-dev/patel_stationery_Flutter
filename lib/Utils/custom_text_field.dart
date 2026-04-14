  import 'package:flutter/material.dart';
  
  class CustomTextField extends StatelessWidget {
    final TextEditingController controller;
    final String label;
    final TextInputType keyboardType;
  
    const CustomTextField({
      super.key,
      required this.controller,
      required this.label,
      this.keyboardType = TextInputType.text,
    });
  
    @override
    Widget build(BuildContext context) {
      return Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: TextField(
          controller: controller,
          keyboardType: keyboardType,
          decoration: InputDecoration(
            labelText: label,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
        ),
      );
    }
  }