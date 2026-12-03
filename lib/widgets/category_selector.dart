import 'package:flutter/material.dart';

class CategorySelector extends StatelessWidget {
  final List<String> categories;
  final String selectedCategory;
  final IconData Function(String) categoryIcon;
  final ValueChanged<String> onCategoryChanged;

  const CategorySelector({
    super.key,
    required this.categories,
    required this.selectedCategory,
    required this.categoryIcon,
    required this.onCategoryChanged,
  });

  @override
  Widget build(BuildContext context) {
    const Color purple = Color(0xFF3927D9);

    return SizedBox(
      height: 48,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        itemCount: categories.length,
        itemBuilder: (context, index) {
          String category = categories[index];
          bool selected = selectedCategory == category;

          return Padding(
            padding: const EdgeInsets.only(right: 10),
            child: ElevatedButton.icon(
              onPressed: () => onCategoryChanged(category),
              icon: Icon(
                categoryIcon(category),
                size: 18,
              ),
              label: Text(category),
              style: ElevatedButton.styleFrom(
                backgroundColor:
                selected ? purple : Colors.white,
                foregroundColor:
                selected ? Colors.white : Colors.black87,
                elevation: selected ? 2 : 0,
                padding: const EdgeInsets.symmetric(
                  horizontal: 17,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(25),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
