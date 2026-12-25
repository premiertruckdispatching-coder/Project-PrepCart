class RecipeIngredient {
  final String rawText;
  final String cleanedName;

  const RecipeIngredient({required this.rawText, required this.cleanedName});

  RecipeIngredient copyWith({String? rawText, String? cleanedName}) => RecipeIngredient(rawText: rawText ?? this.rawText, cleanedName: cleanedName ?? this.cleanedName);

  Map<String, dynamic> toJson() => {'rawText': rawText, 'cleanedName': cleanedName};

  factory RecipeIngredient.fromJson(Map<String, dynamic> json) => RecipeIngredient(rawText: (json['rawText'] ?? '').toString(), cleanedName: (json['cleanedName'] ?? '').toString());
}
