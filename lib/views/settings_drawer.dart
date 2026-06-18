import 'package:flutter/material.dart';

import '../data/settings.dart';

class SettingsDrawer extends StatelessWidget {
  SettingsDrawer({super.key, required this.onSave});

  final VoidCallback onSave;

  final controller = TextEditingController(text: Settings.foodPreferences);

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: ListView(
        children: [
          DrawerHeader(
            child: Text(
              'Food Preferences',
              style: TextStyle(
                fontSize: 24,
                color: Colors.black54,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          Padding(
            padding: EdgeInsets.all(8.0),
            child: TextField(
              controller: controller,
              maxLines: 5,
              decoration: InputDecoration(
                hintText: 'Enter your food preferences...',
                border: OutlineInputBorder(borderSide: BorderSide(width: 1)),
                enabledBorder: OutlineInputBorder(
                  borderSide: BorderSide(width: 1),
                ),
                focusedBorder: OutlineInputBorder(
                  borderSide: BorderSide(width: 1),
                ),
              ),
            ),
          ),

          Align(
            alignment: Alignment.centerRight,
            child: Padding(
              padding: EdgeInsets.all(8),
              child: OverflowBar(
                spacing: 8,
                children: [
                  ElevatedButton(
                    onPressed: () => Navigator.pop(context),
                    child: Text('Cancel'),
                  ),
                  OutlinedButton(
                    onPressed: () {
                      Settings.setFoodPreferences(controller.text);
                      Navigator.pop(context);
                      onSave();
                    },
                    child: Text('Save'),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
