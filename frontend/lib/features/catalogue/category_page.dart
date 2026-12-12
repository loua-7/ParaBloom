import 'package:flutter/material.dart';

import '../../models/catalogue_meta.dart';
import 'collection_page.dart';

class CategoryPage extends StatelessWidget {
  const CategoryPage({super.key, required this.category});

  final CategoryInfo category;

  @override
  Widget build(BuildContext context) {
    return CollectionPage(
      title: category.name,
      subtitle: category.description,
      imageUrl: category.imageUrl,
      category: category.name,
    );
  }
}
