import 'package:uuid/uuid.dart';

class Recipe {
  final String id;
  final String title;
  final String description;
  final List<String> ingredients;
  final List<String> instructions;
  final List<String> tags;
  final String notes;

  Recipe({
    required this.id,
    required this.title,
    required this.description,
    required this.ingredients,
    required this.instructions,
    this.tags = const [],
    this.notes = '',
  });

  Recipe.empty(String id)
    : this(
        id: id,
        title: '',
        description: '',
        ingredients: [],
        instructions: [],
        tags: [],
        notes: '',
      );

  /// convert server json data to dart object
  factory Recipe.fromJson(Map<String, dynamic> json) => Recipe(
    id: json['id'] ?? const Uuid().v4(),
    title: json['title'],
    description: json['description'],
    ingredients: List<String>.from(json['ingredients']),
    instructions: List<String>.from(json['instructions']),
    tags: json['tags'] == null ? [] : List<String>.from(json['tags']),
    notes: json['notes'] ?? '',
  );

  /// send dart object to json server
  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'description': description,
    'ingredients': ingredients,
    'instructions': instructions,
    'tags': tags,
    'notes': notes,
  };
}

class RecipeEmbedding {
  final String id;
  final List<double> embedding;

  RecipeEmbedding({required this.id, required this.embedding});

  factory RecipeEmbedding.fromJson(Map<String, dynamic> json) =>
      RecipeEmbedding(
        id: json['id'],
        embedding: List<double>.from(json['embedding']),
      );

  Map<String, dynamic> toJson() => {'id': id, 'embedding': embedding};
}
