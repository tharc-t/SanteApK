import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'login_page.dart';
import 'menu_page.dart';
import 'dart:ui' as ui;

void main() => runApp(const MyApp());

const String apiBaseUrl = "http://10.0.2.2:8000";

/* -------------------------------------------------
 MyApp
------------------------------------------------- */
class MyApp extends StatefulWidget {
  const MyApp({super.key});
  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  String selectedLanguage = 'Français';
  void updateLanguage(String lang) => setState(() => selectedLanguage = lang);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Menu App',
      initialRoute: '/',
      routes: {
        '/': (_) => HomePage(
          language: selectedLanguage,
          onLanguageChanged: updateLanguage,
        ),
        '/login': (_) => LoginPage(),
        '/menu': (_) => const MenuPage(),
      },
    );
  }
}

/* -------------------------------------------------
 HomePage
------------------------------------------------- */
class HomePage extends StatelessWidget {
  final String language;
  final Function(String) onLanguageChanged;
  const HomePage(
      {super.key, required this.language, required this.onLanguageChanged});

  @override
  Widget build(BuildContext context) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    return Scaffold( extendBodyBehindAppBar: true,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.transparent,
        title: const Text('Accueil'),
        //style:TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
        actions: [
          PopupMenuButton<String>(
            icon: const Icon(Icons.more_vert),
            onSelected: (v) => Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (_) => v == 'parametres'
                        ? const ParametresPage()
                        : const AProposPage())),
            itemBuilder: (_) => const [
              PopupMenuItem(value: 'parametres', child: Text('Paramètres')),
              PopupMenuItem(value: 'apropos', child: Text('À propos')),
            ],
          )
        ],
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: isDarkMode
                ? [Colors.grey.shade900, Colors.grey.shade800]
                : [Colors.white, Colors.white],
          ),
        ),
        child: Center(
          child: SingleChildScrollView(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                AnimatedSwitcher(duration: const Duration(milliseconds: 600),
                child: Text(
                  language== 'Français'?
                  'Bienvenue chez ton   Médecin Privé'
                  : 'Welcome to your private doctor',
                  key: ValueKey(language),
                  style: const TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.w700,
                  ),
                  textAlign: TextAlign.center,

                ),
                ),
                const SizedBox(height: 60),
                _StyledButton(
                  label: language == 'Français' ? 'Connexion' : 'Login',
                  onPressed: () => Navigator.pushNamed(context,'/login'),
                ),
                const SizedBox(height: 60),
                _StyledButton(
                  label: language == 'Français' ? 'Inscription' : 'Registered',
                  isOutlined: true,
                  onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => InscriptionPage(homeContext: context))),
                ),
              ],
            ),
          )
        ),
      ),
    );
  }
}
class _StyledButton extends StatelessWidget {
  final String label;
  final bool isOutlined;
  final List<Color>? gradient;
  final VoidCallback onPressed;

  const _StyledButton({
    required this.label,
    this.isOutlined = false,
    this.gradient,
    required this.onPressed,

});
  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 220,
      height: 50,
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          foregroundColor: isOutlined ? Colors.blueAccent : Colors.white,
          backgroundColor: isOutlined ? Colors.transparent : null,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(30),
            side: isOutlined
                ? const BorderSide(color: Colors.blueAccent, width: 2)
                : BorderSide.none,
          ),
          elevation: isOutlined ? 0 : 6,
          shadowColor: isOutlined ? null : Colors.blueAccent.withOpacity(0.4),
        ).copyWith(
          backgroundColor: isOutlined
              ? null
              : WidgetStateProperty.all(Colors.transparent),
        ),
        child: Ink(
          decoration: isOutlined
              ? null
              : BoxDecoration(
            gradient: LinearGradient(
              colors: gradient ??
                  [Colors.blueAccent, Colors.lightBlueAccent],
            ),
            borderRadius: BorderRadius.circular(30),
          ),
          child: Container(
            alignment: Alignment.center,
            child: Text(
              label,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
            ),
          ),
        ),
      ),
    );
  }
}




