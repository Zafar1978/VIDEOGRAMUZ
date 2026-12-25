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
      theme: ThemeData.dark().copyWith(scaffoldBackgroundColor: Colors.black),
      home: const MainScreen(),
    );
  }
}

class VideoPost {
  final String author;
  final String desc;
  final String path;
  int likes;
  bool isLiked;
  final List<String> comments;
  VideoPost({required this.author, required this.desc, required this.path, this.likes = 0, this.isLiked = false, List<String>? comments}) : comments = comments ?? [];
}

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});
  @override
  State<MainScreen> createState() => MainScreenState();
}

class MainScreenState extends State<MainScreen> {
  bool isUzbek = true;
  int currentIndex = 0;
  String? userEmail;
  final List<String> members = [];
  final emailCtrl = TextEditingController();
  final passCtrl = TextEditingController();
  final titleCtrl = TextEditingController();
  final commentCtrl = TextEditingController();
  final picker = ImagePicker();
  final List<VideoPost> videos = [];

  List<dynamic> get feedItems {
    final list = <dynamic>[];
    for (int i = 0; i < videos.length; i++) {
      list.add(videos[i]);
      if ((i + 1) % 2 == 0) list.add('AD');
    }
    return list;
  }

  void signUp() {
    final email = emailCtrl.text.trim();
    final pass = passCtrl.text.trim();
    if (!email.contains('@') || pass.length < 6) return;
    setState(() {
      userEmail = email;
      if (!members.contains(email)) members.add(email);
    });
  }

  Future<void> pickVideo() async {
    final picked = await picker.pickVideo(source: ImageSource.gallery);
    if (picked == null || !mounted) return;
    titleCtrl.clear();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(isUzbek ? 'Video tavsifi' : 'Caption'),
        content: TextField(controller: titleCtrl),
        actions: [
          ElevatedButton(
            onPressed: () {
              setState(() {
                videos.insert(0, VideoPost(author: userEmail ?? '@mehmon_uz', desc: titleCtrl.text.trim().isEmpty ? 'Video' : titleCtrl.text.trim(), path: picked.path, likes: 1));
                currentIndex = 0;
              });
              Navigator.pop(ctx);
            },
            child: Text(isUzbek ? 'Joylashtirish' : 'Post'),
          ),
        ],
      ),
    );
  }

  void openComments(VideoPost post) {
    commentCtrl.clear();
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.grey.shade900,
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Expanded(child: ListView(children: post.comments.map((c) => ListTile(title: Text(c))).toList())),
            Row(children: [
              Expanded(child: TextField(controller: commentCtrl)),
              IconButton(
                icon: const Icon(Icons.send, color: Colors.redAccent),
                onPressed: () {
                  if (commentCtrl.text.trim().isNotEmpty) {
                    setState(() => post.comments.add(commentCtrl.text.trim()));
                    Navigator.pop(ctx);
                  }
                },
              ),
            ]),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final items = feedItems;
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.black,
        title: const Text('VIDEOGRAMUZ', style: TextStyle(fontWeight: FontWeight.bold)),
        actions: [
          IconButton(icon: const Icon(Icons.video_call, color: Colors.redAccent, size: 30), onPressed: pickVideo),
          TextButton(onPressed: () => setState(() => isUzbek = !isUzbek), child: Text(isUzbek ? 'UZ' : 'EN', style: const TextStyle(color: Colors.white))),
        ],
      ),
      body: currentIndex == 0
          ? (items.isEmpty
              ? Center(child: ElevatedButton.icon(style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent), onPressed: pickVideo, icon: const Icon(Icons.video_call, color: Colors.white), label: Text(isUzbek ? 'Galereyadan video yuklash' : 'Upload video', style: const TextStyle(color: Colors.white))))
              : PageView.builder(
                  scrollDirection: Axis.vertical,
                  itemCount: items.length,
                  itemBuilder: (context, i) {
                    if (items[i] == 'AD') return Container(color: Colors.grey.shade900, child: Center(child: Text(isUzbek ? 'REKLAMA' : 'AD', style: const TextStyle(color: Colors.amber, fontSize: 22))));
                    final VideoPost post = items[i];
                    return Stack(children: [
                      LocalVideoPlayer(filePath: post.path),
                      const Positioned(right: 16, top: 16, child: Text('VIDEOGRAMUZ', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white70))),
                      Positioned(
                        right: 16,
                        bottom: 40,
                        child: Column(children: [
                          IconButton(icon: Icon(Icons.favorite, color: post.isLiked ? Colors.redAccent : Colors.white, size: 34), onPressed: () => setState(() { post.isLiked = !post.isLiked; post.likes += post.isLiked ? 1 : -1; })),
                          Text('${post.likes}'),
                          IconButton(icon: const Icon(Icons.comment, color: Colors.white, size: 32), onPressed: () => openComments(post)),
                          Text('${post.comments.length}'),
                        ]),
                      ),
                      Positioned(left: 16, bottom: 24, child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(post.author, style: const TextStyle(fontWeight: FontWeight.bold)), Text(post.desc)])),
                    ]);
                  },
                ))
          : Padding(
              padding: const EdgeInsets.all(20),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('${isUzbek ? 'Jami azolar' : 'Members'}: ${members.length}', style: const TextStyle(fontSize: 20, color: Colors.greenAccent)),
                if (userEmail == null) ...[
                  TextField(controller: emailCtrl, decoration: const InputDecoration(labelText: 'Email')),
                  TextField(controller: passCtrl, decoration: const InputDecoration(labelText: 'Parol (6+ belgi)')),
                  const SizedBox(height: 12),
                  ElevatedButton(onPressed: signUp, child: Text(isUzbek ? 'Azo bolish' : 'Sign Up')),
                ] else
                  Text('Azo boldingiz: $userEmail', style: const TextStyle(color: Colors.greenAccent)),
              ]),
            ),
      bottomNavigationBar: BottomNavigationBar(
        backgroundColor: Colors.black,
        selectedItemColor: Colors.redAccent,
        currentIndex: currentIndex,
        onTap: (idx) => setState(() => currentIndex = idx),
        items: [
          BottomNavigationBarItem(icon: const Icon(Icons.video_library), label: isUzbek ? 'Lenta' : 'Feed'),
          BottomNavigationBarItem(icon: const Icon(Icons.person), label: isUzbek ? 'Azolik' : 'Account'),
        ],
      ),
    );
  }
}

class LocalVideoPlayer extends StatefulWidget {
  final String filePath;
  const LocalVideoPlayer({super.key, required this.filePath});
  @override
  State<LocalVideoPlayer> createState() => LocalVideoPlayerState();
}

class LocalVideoPlayerState extends State<LocalVideoPlayer> {
  late VideoPlayerController controller;
  @override
  void initState() {
    super.initState();
    controller = VideoPlayerController.file(File(widget.filePath))..initialize().then((val) { if (mounted) { setState(() {}); controller.setLooping(true); controller.play(); } });
  }
  @override
  void dispose() { controller.dispose(); super.dispose(); }
  @override
  Widget build(BuildContext context) {
    if (!controller.value.isInitialized) return const Center(child: CircularProgressIndicator());
    return GestureDetector(onTap: () => setState(() => controller.value.isPlaying ? controller.pause() : controller.play()), child: Center(child: AspectRatio(aspectRatio: controller.value.aspectRatio, child: VideoPlayer(controller))));
  }
}
/// END



