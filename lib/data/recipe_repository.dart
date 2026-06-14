import 'dart:convert';
import 'package:ai_chatbot_app/data/recipe_data.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'dart:io' as io;
import 'package:path/path.dart' as path;
import 'package:path_provider/path_provider.dart' as pp;

class RecipeRepository {
  static const newRecipeID = '_NEW_RECIPE_';
  static const _fileName = 'recipes.json';

  static const _assetFileName = 'assets/recipes_default.json';

  static List<Recipe>? _recipes;

  static final items = ValueNotifier<Iterable<Recipe>>([]);

  static Future<void> init() async {
    assert(_recipes == null, 'call init() only once');
    _recipes = await _loadRecipes();
    items.value = _recipes!;
  }

  static Iterable<Recipe> get recipes {
    assert(_recipes != null, 'call init() first');
    return _recipes!;
  }


  static Recipe getRecipe(String recipeId){
    assert(_recipes != null, 'call init() first');
    if(recipeId == newRecipeID) return Recipe.empty(newRecipeID);
    return _recipes!.singleWhere((r) => r.id == recipeId);
  }

  static Future<io.File> get _recipeFile async {
    final directory = await pp.getApplicationSupportDirectory();
    return io.File(path.join(directory.path, _fileName));
  }

  static Future<List<Recipe>> _loadRecipes() async {
    /// seed empty recipe file w/ sample recipes; note: we're not loading from
    /// a file on the web; all recipes are in memory for the sessions only
    late final String contents;
    if (!kIsWeb) {
      final recipeFile = await _recipeFile;
      contents = await recipeFile.exists()
          ? await recipeFile.readAsString()
          : await rootBundle.loadString(_assetFileName);
    } else {
      contents = await rootBundle.loadString(_assetFileName);
    }

    final jsonList = jsonDecode(contents) as List;
    return jsonList.map((json) => Recipe.fromJson(json)).toList();
  }
}