/* -------------------------------------------------
 ParametresPage  (moderne)
------------------------------------------------- */
class ParametresPage extends StatefulWidget {
  const ParametresPage({super.key});
  @override
  State<ParametresPage> createState() => _ParametresPageState();
}

class _ParametresPageState extends State<ParametresPage> {
  bool isDarkMode = false;
  String selectedLanguage = 'Français';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
          backgroundColor: Colors.transparent, elevation: 0, title: const Text('Paramètres')),
      body: Stack(
        children: [
          // fond dégradé
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Color(0xFF7F7FD5), Color(0xFF86A8E7), Color(0xFF91EAE4)]),
            ),
          ),
          Positioned.fill(
            child: BackdropFilter(
                filter: ui.ImageFilter.blur(sigmaX: 4, sigmaY: 4),
                child: Container(color: Colors.transparent)),
          ),
          Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 380),
                child: Material(
                  color: Colors.white.withOpacity(.15),
                  borderRadius: BorderRadius.circular(24),
                  elevation: 12,
                  child: Container(
                    padding: const EdgeInsets.fromLTRB(28, 40, 28, 36),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(color: Colors.white30, width: 1.5),
                      gradient: LinearGradient(
                          colors: [Colors.white24, Colors.white10],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Icon(Icons.settings_suggest_outlined,
                            size: 64, color: Colors.white),
                        const SizedBox(height: 16),
                        Text('Préférences',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                                color: Colors.white,
                                fontSize: 26,
                                fontWeight: FontWeight.w600)),
                        const SizedBox(height: 32),
                        // Mode sombre
                        _glassSwitch(
                          value: isDarkMode,
                          onChanged: (v) => setState(() => isDarkMode = v),
                          title: 'Mode sombre',
                        ),
                        const SizedBox(height: 24),
                        // Langue
                        _glassDropdown(),
                      ],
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

  Widget _glassSwitch(
      {required bool value, required Function(bool) onChanged, required String title}) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: BackdropFilter(
        filter: ui.ImageFilter.blur(sigmaX: 6, sigmaY: 6),
        child: SwitchListTile(
          value: value,
          onChanged: onChanged,
          title: Text(title, style: const TextStyle(color: Colors.white)),
          activeColor: const Color(0xFF7F7FD5),
          tileColor: Colors.white.withOpacity(.20),
          shape:
          RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        ),
      ),
    );
  }

  Widget _glassDropdown() {
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: BackdropFilter(
        filter: ui.ImageFilter.blur(sigmaX: 6, sigmaY: 6),
        child: DropdownButtonFormField<String>(
          value: selectedLanguage,
          dropdownColor: const Color(0xFF7F7FD5),
          style: const TextStyle(color: Colors.white),
          decoration: InputDecoration(
            prefixIcon: Icon(Icons.language, color: Colors.white70),
            labelText: 'Langue',
            labelStyle: const TextStyle(color: Colors.white70),
            filled: true,
            fillColor: Colors.white.withOpacity(.20),
            border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide.none),
          ),
          items: const [
            DropdownMenuItem(value: 'Français', child: Text('Français')),
            DropdownMenuItem(value: 'Anglais', child: Text('Anglais')),
          ],
          onChanged: (value) {
            if (value != null) {
              setState(() => selectedLanguage = value);
              context.findAncestorStateOfType<_MyAppState>()?.updateLanguage(value);
            }
          },
        ),
      ),
    );
  }
}

/* -------------------------------------------------
 AProposPage
------------------------------------------------- */
class AProposPage extends StatelessWidget {
  const AProposPage({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('À propos')),
      body: const Center(child: Text('Application créée par Tharc.')),
    );
  }
}

/* -------------------------------------------------
 InscriptionPage  (moderne)
------------------------------------------------- */
class InscriptionPage extends StatefulWidget {
  final BuildContext homeContext;
  const InscriptionPage({super.key, required this.homeContext});
  @override
  State<InscriptionPage> createState() => _InscriptionPageState();
}

