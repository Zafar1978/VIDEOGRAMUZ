import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:video_player/video_player.dart';

void main() {
  runApp(const VideogramuzApp());
}

class VideogramuzApp extends StatelessWidget {
  const VideogramuzApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'VIDEOGRAMUZ',
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: Colors.black,
      ),
      home: const MainScreen(),
    );
  }
}

class FeedItem {
  final bool isAd;
  final File? videoFile;
  int likes;
  bool isLiked;

  FeedItem({
    this.isAd = false,
    this.videoFile,
    this.likes = 0,
    this.isLiked = false,
  });
}

class MainScreen extends StatefulWidget {
  const MainScreen({Key? key}) : super(key: key);

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  final ImagePicker _picker = ImagePicker();
  final PageController _pageController = PageController();

  bool _isUzbek = true;
  bool _isAdmin = false;
  final int _totalUsers = 142;
  final List<FeedItem> _rawVideos = [];

  List<FeedItem> get _feedItems {
    final List<FeedItem> list = [];
    for (int i = 0; i < _rawVideos.length; i++) {
      list.add(_rawVideos[i]);
      if ((i + 1) % 2 == 0) {
        list.add(FeedItem(isAd: true));
      }
    }
    return list;
  }

  String _t(String uz, String en) => _isUzbek ? uz : en;

  Future<void> _pickAndUploadVideo() async {
    try {
      final XFile? picked = await _picker.pickVideo(
        source: ImageSource.gallery,
        maxDuration: const Duration(seconds: 60),
      );
      if (picked == null) return;

      final File file = File(picked.path);
      final int bytes = await file.length();

      if (bytes > 25 * 1024 * 1024) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: Colors.redAccent,
            content: Text(_t('Фақат 25 МБ гача кичкина видео юкланг!', 'Max 25 MB small videos only!')),
          ),
        );
        return;
      }

      setState(() {
        _rawVideos.insert(0, FeedItem(videoFile: file, likes: 1, isLiked: true));
      });

      if (_pageController.hasClients) {
        _pageController.jumpToPage(0);
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: Colors.redAccent,
          content: Text(_t('Галереяга рухсат берилмаган', 'Gallery permission denied')),
        ),
      );
    }
  }

  void _showAdminDialog() {
    if (_isAdmin) {
      setState(() => _isAdmin = false);
      return;
    }
    final TextEditingController ctrl = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.grey[900],
        title: Text(_t('Админ кириш', 'Admin')),
        content: TextField(
          controller: ctrl,
          keyboardType: TextInputType.number,
          obscureText: true,
          decoration: const InputDecoration(hintText: '1978'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(_t('Бекор', 'Cancel')),
          ),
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
    final items = _feedItems;
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: GestureDetector(
          onLongPress: _showAdminDialog,
          child: Row(
            children: [
              const Text('VIDEOGRAMUZ', style: TextStyle(fontWeight: FontWeight.bold)),
              if (_isAdmin) ...[
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(color: Colors.green, borderRadius: BorderRadius.circular(10)),
                  child: Text('$_totalUsers', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                ),
              ],
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => setState(() => _isUzbek = !_isUzbek),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.black54,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.white54),
              ),
              child: Text(_isUzbek ? 'UZ' : 'EN', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
            ),
          ),
        ],
      ),
      body: items.isEmpty
          ? Center(
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.orangeAccent,
                  foregroundColor: Colors.black,
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
                ),
                onPressed: _pickAndUploadVideo,
                icon: const Icon(Icons.add_circle_outline),
                label: Text(
                  _t('Биринчи видеони юклаш', 'Upload first video'),
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                ),
              ),
            )
          : PageView.builder(
              controller: _pageController,
              scrollDirection: Axis.vertical,
              itemCount: items.length,
              itemBuilder: (context, index) {
                final item = items[index];
                if (item.isAd) {
                  return Container(
                    color: const Color(0xFF1A1A2E),
                    child: Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.campaign, size: 70, color: Colors.amber),
                          const SizedBox(height: 16),
                          Text(
                            _t('РЕКЛАМА БЛОКИ', 'ADVERTISEMENT'),
                            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.amber),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            _t('Кейинги видео учун тепага суринг ↑', 'Swipe up for next video ↑'),
                            style: const TextStyle(color: Colors.white70),
                          ),
                        ],
                      ),
                    ),
                  );
                }
                return VideoItemWidget(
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
        height: 58,
        color: Colors.black,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            IconButton(
              icon: const Icon(Icons.home_filled, color: Colors.white, size: 28),
              onPressed: () {
                if (_pageController.hasClients) _pageController.jumpToPage(0);
              },
            ),
            IconButton(
              icon: const Icon(Icons.add_box_rounded, color: Colors.orangeAccent, size: 34),
              onPressed: _pickAndUploadVideo,
            ),
            IconButton(
              icon: Icon(
                _isAdmin ? Icons.admin_panel_settings : Icons.person,
                color: _isAdmin ? Colors.greenAccent : Colors.white,
                size: 28,
              ),
              onPressed: _showAdminDialog,
            ),
          ],
        ),
      ),
    );
  }
}

class VideoItemWidget extends StatefulWidget {
  final FeedItem item;
  final VoidCallback onLike;

  const VideoItemWidget({Key? key, required this.item, required this.onLike}) : super(key: key);

  @override
  State<VideoItemWidget> createState() => _VideoItemWidgetState();
}

class _VideoItemWidgetState extends State<VideoItemWidget> {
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
          Container(color: Colors.black),
          if (_ready)
            Center(
              child: AspectRatio(
                aspectRatio: _ctrl.value.aspectRatio,
                child: VideoPlayer(_ctrl),
              ),
            )
          else
            const Center(child: CircularProgressIndicator(color: Colors.white)),
          if (_ready && !_ctrl.value.isPlaying)
