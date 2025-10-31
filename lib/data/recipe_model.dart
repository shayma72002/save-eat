class RecipeModel {
  int? id;
  String title;
  String ingredients;
  String instructions;
  String date;
  String? image;

  RecipeModel({
    this.id,
    required this.title,
    required this.ingredients,
    required this.instructions,
    required this.date,
    this.image,
  });

  factory RecipeModel.fromJson(Map<String, dynamic> json) {
    return RecipeModel(
      id: json['id'],
      title: json['title'],
      ingredients: json['ingredients'],
      instructions: json['instructions'],
      date: json['date'],
      image: json['image'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'ingredients': ingredients,
      'instructions': instructions,
      'date': date,
      'image': image,
    };
  }
}