class _InscriptionPageState extends State<InscriptionPage> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController fullnameController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController addressController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController confirmPasswordController = TextEditingController();

  Future<void> registerUser() async {
    final url = Uri.parse('$apiBaseUrl/register');
    final response = await http.post(url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'fullname': fullnameController.text.trim(),
          'email': emailController.text.trim(),
          'address': addressController.text.trim(),
          'password': passwordController.text.trim(),
        }));

    if (!mounted) return;
    final json = jsonDecode(response.body);

    if (response.statusCode == 200) {
      final msg = json['message'] ?? 'Inscription réussie !';
      ScaffoldMessenger.of(widget.homeContext).showSnackBar(SnackBar(content: Text(msg)));
      Navigator.pop(context);
    } else {
      final detail = json['detail'];
      String err = detail is List
          ? detail.map((e) => e['msg'] ?? e.toString()).join(', ')
          : detail?.toString() ?? 'Erreur inscription';
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(err)));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
          backgroundColor: Colors.transparent, elevation: 0, title: const Text('Inscription')),
      body: Stack(
        children: [
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Color(0xFF7F7FD5), Color(0xFF86A8E7), Color(0xFF91EAE4)]),
            ),
          ),
          Positioned.fill(
            child: BackdropFilter(
                filter: ui.ImageFilter.blur(sigmaX: 4, sigmaY: 4),
                child: Container(color: Colors.transparent)),
          ),
          Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 380),
                child: Material(
                  color: Colors.white.withOpacity(.15),
                  borderRadius: BorderRadius.circular(24),
                  elevation: 12,
                  child: Container(
                    padding: const EdgeInsets.fromLTRB(28, 40, 28, 36),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(color: Colors.white30, width: 1.5),
                      gradient: LinearGradient(
                          colors: [Colors.white24, Colors.white10],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight),
                    ),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Icon(Icons.person_add_outlined,
                              size: 64, color: Colors.white),
                          const SizedBox(height: 16),
                          Text('Créer un compte',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 26,
                                  fontWeight: FontWeight.w600)),
                          const SizedBox(height: 32),
                          _glassField(
                              controller: fullnameController,
                              hint: 'Identité complète',
                              icon: Icons.badge_outlined),
                          const SizedBox(height: 20),
                          _glassField(
                              controller: emailController,
                              hint: 'Adresse mail',
                              icon: Icons.alternate_email_rounded),
                          const SizedBox(height: 20),
                          _glassField(
                              controller: addressController,
                              hint: 'Adresse physique',
                              icon: Icons.home_outlined),
                          const SizedBox(height: 20),
                          _glassField(
                              controller: passwordController,
                              hint: 'Mot de passe',
                              icon: Icons.lock_outline,
                              obscure: true),
                          const SizedBox(height: 20),
                          _glassField(
                              controller: confirmPasswordController,
                              hint: 'Confirmer le mot de passe',
                              icon: Icons.lock_reset,
                              obscure: true),
                          const SizedBox(height: 32),
                          SizedBox(
                            height: 54,
                            child: ElevatedButton(
                              onPressed: () {
                                if (_formKey.currentState!.validate()) {
                                  registerUser();
                                }
                              },
                              style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.white.withOpacity(.9),
                                  elevation: 8,
                                  shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(16))),
                              child: const Text('Créer un compte',
                                  style: TextStyle(
                                      color: Color(0xFF7F7FD5),
                                      fontSize: 18,
                                      fontWeight: FontWeight.w600)),
                            ),
                          ),
                        ],
                      ),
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

  Widget _glassField(
      {required TextEditingController controller,
        required String hint,
        required IconData icon,
        bool obscure = false}) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: BackdropFilter(
        filter: ui.ImageFilter.blur(sigmaX: 6, sigmaY: 6),
        child: TextFormField(
          controller: controller,
          obscureText: obscure,
          validator: (value) => value!.isEmpty ? 'Champ requis' : null,
          style: const TextStyle(color: Colors.white),
          decoration: InputDecoration(
            prefixIcon: Icon(icon, color: Colors.white70),
            hintText: hint,
            hintStyle: const TextStyle(color: Colors.white70),
            filled: true,
            fillColor: Colors.white.withOpacity(.20),
            border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide.none),
            contentPadding:
            const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
          ),
        ),
      ),
    );
  }
}