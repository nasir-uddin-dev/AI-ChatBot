import 'package:ai_chatbot_app/data/recipe_repository.dart';
import 'package:ai_chatbot_app/data/settings.dart';
import 'package:ai_chatbot_app/pages/split_or_tabs.dart';
import 'package:firebase_ai/firebase_ai.dart';
import 'package:flutter/material.dart';
import 'package:flutter_ai_toolkit/flutter_ai_toolkit.dart';
import 'package:go_router/go_router.dart';

import '../views/settings_drawer.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final String _searchText = '';

  late LlmProvider _provider = _createProvider();

  /// create a new provider with the given history and the current settings
  LlmProvider _createProvider([List<ChatMessage>? history]) => FirebaseProvider(
    model: FirebaseAI.googleAI().generativeModel(
      model: 'gemini-2.0-flash',
      generationConfig: GenerationConfig(
        responseMimeType: 'application/json',
        responseSchema: Schema(
          SchemaType.object,
          properties: {
            'recipes': Schema(
              SchemaType.object,
              properties: {
                'text': Schema(SchemaType.string),
                'recipe': Schema(
                  SchemaType.object,
                  properties: {
                    'title': Schema(SchemaType.string),
                    'description': Schema(
                      SchemaType.array,
                      items: Schema(SchemaType.string),
                    ),
                    'instructions': Schema(
                      SchemaType.array,
                      items: Schema(SchemaType.string),
                    ),
                  },
                ),
              },
            ),
            'text': Schema(SchemaType.string),
          },
        ),
      ),
      systemInstruction: Content.system(
        '''You are a helpful assistant that generates recipes based on the ingredients and instructions provided as well as my food preference, which are as follows: ${Settings.foodPreferences.isEmpty ? 'I don\'t have any food preferences' : Settings.foodPreferences} 
        
        You should keep things casual and friendly. You may generate multiple recipes in a single response, but only if asked. Generate each response in JSON format with the following schema, including one or more "text" and "recipe" pairs as well as any trailing text commentary you care to provide:
        
        {
        "recipes":[
        {
        "text": "Any commentary you care to provide about the recipe.",
        "recipe":
        {
        "title": "Recipe Title",
        "description": "Recipe Description",
        "ingredients": ["Ingredient 1", "Ingredient 2", "Ingredient 3"],
        "instructions": ["Instruction 1", "Instruction 2", "Instruction 3"]
        }
        }
        ]
        "text": "any final commentary you care to provide"
        }
        ''',
      ),
    ),
  );

  final _welcomeMessage =
      'Hello and welcome to the Recipes sample app!\n\nIn this'
      'app, you can generate recipes based on the ingredients and instructions provided'
      'as well as your food preferences.\n\nIt also demonstrates several real-world use'
      'cases for the Flutter AI Toolkit.\n\nEnjoy!';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Example: Recipes',
          style: TextStyle(
            fontSize: 24,
            color: Colors.black,
            fontWeight: FontWeight.w500,
          ),
        ),
        actions: [
          IconButton(
            onPressed: _onAdd,
            tooltip: 'Add Recipe',
            icon: Icon(Icons.add, size: 24),
          ),
        ],
      ),
      drawer: Builder(
        builder: (context) => SettingsDrawer(onSave: _onSettingsSave),
      ),
      body: SplitOrTabs(
        tabs: [
          Tab(text: 'Recipes'),
          Tab(text: 'Chat'),
        ],
        children: [],
      ),
    );
  }

  void _onAdd() => context.goNamed(
    'edit',
    pathParameters: {'recipe': RecipeRepository.newRecipeID},
  );

  void _onSettingsSave() => setState(() {
    /// move the history over from the old provider to the new one
    final history = _provider.history.toList();
    _provider = _createProvider(history);
  });
}
