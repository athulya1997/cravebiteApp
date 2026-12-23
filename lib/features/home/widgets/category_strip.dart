import 'package:flutter/material.dart';
import '../../../core/widgets/food_image.dart';
import '../../../models/category_model.dart';

/// Horizontal scrollable food category strip.
class CategoryStrip extends StatelessWidget {
  final List<CategoryModel> categories;
  final ValueChanged<CategoryModel> onSelect;

  const CategoryStrip({
    super.key,
    required this.categories,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 106,
      child: ListView.separated(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        scrollDirection: Axis.horizontal,
        itemCount: categories.length,
        separatorBuilder: (_, __) => const SizedBox(width: 14),
        itemBuilder: (_, i) {
          final cat = categories[i];
          return GestureDetector(
            onTap: () => onSelect(cat),
            child: SizedBox(
              width: 74,
              child: Column(
                children: [
                  Container(
                    width: 68,
                    height: 68,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: Theme.of(context).colorScheme.outline,
                      ),
                    ),
                    child: FoodImage(
                      imageUrl: cat.imageUrl,
                      width: 68,
                      height: 68,
                      borderRadius: BorderRadius.circular(34),
                      fallbackIcon: Icons.fastfood_rounded,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    cat.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: Theme.of(context).textTheme.bodyLarge?.color,
                        ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
