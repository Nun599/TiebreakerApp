import 'package:flutter/material.dart';

class ShoeCard extends StatelessWidget {
  final String shoeType;
  final String imagePath; // Can be icon or asset later
  final bool isSelected;
  final VoidCallback onTap;

  const ShoeCard({
    super.key,
    required this.shoeType,
    required this.imagePath,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 120,
        padding: const EdgeInsets.all(16),
        margin: const EdgeInsets.symmetric(horizontal: 8),
        decoration: BoxDecoration(
          color: isSelected ? Colors.orange : Colors.grey[200],
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: isSelected ? Colors.orange : Colors.grey),
        ),
        child: Column(
          children: [
            Text('👟', style: TextStyle(fontSize: 48, fontWeight: FontWeight.bold, color: isSelected ? Colors.white : Colors.orange)),
            const SizedBox(height: 8),
            Text(
              shoeType,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: isSelected ? Colors.white : Colors.black87,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
