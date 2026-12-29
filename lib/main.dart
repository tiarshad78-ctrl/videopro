import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:video_player/video_player.dart';

void main() => runApp(const VideoProApp());

class VideoProApp extends StatelessWidget {
  const VideoProApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'VideoPro',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          useMaterial3: true,
          colorScheme: ColorScheme.fromSeed(
              seedColor: const Color(0xFF7C3AED), brightness: Brightness.dark),
        ),
        home: const HomeScreen(),
      );
}

Future<void> openEditor(BuildContext context) async {
  final file = await ImagePicker().pickVideo(source: ImageSource.gallery);
  if (file == null || !context.mounted) return;
  Navigator.push(context,
      MaterialPageRoute(builder: (_) => EditorScreen(path: file.path)));
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(child: _tab == 0 ? const HomePage() : const TemplatesPage()),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: (i) => setState(() => _tab = i),
        destinations: const [
          NavigationDestination(
              icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home), label: 'Home'),
          NavigationDestination(
              icon: Icon(Icons.grid_view_outlined),
              selectedIcon: Icon(Icons.grid_view),
              label: 'Templates'),
        ],
      ),
    );
  }
}

class HomePage extends StatelessWidget {
  const HomePage({super.key});
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('VideoPro',
              style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
          const Text('Edit • Create • Inspire',
              style: TextStyle(color: Colors.white60)),
          const SizedBox(height: 30),
          SizedBox(
            width: double.infinity,
            height: 60,
            child: FilledButton.icon(
              onPressed: () => openEditor(context),
              icon: const Icon(Icons.content_cut),
              label: const Text('New Project', style: TextStyle(fontSize: 18)),
            ),
          ),
        ],
      ),
    );
  }
}

class TemplatesPage extends StatelessWidget {
  const TemplatesPage({super.key});

  static const _items = [
    ('Good Vibes', [Color(0xFF1E3A8A), Color(0xFFF97316)]),
    ('Love Forever', [Color(0xFFDB2777), Color(0xFF7C3AED)]),
    ('Dream Big', [Color(0xFF1E1B4B), Color(0xFFF59E0B)]),
    ('Happy Day', [Color(0xFFFDE68A), Color(0xFFF472B6)]),
    ('Nature Life', [Color(0xFF065F46), Color(0xFF86EFAC)]),
    ('Happy Birthday', [Color(0xFF7C2D12), Color(0xFFFBBF24)]),
  ];

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          const Text('Templates',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          Expanded(
            child: GridView.count(
              crossAxisCount: 2,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              children: [
                for (final (title, colors) in _items)
                  InkWell(
                    borderRadius: BorderRadius.circular(16),
                    onTap: () => openEditor(context),
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(16),
                        gradient: LinearGradient(
                          colors: colors,
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                      ),
                      child: Align(
                        alignment: Alignment.bottomLeft,
                        child: Text(title,
                            style: const TextStyle(
                                fontWeight: FontWeight.bold, fontSize: 16)),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class EditorScreen extends StatefulWidget {
  final String path;
  const EditorScreen({super.key, required this.path});
  @override
  State<EditorScreen> createState() => _EditorScreenState();
}

class _EditorScreenState extends State<EditorScreen> {
  late final VideoPlayerController _controller;
  int _preset = 0;
  double _strength = 1.0;

  static const List<double> _identity = [
    1, 0, 0, 0, 0,
    0, 1, 0, 0, 0,
    0, 0, 1, 0, 0,
    0, 0, 0, 1, 0,
  ];

  static const _presets = <(String, List<double>)>[
    ('Normal', _identity),
    ('Warm', [1.1, 0, 0, 0, 10, 0, 1, 0, 0, 4, 0, 0, 0.85, 0, -10, 0, 0, 0, 1, 0]),
    ('Cool', [0.9, 0, 0, 0, -5, 0, 1, 0, 0, 0, 0, 0, 1.15, 0, 10, 0, 0, 0, 1, 0]),
    ('Vintage', [0.9, 0.3, 0.1, 0, 10, 0.2, 0.8, 0.1, 0, 5, 0.1, 0.2, 0.6, 0, 0, 0, 0, 0, 1, 0]),
  ];

  @override
  void initState() {
    super.initState();
    _controller = VideoPlayerController.file(File(widget.path))
      ..initialize().then((_) {
        _controller.setLooping(true);
        _controller.play();
        setState(() {});
      });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  List<double> _matrix() {
    final target = _presets[_preset].$2;
    return List.generate(
        20, (i) => _identity[i] + (target[i] - _identity[i]) * _strength);
  }

  void _togglePlay() {
    if (_controller.value.isPlaying) {
      _controller.pause();
    } else {
      _controller.play();
    }
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final ready = _controller.value.isInitialized;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Editor'),
        actions: [
          IconButton(
            icon: const Icon(Icons.ios_share),
            tooltip: 'Export',
            onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Export is not built yet'))),
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: Center(
              child: ready
                  ? GestureDetector(
                      onTap: _togglePlay,
                      child: AspectRatio(
                        aspectRatio: _controller.value.aspectRatio,
                        child: ColorFiltered(
                          colorFilter: ColorFilter.matrix(_matrix()),
                          child: VideoPlayer(_controller),
                        ),
                      ),
                    )
                  : const CircularProgressIndicator(),
            ),
          ),
          VideoProgressIndicator(_controller,
              allowScrubbing: true,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8)),
          IconButton(
            iconSize: 48,
            icon: Icon(_controller.value.isPlaying
                ? Icons.pause_circle
                : Icons.play_circle),
            onPressed: _togglePlay,
          ),
          Wrap(
            spacing: 8,
            alignment: WrapAlignment.center,
            children: [
              for (var i = 0; i < _presets.length; i++)
                ChoiceChip(
                  label: Text(_presets[i].$1),
                  selected: _preset == i,
                  onSelected: (_) => setState(() => _preset = i),
                ),
            ],
          ),
          const SizedBox(height: 8),
          const Text('Intensity'),
          Slider(
            value: _strength,
            onChanged: (v) => setState(() => _strength = v),
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}
