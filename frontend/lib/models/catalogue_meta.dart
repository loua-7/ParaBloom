class BannerItem {
  const BannerItem({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.imageUrl,
    required this.linkType,
    this.linkValue,
    this.position = 0,
  });

  final int id;
  final String title;
  final String subtitle;
  final String imageUrl;
  final String linkType;
  final String? linkValue;
  final int position;

  factory BannerItem.fromJson(Map<String, dynamic> json) {
    return BannerItem(
      id: (json['id'] as num?)?.toInt() ?? 0,
      title: json['title'] as String? ?? '',
      subtitle: json['subtitle'] as String? ?? '',
      imageUrl: json['imageUrl'] as String? ?? '',
      linkType: json['linkType'] as String? ?? 'none',
      linkValue: json['linkValue'] as String?,
      position: (json['position'] as num?)?.toInt() ?? 0,
    );
  }
}

class BrandInfo {
  const BrandInfo({
    required this.id,
    required this.name,
    required this.slug,
    this.logoUrl,
    this.description,
  });

  final int id;
  final String name;
  final String slug;
  final String? logoUrl;
  final String? description;

  factory BrandInfo.fromJson(Map<String, dynamic> json) {
    return BrandInfo(
      id: (json['id'] as num?)?.toInt() ?? 0,
      name: json['name'] as String? ?? '',
      slug: json['slug'] as String? ?? '',
      logoUrl: json['logoUrl'] as String?,
      description: json['description'] as String?,
    );
  }
}

class CategoryInfo {
  const CategoryInfo({
    required this.id,
    required this.name,
    required this.slug,
    this.imageUrl,
    this.description,
  });

  final int id;
  final String name;
  final String slug;
  final String? imageUrl;
  final String? description;

  factory CategoryInfo.fromJson(Map<String, dynamic> json) {
    return CategoryInfo(
      id: (json['id'] as num?)?.toInt() ?? 0,
      name: json['name'] as String? ?? '',
      slug: json['slug'] as String? ?? '',
      imageUrl: json['imageUrl'] as String?,
      description: json['description'] as String?,
    );
  }
}
