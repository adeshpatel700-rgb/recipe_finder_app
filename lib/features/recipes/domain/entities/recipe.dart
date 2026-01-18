import 'package:equatable/equatable.dart';

class Recipe extends Equatable {
  final String id;
  final String name;
  final String? category;
  final String? area;
  final String? instructions;
  final String thumbnail;
  final String? youtubeUrl;
  final List<String> ingredients;
  final List<String> measures;

  const Recipe({
    required this.id,
    required this.name,
    this.category,
    this.area,
    this.instructions,
    required this.thumbnail,
    this.youtubeUrl,
    required this.ingredients,
    required this.measures,
  });

  @override
  List<Object?> get props => [
        id,
        name,
        category,
        area,
        instructions,
        thumbnail,
        youtubeUrl,
        ingredients,
        measures,
      ];
}
