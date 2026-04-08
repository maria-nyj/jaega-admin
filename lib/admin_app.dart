import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AdminApp extends StatelessWidget {
  const AdminApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: const AuthWrapper(),
      theme: ThemeData(primarySwatch: Colors.blue),
    );
  }
}

class AuthWrapper extends StatelessWidget {
  const AuthWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    // 로그인 상태 변화를 감시하여 화면 전환
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        if (snapshot.hasData) return const ConfigEditPage();
        return const LoginPage();
      },
    );
  }
}

// --- 1. 로그인 페이지 ---
class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _emailController = TextEditingController();
  final _pwController = TextEditingController();

  Future<void> _signIn() async {
    try {
      await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: _emailController.text.trim(),
        password: _pwController.text.trim(),
      );
    } catch (e) {
      print("error: $e");
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("에러: $e")));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Admin Login")),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            TextField(
              controller: _emailController,
              decoration: const InputDecoration(labelText: "Email"),
            ),
            TextField(
              controller: _pwController,
              decoration: const InputDecoration(labelText: "Password"),
              obscureText: true,
            ),
            const SizedBox(height: 20),
            ElevatedButton(onPressed: _signIn, child: const Text("Login")),
          ],
        ),
      ),
    );
  }
}

// --- 2 & 3. 데이터 불러오기 및 업데이트 페이지 ---
class ImagePreviewField extends StatefulWidget {
  final String label;
  final String initialValue;
  final Function(String) onChanged;

  const ImagePreviewField({
    super.key,
    required this.label,
    required this.initialValue,
    required this.onChanged,
  });

  @override
  State<ImagePreviewField> createState() => _ImagePreviewFieldState();
}

