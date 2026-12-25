import 'package:flutter/material.dart';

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

  final List<Map<String, String>> videos = [
    {'author': '@ali_uz', 'desc': 'Toshkent kechasi', 'likes': '1.2K'},
    {'author': '@madina_vlog', 'desc': 'Yangi retsept', 'likes': '845'},
    {'author': '@sardor_tech', 'desc': 'Telefon layfhak', 'likes': '3.4K'},
    {'author': '@travel_uz', 'desc': 'Samarqand manzaralari', 'likes': '5.1K'},
  ];

  List<Map<String, String>> get feedItems {
    final List<Map<String, String>> list = [];
    for (int i = 0; i < videos.length; i++) {
      list.add({'type': 'video', ...videos[i]});
      if ((i + 1) % 2 == 0) list.add({'type': 'ad'});
    }
    return list;
  }

  void _signUp() {
    final email = _emailCtrl.text.trim();
    final pass = _passCtrl.text.trim();
    if (!email.contains('@') || pass.length < 6) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(isUzbek ? 'Togri email va 6+ belgili parol kiriting!' : 'Enter valid email & 6+ char password!')),
      );
      return;
    }
    setState(() {
      userEmail = email;
      if (!members.contains(email)) members.add(email);
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(isUzbek ? 'Tabriklaymiz! Azo boldingiz!' : 'Welcome! Registered!')),
    );
  }

  void _addVideoDialog() {
    _titleCtrl.clear();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(isUzbek ? 'Yangi video qoshish' : 'Add new video'),
        content: TextField(
          controller: _titleCtrl,
          decoration: InputDecoration(hintText: isUzbek ? 'Video sarlavhasini yozing...' : 'Video title...'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Bekor')),
          ElevatedButton(
            onPressed: () {
              if (_titleCtrl.text.trim().isNotEmpty) {
                setState(() {
                  videos.insert(0, {
                    'author': userEmail ?? '@mehmon_uz',
                    'desc': _titleCtrl.text.trim(),
                    'likes': '1',
                  });
                });
                Navigator.pop(ctx);
              }
            },
            child: Text(isUzbek ? 'Qoshish' : 'Post'),
          ),
        ],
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
          IconButton(icon: const Icon(Icons.add_box, color: Colors.redAccent), onPressed: _addVideoDialog),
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
                if (item['type'] == 'ad') {
                  return Container(
                    color: Colors.grey.shade900,
                    child: Center(
                      child: Text(isUzbek ? 'REKLAMA (2 ta videodan keyin)' : 'ADVERTISEMENT', style: const TextStyle(color: Colors.amber, fontSize: 20, fontWeight: FontWeight.bold)),
                    ),
                  );
                }
                return Container(
                  color: i.isEven ? Colors.deepPurple.shade900 : Colors.teal.shade900,
                  padding: const EdgeInsets.all(20),
                  child: Stack(
                    children: [
                      const Center(child: Icon(Icons.play_circle_fill, size: 70, color: Colors.white70)),
                      const Positioned(right: 0, top: 10, child: Text('VIDEOGRAMUZ', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white70))),
                      Positioned(
                        left: 0,
                        bottom: 20,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(item['author']!, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                            Text(item['desc']!, style: const TextStyle(fontSize: 15)),
                          ],
                        ),
                      ),
                    ],
                  ),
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
                    TextField(controller: _passCtrl, decoration: const InputDecoration(labelText: 'Parol (6+ belgi)')),
                    const SizedBox(height: 16),
                    ElevatedButton(onPressed: _signUp, child: Text(isUzbek ? 'Azo bolish' : 'Sign Up')),
                  ] else
                    Text('Siz azo boldingiz: $userEmail', style: const TextStyle(color: Colors.greenAccent, fontSize: 16)),
                ],
              ),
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
/// END



