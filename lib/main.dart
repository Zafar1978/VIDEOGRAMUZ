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
  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();

  final List<Map<String, String>> items = [
    {'type': 'video', 'author': '@ali_uz', 'desc': 'Toshkent kechasi', 'likes': '1.2K'},
    {'type': 'video', 'author': '@madina_vlog', 'desc': 'Yangi retsept', 'likes': '845'},
    {'type': 'ad'},
    {'type': 'video', 'author': '@sardor_tech', 'desc': 'Telefon layfhak', 'likes': '3.4K'},
    {'type': 'video', 'author': '@travel_uz', 'desc': 'Samarqand manzaralari', 'likes': '5.1K'},
    {'type': 'ad'},
  ];

  Future<void> _signUp() async {
    final email = _emailCtrl.text.trim();
    final pass = _passCtrl.text.trim();
    if (email.isEmpty || pass.length < 6) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Email va 6+ belgili parol kiriting!')));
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
        setState(() { userEmail = email; totalMembers += 1; });
      } else {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Xatolik: $body')));
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Xato: $e')));
    }
    setState(() => isLoading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.black,
        title: const Text('VIDEOGRAMUZ', style: TextStyle(fontWeight: FontWeight.bold)),
        actions: [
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
                children: [
                  Text('${isUzbek ? 'Jami azolar' : 'Total Members'}: $totalMembers', style: const TextStyle(fontSize: 20, color: Colors.greenAccent)),
                  const SizedBox(height: 16),
                  if (userEmail == null) ...[
                    TextField(controller: _emailCtrl, decoration: const InputDecoration(labelText: 'Email')),
                    TextField(controller: _passCtrl, decoration: const InputDecoration(labelText: 'Parol (6+ belgi)')),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: isLoading ? null : _signUp,
                      child: Text(isLoading ? '...' : (isUzbek ? 'Azo bolish' : 'Sign Up')),
                    ),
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


