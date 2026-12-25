import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:video_player/video_player.dart';

void main() => runApp(const VideogramuzApp());

class VideogramuzApp extends StatelessWidget {
  const VideogramuzApp({super.key});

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
  final String? networkUrl;
  int likes;
  bool isLiked;

  FeedItem({
    this.isAd = false,
    this.videoFile,
    this.networkUrl,
    this.likes = 0,
    this.isLiked = false,
  });
}

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  final ImagePicker _picker = ImagePicker();
  final PageController _pageController = PageController();

  bool _isUzbek = true;
  bool _isAdmin = false;
  int _totalUsers = 142; // Админ режимида кўринадиган фойдаланувчилар сони
  final String _adminPin = '1978'; // Сизнинг махфий паролингиз

  // Бошланғич намунавий видеолар (илова бўш турмаслиги учун)
  final List<FeedItem> _rawVideos = [
    FeedItem(
      networkUrl: 'https://github.io',
      likes: 24,
    ),
    FeedItem(
      networkUrl: 'https://github.io',
      likes: 58,
    ),
  ];

  // Ҳар 2 та видеодан кейин 1 та реклама қўшиб лента тузиш
  List<FeedItem> get _feedItems {
    List<FeedItem> list = [];
    for (int i = 0; i < _rawVideos.length; i++) {
      list.add(_rawVideos[i]);
      if ((i + 1) % 2 == 0) {
        list.add(FeedItem(isAd: true));
      }
    }
    return list;
  }

  String _t(String uz, String en) => _isUzbek ? uz : en;

  // Номсиз ва тезкор кичкина видео юклаш
  Future<void> _pickAndUploadVideo() async {
    try {
      final XFile? picked = await _picker.pickVideo(
        source: ImageSource.gallery,
        maxDuration: const Duration(seconds: 60),
      );

      if (picked == null) return;

      final File file = File(picked.path);
      final int bytes = await file.length();
      final double sizeInMb = bytes / (1024 * 1024);

      // Фақат кичкина видеоларга рухсат (25 МБ гача)
      if (sizeInMb > 25.0) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: Colors.redAccent,
            content: Text(
              _t(
                'Видео ҳажми жуда катта (${sizeInMb.toStringAsFixed(1)} МБ). Фақат 25 МБ гача кичкина видео юкланг!',
                'Video is too large (${sizeInMb.toStringAsFixed(1)} MB). Please upload small videos under 25 MB!',
              ),
            ),
          ),
        );
        return;
      }

      // Ном сўрамасдан тўғридан-тўғри лента бошига қўшиш
      setState(() {
        _rawVideos.insert(
          0,
          FeedItem(
            videoFile: file,
            likes: 1,
            isLiked: true,
          ),
        );
      });

      if (_pageController.hasClients) {
        _pageController.jumpToPage(0);
      }

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: Colors.green,
          content: Text(
            _t('Видео муваффақиятли юкланди!', 'Video uploaded successfully!'),
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: Colors.redAccent,
          content: Text(
            _t('Хатолик: Галереяга рухсат берилмаган', 'Error: Gallery permission denied'),
          ),
        ),
      );
    }
  }

  // Фақат сиз учун яширин Админ ойнаси
  void _showAdminLoginDialog() {
    if (_isAdmin) {
      setState(() => _isAdmin = false);
      return;
    }
    final TextEditingController pinController = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.grey[900],
        title: Text(_t('Админ кириш', 'Admin Access')),
        content: TextField(
          controller: pinController,
          keyboardType: TextInputType.number,
          obscureText: true,
          decoration: InputDecoration(
            hintText: _t('Паролни киритинг', 'Enter PIN'),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(_t('Бекор қилиш', 'Cancel')),
          ),
          ElevatedButton(
            onPressed: () {
              if (pinController.text.trim() == _adminPin) {
                setState(() => _isAdmin = true);
                Navigator.pop(ctx);
              }
            },
            child: Text(_t('Кириш', 'Unlock')),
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
          onLongPress: _showAdminLoginDialog,
          child: Row(
            children: [
              const Text(
                'VIDEOGRAMUZ',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.2,
                  shadows: [Shadow(blurRadius: 8, color: Colors.black)],
                ),
              ),
              if (_isAdmin) ...[
                const SizedBox(width: 10),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: Colors.green.withOpacity(0.85),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.people, size: 14, color: Colors.white),
                      const SizedBox(width: 4),
                      Text(
                        '$_totalUsers',
                        style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
        actions: [
          // Тилни алмаштириш тугмаси (UZ / EN)
          TextButton(
            onPressed: () => setState(() => _isUzbek = !_isUzbek),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.black54,
                borderRadius: BorderRadius.circular(15),
                border: Border.all(color: Colors.white54),
              ),
              child: Text(
                _isUzbek ? 'UZ' : 'EN',
                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
              ),
            ),
          ),
        ],
      ),
      body: PageView.builder(
        controller: _pageController,
        scrollDirection: Axis.vertical,
        itemCount: items.length,
        itemBuilder: (context, index) {
          final item = items[index];
          if (item.isAd) {
            return AdCardWidget(isUzbek: _isUzbek);
          }
          return ReelsVideoPlayer(
            item: item,
            isUzbek: _isUzbek,
            onLikeToggle: () {
              setState(() {
                item.isLiked = !item.isLiked;
                item.likes += item.isLiked ? 1 : -1;
              });
            },
          );
        },
      ),
      // Пастки Инстаграм услубидаги юклаш панели
      bottomNavigationBar: Container(
        height: 60,
        color: Colors.black,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            IconButton(
              icon: const Icon(Icons.home_filled, color: Colors.white, size: 28),
              onPressed: () {
                if (_pageController.hasClients) {
                  _pageController.animateToPage(
                    0,
                    duration: const Duration(milliseconds: 300),
                    curve: Curves.easeOut,
                  );
                }
              },
            ),
            // Номсиз тезкор видео юклаш тугмаси (+)
            GestureDetector(
              onTap: _pickAndUploadVideo,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 6),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Colors.purpleAccent, Colors.orangeAccent],
                  ),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.add, color: Colors.white, size: 28),
              ),
            ),
            IconButton(
              icon: Icon(
                _isAdmin ? Icons.admin_panel_settings : Icons.person_outline,
                color: _isAdmin ? Colors.greenAccent : Colors.white,
                size: 28,
              ),
              onPressed: _showAdminLoginDialog,
            ),
          ],
        ),
      ),
    );
  }
}

class ReelsVideoPlayer extends StatefulWidget {
  final FeedItem item;
  final bool isUzbek;
  final VoidCallback onLikeToggle;

  const ReelsVideoPlayer({
    super.key,
    required this.item,
    required this.isUzbek,
    required this.onLikeToggle,
  });

  @override
  State<ReelsVideoPlayer> createState() => _ReelsVideoPlayerState();
}



