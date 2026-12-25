import 'dart:convert';
import 'dart:io';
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
  final String supabaseUrl = 'https://supabase.co';
  final String supabaseKey = 'sb_publishable_QOkCXcBxzUelS8BP9KDlEg_deFSz5sZ';

  bool isUzbek = true;
  int currentIndex = 0;
  String? userEmail;
  int totalMembers = 0;
  bool isLoading = false;

  final TextEditingController _emailCtrl = TextEditingController();
  final TextEditingController _passCtrl = TextEditingController();

  final List<Map<String, String>> videos = [
    {'author': '@ali_uz', 'desc': 'Toshkent kechasi', 'likes': '1.2K'},
    {'author': '@madina_vlog', 'desc': 'Yangi retsept', 'likes': '845'},
    {'author': '@sardor_tech', 'desc': 'Telefon layfhak', 'likes': '3.4K'},
    {'author': '@travel_uz', 'desc': 'Samarqand manzaralari', 'likes': '5.1K'},
  ];

  List<Map<String, dynamic>> get feedItems {
    List<Map<String, dynamic>> items = [];
    for (int i = 0; i < videos.length; i++) {
      items.add({'type': 'video', 'data': videos[i]});
      if ((i + 1) % 2 == 0) items.add({'type': 'ad'});
    }
    return items;
  }

  Future<void> _signUpUser() async {
    final email = _emailCtrl.text.trim();
    final pass = _passCtrl.text.trim();
    if (email.isEmpty || pass.length < 6) {
      _showMsg(isUzbek ? 'Email va 6+ belgili parol kiriting!' : 'Enter email & 6+ char password!');
      return;
    }
    setState(() => isLoading = true);
    try {
      final client = HttpClient();
      final req = await client.postUrl(Uri.parse('$supabaseUrl/auth/v1/signup'));
      req.headers.set('apikey', supabaseKey);
      req.headers.set('Authorization', 'Bearer $supabaseKey');
      req.headers.set('Content-Type', 'application/json');
      req.write(jsonEncode({'email': email, 'password': pass}));
      final res = await req.close();
      final body = await res.transform(utf8.decoder).join();
      client.close();
      if (res.statusCode == 200 || res.statusCode == 201) {
        setState(() {
          userEmail = email;
          totalMembers += 1;
        });
        _showMsg(isUzbek ? 'Tabriklaymiz! Royxatdan otdingiz!' : 'Welcome! Registered!');
      } else {
        _showMsg('Xatolik: $body');
      }
    } catch (e) {
      _showMsg('Internet xatosi: $e');
    }
    setState(() => isLoading = false);
  }

  void _showMsg(String text) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  @override
  Widget build(BuildContext context) {
    final items = feedItems;
    return Scaffold(
      body: currentIndex == 0
          ? Stack(
              children: [
                PageView.builder(
                  scrollDirection: Axis.vertical,
                  itemCount: items.length,
                  itemBuilder: (context, index) {
                    final item = items[index];
                    if (item['type'] == 'ad') return _buildAdScreen();
                    return _buildVideoScreen(item['data'], index);
                  },
                ),
                SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('VIDEOGRAMUZ', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, letterSpacing: 1.5, color: Colors.white)),
                        ElevatedButton(
                          style: ElevatedButton.styleFrom(backgroundColor: Colors.white24),
                          onPressed: () => setState(() => isUzbek = !isUzbek),
                          child: Text(isUzbek ? 'UZ' : 'EN', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            )
          : _buildAccountScreen(),
      bottomNavigationBar: BottomNavigationBar(
        backgroundColor: Colors.black,
        selectedItemColor: Colors.redAccent,
        unselectedItemColor: Colors.grey,
        currentIndex: currentIndex,
        onTap: (idx) => setState(() => currentIndex = idx),
        items: [
          BottomNavigationBarItem(icon: const Icon(Icons.video_library), label: isUzbek ? 'Lenta' : 'Feed'),
          BottomNavigationBarItem(icon: const Icon(Icons.person), label: isUzbek ? 'Azolik' : 'Account'),
        ],
      ),
    );
  }

  Widget _buildVideoScreen(Map<String, String> video, int index) {
    final colors = [Colors.deepPurple.shade900, Colors.teal.shade900, Colors.indigo.shade900, Colors.brown.shade900];
    return Container(
      color: colors[index % colors.length],
      child: Stack(
        children: [
          Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.play_circle_fill, size: 70, color: Colors.white70),
                const SizedBox(height: 12),
                Text(isUzbek ? 'Video ekrani' : 'Video Player', style: const TextStyle(color: Colors.white70, fontSize: 16)),
              ],
            ),
          ),
          Positioned(
            right: 16,
            top: 110,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(color: Colors.black54, borderRadius: BorderRadius.circular(6)),
              child: const Text('VIDEOGRAMUZ', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 13)),
            ),
          ),
          Positioned(
            right: 16,
            bottom: 90,
            child: Column(
              children: [
                const Icon(Icons.favorite, color: Colors.redAccent, size: 34),
                Text(video['likes'] ?? '0'),
                const SizedBox(height: 20),
                const Icon(Icons.comment, color: Colors.white, size: 32),
                const SizedBox(height: 20),
                const Icon(Icons.share, color: Colors.white, size: 32),
              ],
            ),
          ),
          Positioned(
            left: 16,
            bottom: 30,
            right: 80,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(video['author'] ?? '', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                const SizedBox(height: 6),
                Text(video['desc'] ?? '', style: const TextStyle(fontSize: 14)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAdScreen() {
    return Container(
      color: Colors.grey.shade900,
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            color: Colors.amber,
            child: Text(isUzbek ? 'REKLAMA (2 ta videodan keyin)' : 'ADVERTISEMENT', style: const TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
          ),
          const SizedBox(height: 24),
          const Icon(Icons.monetization_on, size: 80, color: Colors.amber),
          const SizedBox(height: 16),
          Text(isUzbek ? 'Bu yerda reklamangiz korinadi.' : 'Your ad appears here.', textAlign: TextAlign.center, style: const TextStyle(fontSize: 18)),
        ],
      ),
    );
  }

  Widget _buildAccountScreen() {
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(isUzbek ? 'VIDEOGRAMUZ Azolik' : 'VIDEOGRAMUZ Membership', style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            Card(
              color: Colors.grey.shade900,
              child: ListTile(
                leading: const Icon(Icons.people, color: Colors.greenAccent, size: 36),
                title: Text(isUzbek ? 'Jami azolar' : 'Total Members'),
                trailing: Text('$totalMembers', style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.greenAccent)),
              ),
            ),
            const SizedBox(height: 24),
            if (userEmail == null) ...[
              TextField(controller: _emailCtrl, decoration: const InputDecoration(labelText: 'Email', border: OutlineInputBorder())),
              const SizedBox(height: 12),
              TextField(controller: _passCtrl, decoration: const InputDecoration(labelText: 'Parol (6+ belgi)', border: OutlineInputBorder())),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent),
                  onPressed: isLoading ? null : _signUpUser,
                  child: isLoading ? const CircularProgressIndicator(color: Colors.white) : Text(isUzbek ? 'Azo bolish' : 'Sign Up', style: const TextStyle(color: Colors.white)),
                ),
              ),
            ] else
              Card(

