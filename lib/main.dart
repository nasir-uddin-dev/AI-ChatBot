import 'dart:convert';
import 'dart:developer';
import 'package:ai_chatbot_app/firebase_options.dart';
import 'package:firebase_ai/firebase_ai.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_ai_toolkit/flutter_ai_toolkit.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io' as io;
import 'package:path/path.dart' as path;
import 'package:path_provider/path_provider.dart' as pp;

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter Demo',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
      ),
      home: const MyHomePage(title: 'AI ChatBot'),
    );
  }
}

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key, required this.title});

  final String title;

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  void _onCancel(BuildContext context) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Chat cancelled')));
  }

  /// create a new provider with the given history and the current settings
  late final _provider = FirebaseProvider(
    model: FirebaseAI.googleAI().generativeModel(model: 'gemini-2.5-flash'),
  );

  /// A reference to a Directory ( or folder) on the file system
  io.Directory? _historyDir;

  @override
  void initState() {
    super.initState();
    _provider.addListener(_saveHistory);
    _loadHistory();
  }

  @override
  void dispose() {
    _provider.removeListener(_saveHistory);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: Text(widget.title),
        actions: [
          IconButton(onPressed: _clearHistory, icon: const Icon(Icons.history)),
        ],
      ),
      body: LlmChatView(
        welcomeMessage: 'Hello and welcome to the Flutter AI toolkit',
        provider: _provider,
        speechToText: (file) => _convertSpeechToText(file),
        onCancelCallback: _onCancel,
        cancelMessage: 'Request cancelled',
      ),
    );
  }

  Stream<String> _convertSpeechToText(XFile audioFile) async* {
    /// create an instance of an Speech To Text model known for high quality transcription
    final model = FirebaseAI.googleAI().generativeModel(
      model: 'gemini-2.5-flash',
    );

    /// ask the model to translate the audio to text
    const prompt =
        'translate the attached audio to text. provide the result of the'
        'translation as just the raw text with no time or sound markers.';

    /// generate the transcription stream
    final responseStream = model.generateContentStream([
      Content.multi([
        TextPart(prompt),
        InlineDataPart(
          audioFile.mimeType ?? 'audio/mpeg',
          await audioFile.readAsBytes(),
        ),
      ]),
    ]);

    /// yield the text chunks as they arrive
    yield* responseStream.map((chunk) => chunk.text!);
  }

  Future<io.Directory> _getHistoryDir() async {
    if (_historyDir == null) {
      final temp = await pp.getTemporaryDirectory();
      _historyDir = io.Directory(path.join(temp.path, 'chat-history'));
      await _historyDir!.create();
    }
    return _historyDir!;
  }

  Future<io.File> _messageFile(int messageNo) async {
    final fileName = path.join(
      (await _getHistoryDir()).path,
      'message-${messageNo.toString().padLeft(3, '0')}.json',
    );
    return io.File(fileName);
  }

  Future<void> _loadHistory() async {
    /// read the history from disk
    final history = <ChatMessage>[];
    for (var i = 0; ; i++) {
      final file = await _messageFile(i);
      if (!await file.exists()) {
        break;
      }
      log('Loading: ${file.path}');
      final map = jsonDecode(await file.readAsString());
      final message = ChatMessage.fromJson(map);
      history.add(message);
    }

    /// set the history on the controller
    _provider.history = history;
  }

  Future<void> _saveHistory() async {
    /// get the latest history
    final history = _provider.history.toList();

    /// write the new messages
    for (var i = 0; i != history.length; i++) {
      /// skip if the file already exists
      final file = await _messageFile(i);
      if (file.existsSync()) continue;

      /// write the new message to disk
      log('Saving: ${file.path}');
      final map = history[i].toJson();
      final json = JsonEncoder.withIndent('  ').convert(map);
      await file.writeAsString(jsonEncode(json));
    }
  }

  void _clearHistory() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Clear history'),
        actions: [
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Clear'),
          ),
          SizedBox(width: 4),
          OutlinedButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
        ],
      ),
    );

    if (ok != true) return;

    // delete any old messages
    for (var i = 0; ; i++) {
      final file = await _messageFile(i);
      if (!file.existsSync()) break;
      log('Deleting: ${file.path}');
      await file.delete();
    }
    _provider.history = [];
  }
}

abstract class LlmProvider implements Listenable {
  Stream<String> generateStream(
    String prompt, {
    Iterable<Attachment> attachments,
  });

  Stream<String> sendMessageStream(
    String prompt, {
    Iterable<Attachment> attachments,
  });

  Iterable<ChatMessage> get history;

  set history(Iterable<ChatMessage> history);
}
