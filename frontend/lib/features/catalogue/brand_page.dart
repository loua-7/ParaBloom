import 'package:flutter/material.dart';

import '../../models/catalogue_meta.dart';
import 'collection_page.dart';

class BrandPage extends StatelessWidget {
  const BrandPage({super.key, required this.brand});

  final BrandInfo brand;

  @override
  Widget build(BuildContext context) {
    return CollectionPage(
      title: brand.name,
      subtitle: brand.description,
      imageUrl: brand.logoUrl,
      brand: brand.name,
    );
  }
}
