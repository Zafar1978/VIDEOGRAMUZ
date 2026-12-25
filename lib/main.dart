import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:video_player/video_player.dart';

void main() => runApp(const VideogramuzApp());

class VideogramuzApp extends StatelessWidget {
  const VideogramuzApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'VIDEOGRAMUZ',
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark().copyWith(scaffoldBackgroundColor: Colors.black),
      home: const MainScreen(),
    );
  }
}

class FeedItem {
  final bool isAd;
  final File? videoFile;
  int likes;
  bool isLiked;
  FeedItem({this.isAd = false, this.videoFile, this.likes = 0, this.isLiked = false});
}

class MainScreen extends StatefulWidget {
  const MainScreen({Key? key}) : super(key: key);

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  final _picker = ImagePicker();
  final _pageCtrl = PageController();
  bool _isUz = true;
  bool _isAdmin = false;
  final List<FeedItem> _videos = [];

  List<FeedItem> get _items {
    final List<FeedItem> list = [];
    for (int i = 0; i < _videos.length; i++) {
      list.add(_videos[i]);
      if ((i + 1) % 2 == 0) list.add(FeedItem(isAd: true));
    }
    return list;
  }

  String _t(String uz, String en) => _isUz ? uz : en;

  Future<void> _upload() async {
    try {
      final XFile? picked = await _picker.pickVideo(
        source: ImageSource.gallery,
        maxDuration: const Duration(seconds: 60),
      );
      if (picked == null) return;
      final file = File(picked.path);
      if (await file.length() > 25 * 1024 * 1024) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(_t('Фақат 25 МБ гача!', 'Max 25 MB!'))),
        );
        return;
      }
      setState(() => _videos.insert(0, FeedItem(videoFile: file, likes: 1, isLiked: true)));
      if (_pageCtrl.hasClients) _pageCtrl.jumpToPage(0);
    } catch (_) {}
  }

  void _admin() {
    if (_isAdmin) {
      setState(() => _isAdmin = false);
      return;
    }
    final ctrl = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(_t('Админ', 'Admin')),
        content: TextField(controller: ctrl, keyboardType: TextInputType.number, obscureText: true),
        actions: [
          ElevatedButton(
            onPressed: () {
              if (ctrl.text.trim() == '1978') {
                setState(() => _isAdmin = true);
                Navigator.pop(ctx);
              }
            },
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final items = _items;
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: GestureDetector(
          onLongPress: _admin,
          child: Row(
            children: [
              const Text('VIDEOGRAMUZ', style: TextStyle(fontWeight: FontWeight.bold)),
              if (_isAdmin) ...[
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(color: Colors.green, borderRadius: BorderRadius.circular(10)),
                  child: const Text('142', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                ),
              ],
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => setState(() => _isUz = !_isUz),
            child: Text(_isUz ? 'UZ' : 'EN', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
      body: items.isEmpty
          ? Center(
              child: ElevatedButton.icon(
                onPressed: _upload,
                icon: const Icon(Icons.add),
                label: Text(_t('Видео юклаш', 'Upload video')),
              ),
            )
          : PageView.builder(
              controller: _pageCtrl,
              scrollDirection: Axis.vertical,
              itemCount: items.length,
              itemBuilder: (context, index) {
                final item = items[index];
                if (item.isAd) {
                  return Center(
                    child: Text(
                      _t('РЕКЛАМА', 'AD'),
                      style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.amber),
                    ),
                  );
                }
                return VideoCard(
                  key: ObjectKey(item),
                  item: item,
                  onLike: () => setState(() {
                    item.isLiked = !item.isLiked;
                    item.likes += item.isLiked ? 1 : -1;
                  }),
                );
              },
            ),
      bottomNavigationBar: Container(
        height: 56,
        color: Colors.black,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            IconButton(
              icon: const Icon(Icons.home, color: Colors.white),
              onPressed: () => _pageCtrl.hasClients ? _pageCtrl.jumpToPage(0) : null,
            ),
            IconButton(
              icon: const Icon(Icons.add_box, color: Colors.orangeAccent, size: 32),
              onPressed: _upload,
            ),
            IconButton(
              icon: Icon(Icons.person, color: _isAdmin ? Colors.green : Colors.white),
              onPressed: _admin,
            ),
          ],
        ),
      ),
    );
  }
}

class VideoCard extends StatefulWidget {
  final FeedItem item;
  final VoidCallback onLike;
  const VideoCard({Key? key, required this.item, required this.onLike}) : super(key: key);

  @override
  State<VideoCard> createState() => _VideoCardState();
}

class _VideoCardState extends State<VideoCard> {
  late VideoPlayerController _ctrl;
  bool _ready = false;

  @override
  void initState() {
    super.initState();
    _ctrl = VideoPlayerController.file(widget.item.videoFile!)
      ..initialize().then((_) {
        if (!mounted) return;
        setState(() => _ready = true);
        _ctrl.setLooping(true);
        _ctrl.play();
      });
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => setState(() => _ctrl.value.isPlaying ? _ctrl.pause() : _ctrl.play()),
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (_ready)
            Center(child: AspectRatio(aspectRatio: _ctrl.value.aspectRatio, child: VideoPlayer(_ctrl)))
          else
            const Center(child: CircularProgressIndicator()),
          Positioned(
            right: 16,
            bottom: 30,
            child: Column(
              children: [
                IconButton(
                  iconSize: 32,
                  icon: Icon(widget.item.isLiked ? Icons.favorite : Icons.favorite_border, color: widget.item.isLiked ? Colors.red : Colors.white),
                  onPressed: widget.onLike,
                ),
                Text('${widget.item.likes}'),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