class _ImagePreviewFieldState extends State<ImagePreviewField> {
  late TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialValue);
    _controller.addListener(() {
      setState(() {});
      widget.onChanged(_controller.text);
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextFormField(
            controller: _controller,
            decoration: InputDecoration(
              labelText: widget.label,
              border: const OutlineInputBorder(),
            ),
          ),
          if (_controller.text.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 8.0),
              child: Container(
                height: 200,
                width: double.infinity,
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey.shade400),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Image.network(
                    _controller.text,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) =>
                        const SizedBox(
                          height: 100,
                          child: Center(
                            child: Text("이미지를 불러올 수 없거나 유효하지 않은 URL입니다."),
                          ),
                        ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class ConfigEditPage extends StatefulWidget {
  const ConfigEditPage({super.key});

  @override
  State<ConfigEditPage> createState() => _ConfigEditPageState();
}

class _ConfigEditPageState extends State<ConfigEditPage> {
  bool _isLoading = true;
  Map<String, dynamic>? _configData;

  @override
  void initState() {
    super.initState();
    _loadConfig();
  }

  void _ensureStructures() {
    _configData ??= {};
    _configData!['about'] ??= {};
    _configData!['about']['stats'] ??= [];
    _configData!['contact'] ??= {};
    _configData!['hero'] ??= {};
    _configData!['services'] ??= {};
    _configData!['services']['items'] ??= [];
    _configData!['navMenu'] ??= [];
  }

  Future<void> _loadConfig() async {
    try {
      final doc = await FirebaseFirestore.instance
          .collection('settings')
          .doc('main_config')
          .get();

      setState(() {
        _configData = doc.data() ?? {};
        _ensureStructures();
        _isLoading = false;
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text("데이터 불러오기 실패: $e")));
      }
      setState(() {
        _isLoading = false;
        _ensureStructures();
      });
    }
  }

  Future<void> _saveConfig() async {
    if (_configData == null) return;
    try {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("저장 중...")));

      await FirebaseFirestore.instance
          .collection('settings')
          .doc('main_config')
          .set(_configData!, SetOptions(merge: true));

      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text("저장 완료!")));
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text("저장 실패: $e")));
      }
    }
  }

  Widget _buildTextField(
    String label,
    Map<String, dynamic> dataRef,
    String key, {
    int maxLines = 1,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16.0),
      child: TextFormField(
        initialValue: dataRef[key]?.toString() ?? '',
        maxLines: maxLines,
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
        ),
        onChanged: (val) {
          dataRef[key] = val;
        },
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 16.0),
      child: Container(
        width: double.infinity,
        color: Colors.blue.shade50,
        padding: const EdgeInsets.all(12.0),
        child: Text(
          title,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Colors.blue,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading || _configData == null) {
      return Scaffold(
        appBar: AppBar(title: const Text("Home Config Edit")),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    final about = _configData!['about'] as Map<String, dynamic>;
    final contact = _configData!['contact'] as Map<String, dynamic>;
    final hero = _configData!['hero'] as Map<String, dynamic>;
    final services = _configData!['services'] as Map<String, dynamic>;

    final stats = about['stats'] as List<dynamic>;
    final navMenu = _configData!['navMenu'] as List<dynamic>;
    final serviceItems = services['items'] as List<dynamic>;

    return Scaffold(
      appBar: AppBar(
        title: const Text("Home Config Edit"),
        actions: [
          IconButton(
            onPressed: () => FirebaseAuth.instance.signOut(),
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // --- 기본 정보 ---
              _buildSectionHeader("기본 정보 (Brand)"),
              _buildTextField("브랜드명 (Brand)", _configData!, 'brand'),

              // --- Hero ---
              _buildSectionHeader("Hero 섹션 (메인 화면)"),
              _buildTextField("메인 타이틀", hero, 'title'),
              _buildTextField("서브 타이틀", hero, 'subtitle'),
              ImagePreviewField(
                label: "배경 이미지 URL",
                initialValue: hero['bgImage']?.toString() ?? '',
                onChanged: (val) => hero['bgImage'] = val,
              ),

              // --- About ---
              _buildSectionHeader("기관 소개 (About)"),
              _buildTextField("타이틀", about, 'title'),
              _buildTextField("서브 타이틀", about, 'subtitle'),
              _buildTextField("소개 내용", about, 'description', maxLines: 4),
              ImagePreviewField(
                label: "소개 이미지 URL",
                initialValue: about['descImage']?.toString() ?? '',
                onChanged: (val) => about['descImage'] = val,
              ),

              // Stats
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 8.0),
                child: Text(
                  "통계 (Stats)",
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
              ...List.generate(stats.length, (index) {
                final statItem = stats[index] as Map<String, dynamic>;
                return Row(
                  children: [
                    Expanded(
                      child: _buildTextField(
                        "라벨 ${index + 1}",
                        statItem,
                        'label',
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _buildTextField(
                        "값 ${index + 1}",
                        statItem,
                        'value',
                      ),
                    ),
                  ],
                );
              }),

              // --- Services ---
              _buildSectionHeader("주요 사업 (Services)"),
              _buildTextField("섹션 타이틀", services, 'title'),
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 8.0),
                child: Text(
                  "사업 항목",
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
              ...List.generate(serviceItems.length, (index) {
                final sItem = serviceItems[index] as Map<String, dynamic>;
                return Card(
                  elevation: 2,
                  margin: const EdgeInsets.only(bottom: 12),
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "항목 ${index + 1}",
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 10),
                        _buildTextField("사업명", sItem, 'title'),
                        _buildTextField("아이콘 이름 (예: Heart)", sItem, 'icon'),
                        _buildTextField("상세 설명", sItem, 'desc', maxLines: 2),
                      ],
                    ),
                  ),
                );
              }),

              // --- Contact ---
              _buildSectionHeader("연락처 (Contact)"),
              _buildTextField("주소", contact, 'address'),
              _buildTextField("사업자등록번호", contact, 'businessNumber'),
              _buildTextField("전화번호", contact, 'phone'),
              _buildTextField("이메일", contact, 'email'),

              // --- NavMenu ---
              _buildSectionHeader("네비게이션 메뉴 (Nav Menu)"),
              ...List.generate(navMenu.length, (index) {
                final navItem = navMenu[index] as Map<String, dynamic>;
                return Row(
                  children: [
                    Expanded(child: _buildTextField("메뉴명", navItem, 'label')),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _buildTextField("이동 링크 (ID)", navItem, 'href'),
                    ),
                  ],
                );
              }),

              const SizedBox(height: 30),

              // 저장 버튼
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: _saveConfig,
                  icon: const Icon(Icons.save),
                  label: const Text(
                    "변경사항 저장하기",
                    style: TextStyle(fontSize: 18),
                  ),
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                ),
              ),
              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }
}
