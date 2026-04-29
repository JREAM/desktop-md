import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import 'package:markdown/markdown.dart' as md;
import 'package:file_selector/file_selector.dart';
import 'dart:io';

void main() {
  runApp(const MarkdownEditorApp());
}

class MarkdownEditorApp extends StatelessWidget {
  const MarkdownEditorApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Markdown Editor',
      theme: ThemeData.dark(useMaterial3: true),
      home: const MarkdownEditorHomePage(),
    );
  }
}

class MarkdownEditorHomePage extends StatefulWidget {
  const MarkdownEditorHomePage({super.key});

  @override
  State<MarkdownEditorHomePage> createState() => _MarkdownEditorHomePageState();
}

class _MarkdownEditorHomePageState extends State<MarkdownEditorHomePage> {
  final TextEditingController _controller = TextEditingController();
  final ScrollController _editorScrollController = ScrollController();
  final ScrollController _previewScrollController = ScrollController();

  String? _currentFilePath;
  bool _isSyncingScroll = false;

  @override
  void initState() {
    super.initState();
    _controller.addListener(() {
      setState(() {});
    });

    _editorScrollController.addListener(() {
      if (_isSyncingScroll) return;
      if (_editorScrollController.hasClients &&
          _previewScrollController.hasClients) {
        final double maxEditorScroll =
            _editorScrollController.position.maxScrollExtent;
        if (maxEditorScroll > 0) {
          final double percentage =
              _editorScrollController.offset / maxEditorScroll;
          final double maxPreviewScroll =
              _previewScrollController.position.maxScrollExtent;
          _isSyncingScroll = true;
          _previewScrollController.jumpTo(percentage * maxPreviewScroll);
          _isSyncingScroll = false;
        }
      }
    });

    _previewScrollController.addListener(() {
      if (_isSyncingScroll) return;
      if (_editorScrollController.hasClients &&
          _previewScrollController.hasClients) {
        final double maxPreviewScroll =
            _previewScrollController.position.maxScrollExtent;
        if (maxPreviewScroll > 0) {
          final double percentage =
              _previewScrollController.offset / maxPreviewScroll;
          final double maxEditorScroll =
              _editorScrollController.position.maxScrollExtent;
          _isSyncingScroll = true;
          _editorScrollController.jumpTo(percentage * maxEditorScroll);
          _isSyncingScroll = false;
        }
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    _editorScrollController.dispose();
    _previewScrollController.dispose();
    super.dispose();
  }

  Future<void> _openFile() async {
    const XTypeGroup typeGroup = XTypeGroup(
      label: 'Markdown',
      extensions: <String>['md', 'markdown'],
    );
    final XFile? file = await openFile(
      acceptedTypeGroups: <XTypeGroup>[typeGroup],
    );
    if (file != null) {
      final String contents = await file.readAsString();
      setState(() {
        _controller.text = contents;
        _currentFilePath = file.path;
      });
    }
  }

  Future<void> _saveFile() async {
    if (_currentFilePath != null) {
      final File file = File(_currentFilePath!);
      await file.writeAsString(_controller.text);
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('File saved')));
      }
    } else {
      await _saveFileAs();
    }
  }

  Future<void> _saveFileAs() async {
    const String fileName = 'new_document.md';
    final FileSaveLocation? result = await getSaveLocation(
      suggestedName: fileName,
    );
    if (result != null) {
      final File file = File(result.path);
      await file.writeAsString(_controller.text);
      setState(() {
        _currentFilePath = result.path;
      });
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('File saved')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return CallbackShortcuts(
      bindings: <ShortcutActivator, VoidCallback>{
        const SingleActivator(LogicalKeyboardKey.keyS, control: true):
            _saveFile,
        const SingleActivator(LogicalKeyboardKey.keyO, control: true):
            _openFile,
      },
      child: Focus(
        autofocus: true,
        child: Scaffold(
          appBar: AppBar(title: const Text('Markdown Editor')),
          body: Column(
            children: [
              PlatformMenuBar(
                menus: <PlatformMenuItem>[
                  PlatformMenu(
                    label: 'File',
                    menus: <PlatformMenuItem>[
                      PlatformMenuItem(
                        label: 'Open',
                        onSelected: _openFile,
                        shortcut: const SingleActivator(
                          LogicalKeyboardKey.keyO,
                          control: true,
                        ),
                      ),
                      PlatformMenuItem(
                        label: 'Save',
                        onSelected: _saveFile,
                        shortcut: const SingleActivator(
                          LogicalKeyboardKey.keyS,
                          control: true,
                        ),
                      ),
                      PlatformMenuItem(
                        label: 'Save As...',
                        onSelected: _saveFileAs,
                      ),
                    ],
                  ),
                ],
              ),
              Expanded(
                child: Row(
                  children: [
                    // Editor Pane
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: TextField(
                          controller: _controller,
                          scrollController: _editorScrollController,
                          maxLines: null,
                          expands: true,
                          decoration: const InputDecoration(
                            hintText: "Enter Markdown here...",
                            border: InputBorder.none,
                          ),
                          style: const TextStyle(fontFamily: 'monospace'),
                        ),
                      ),
                    ),
                    const VerticalDivider(width: 1),
                    // Preview Pane
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: Markdown(
                          controller: _previewScrollController,
                          data: _controller.text,
                          selectable: true,
                          extensionSet: md.ExtensionSet.gitHubFlavored,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
