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
  final String source;
  final bool isLocal;
  int likes;
  bool isLiked;
  final List<String> comments;

  VideoPost({
    required this.author,
    required this.desc,
    required this.source,
    this.isLocal = false,
    this.likes = 0,
    this.isLiked = false,
    List<String>? comments,
  }) : comments = comments ?? [];
}

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});
  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  bool isUzbek = true;
  int currentIndex = 0;
  String? userEmail;
  final List<String> members = [];
  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  final _titleCtrl = TextEditingController();
  final _commentCtrl = TextEditingController();
  final ImagePicker _picker = ImagePicker();

  final List<VideoPost> videos = [
    VideoPost(
      author: '@ali_uz',
      desc: 'Tabiat manzarasi #uzbekistan',
      source: 'https://github.io',
      likes: 124,
      comments: ['Ajoyib video!', 'Juda chiroyli'],
    ),
    VideoPost(
      author: '@madina_vlog',
      desc: 'Qiziqarli lavha #videogramuz',
      source: 'https://github.io',
      likes: 89,
      comments: ['Gap yoq!'],
    ),
  ];

  List<dynamic> get feedItems {
    final List<dynamic> list = [];
    for (int i = 0; i < videos.length; i++) {
      list.add(videos[i]);
      if ((i + 1) % 2 == 0) list.add('AD');
    }
    return list;
  }

  void _signUp() {
    final email = _emailCtrl.text.trim();
    final pass = _passCtrl.text.trim();
    if (!email.contains('@') || pass.length < 6) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(isUzbek ? 'Togri email va 6+ belgili parol kiriting!' : 'Valid email & 6+ char password!')),
      );
      return;
    }
    setState(() {
      userEmail = email;
      if (!members.contains(email)) members.add(email);
    });
  }

  Future<void> _pickAndUploadVideo() async {
    final XFile? picked = await _picker.pickVideo(source: ImageSource.gallery);
    if (picked == null) return;
    _titleCtrl.clear();
    if (!mounted) return;
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(isUzbek ? 'Video tavsifi' : 'Video description'),
        content: TextField(
          controller: _titleCtrl,
          decoration: InputDecoration(hintText: isUzbek ? 'Video haqida yozing...' : 'Write caption...'),
        ),
        actions: [
          ElevatedButton(
            onPressed: () {
              setState(() {
                videos.insert(
                  0,
                  VideoPost(
                    author: userEmail ?? '@mehmon_uz',
                    desc: _titleCtrl.text.trim().isEmpty ? 'Yangi video' : _titleCtrl.text.trim(),
                    source: picked.path,
                    isLocal: true,
                    likes: 1,
                  ),
                );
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

  void _openComments(VideoPost post) {
    _commentCtrl.clear();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.grey.shade900,
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom, left: 16, right: 16, top: 16),
        child: SizedBox(
          height: 320,
          child: Column(
            children: [
              Text(isUzbek ? 'Izohlar (${post.comments.length})' : 'Comments (${post.comments.length})', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              const Divider(),
              Expanded(
                child: ListView.builder(
                  itemCount: post.comments.length,
                  itemBuilder: (_, idx) => ListTile(
                    leading: const Icon(Icons.person, size: 20),
                    title: Text(post.comments[idx]),
                  ),
                ),
              ),
              Row(
                children: [
                  Expanded(child: TextField(controller: _commentCtrl, decoration: InputDecoration(hintText: isUzbek ? 'Izoh yozing...' : 'Add comment...'))),
                  IconButton(
                    icon: const Icon(Icons.send, color: Colors.redAccent),
                    onPressed: () {
                      if (_commentCtrl.text.trim().isNotEmpty) {
                        setState(() => post.comments.add(_commentCtrl.text.trim()));
                        Navigator.pop(ctx);
                      }
                    },
                  ),
                ],
              ),
            ],
          ),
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
          IconButton(icon: const Icon(Icons.video_call, color: Colors.redAccent, size: 28), onPressed: _pickAndUploadVideo),
          TextButton(
            onPressed: () => setState(() => isUzbek = !isUzbek),
            child: Text(isUzbek ? 'UZ' : 'EN', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
      body: currentIndex == 0
          ? PageView.builder(
              scrollDirection: Axis.vertical,
              itemCount: items.length,
              itemBuilder: (context, i) {
                final item = items[i];
                if (item == 'AD') {
                  return Container(
                    color: Colors.grey.shade900,
                    child: Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.monetization_on, size: 60, color: Colors.amber),
                          const SizedBox(height: 12),
                          Text(isUzbek ? 'REKLAMA (2 ta videodan keyin)' : 'ADVERTISEMENT', style: const TextStyle(color: Colors.amber, fontSize: 18, fontWeight: FontWeight.bold)),
                        ],
                      ),
                    ),
                  );
                }
                final VideoPost post = item;
                return Stack(
                  children: [
                    VideoPlayerItem(source: post.source, isLocal: post.isLocal),
                    const Positioned(
                      right: 16,
                      top: 16,
                      child: Text('VIDEOGRAMUZ', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white70, backgroundColor: Colors.black45)),
                    ),
                    Positioned(
                      right: 16,
                      bottom: 40,
                      child: Column(
                        children: [
                          IconButton(
                            icon: Icon(Icons.favorite, color: post.isLiked ? Colors.redAccent : Colors.white, size: 34),
                            onPressed: () => setState(() {
                              post.isLiked = !post.isLiked;
                              post.likes += post.isLiked ? 1 : -1;
                            }),
                          ),
                          Text('${post.likes}'),
                          const SizedBox(height: 16),
                          IconButton(
                            icon: const Icon(Icons.comment, color: Colors.white, size: 32),
                            onPressed: () => _openComments(post),
                          ),
                          Text('${post.comments.length}'),
                        ],
                      ),
                    ),
                    Positioned(
                      left: 16,
                      bottom: 24,
                      right: 80,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(post.author, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 17)),
                          const SizedBox(height: 4),
                          Text(post.desc, style: const TextStyle(fontSize: 14)),
                        ],
                      ),
                    ),
                  ],
                );
              },
            )
          : Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('${isUzbek ? 'Jami azolar' : 'Total Members'}: ${members.length}', style: const TextStyle(fontSize: 20, color: Colors.greenAccent)),
                  const SizedBox(height: 16),
                  if (userEmail == null) ...[
                    TextField(controller: _emailCtrl, decoration: const InputDecoration(labelText: 'Email')),




