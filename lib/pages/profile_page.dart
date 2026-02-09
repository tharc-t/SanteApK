import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  bool _isEditing = false;
  final _formKey = GlobalKey<FormState>();

  final _name = TextEditingController();
  final _email = TextEditingController();
  final _address = TextEditingController();

  bool _isLoading = true;
  String? _token;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    _token = (await SharedPreferences.getInstance()).getString('token');
    if (_token == null) {
      _showSnack('Token introuvable', isError: true);
      setState(() => _isLoading = false);
      return;
    }

    try {
      final res = await http.get(
        Uri.parse('http://10.0.2.2:8000/me'),
        headers: {'Authorization': 'Bearer $_token'},
      );

      if (res.statusCode == 200) {
        final u = json.decode(res.body);
        setState(() {
          _name.text = u['fullname'] ?? '';
          _email.text = u['email'] ?? '';
          _address.text = u['address'] ?? '';
        });
      } else {
        _showSnack('Impossible de charger le profil', isError: true);
      }
    } catch (e) {
      _showSnack('Erreur : $e', isError: true);
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _saveProfile() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);

    try {
      final res = await http.put(
        Uri.parse('http://10.0.2.2:8000/me/update'),
        headers: {
          'Authorization': 'Bearer $_token',
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          'fullname': _name.text,
          'email': _email.text,
          'address': _address.text,
        }),
      );

      if (res.statusCode == 200) {
        _showSnack('Profil mis à jour ✅');
        setState(() => _isEditing = false);
      } else {
        _showSnack(json.decode(res.body)['detail'] ?? 'Erreur', isError: true);
      }
    } catch (e) {
      _showSnack('Erreur : $e', isError: true);
    } finally {
      setState(() => _isLoading = false);
    }
  }

  void _showSnack(String msg, {bool isError = false}) =>
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(msg),
          backgroundColor: isError ? Colors.redAccent : Colors.green,
          behavior: SnackBarBehavior.floating,
          shape:
          RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      );

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _address.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: const Text(''),
        centerTitle: true,
        elevation: 0,
        backgroundColor: Colors.transparent,
      ),
      body: _isLoading
          ? _SkeletonProfile()
          : SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        child: Column(
          children: [
            _Header(
              isDark: isDark,
              onTap: () {/* changer photo */},
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Form(
                key: _formKey,
                child: Column(
                  children: [
                    _InfoCard(
                      label: 'Nom complet',
                      icon: Icons.person_outline,
                      controller: _name,
                      isEditing: _isEditing,
                      validator: (v) =>
                      v!.isEmpty ? 'Requis' : null,
                    ),
                    const SizedBox(height: 16),
                    _InfoCard(
                      label: 'Email',
                      icon: Icons.email_outlined,
                      controller: _email,
                      isEditing: _isEditing,
                      validator: (v) => !RegExp(
                          r'^[^\s@]+@[^\s@]+\.[^\s@]+$')
                          .hasMatch(v ?? '')
                          ? 'Email invalide'
                          : null,
                    ),
                    const SizedBox(height: 16),
                    _InfoCard(
                      label: 'Adresse',
                      icon: Icons.location_on_outlined,
                      controller: _address,
                      isEditing: _isEditing,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _isLoading
            ? null
            : () {
          if (_isEditing) _saveProfile();
          setState(() => _isEditing = !_isEditing);
        },
        icon: Icon(_isEditing ? Icons.save : Icons.edit),
        label: Text(_isEditing ? 'Sauvegarder' : 'Modifier'),
        backgroundColor: Colors.blueAccent,
      ),
    );
  }
}

/* -------------------------------------------------------------------------- */
/*                                 WIDGETS                                    */
/* -------------------------------------------------------------------------- */

class _Header extends StatelessWidget {
  final bool isDark;
  final VoidCallback onTap;

  const _Header({required this.isDark, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 220,
      width: double.infinity,
      decoration: BoxDecoration(
        borderRadius: const BorderRadius.vertical(bottom: Radius.circular(32)),
        gradient: LinearGradient(
          colors: isDark
              ? [const Color(0xFF1E3C72), const Color(0xFF2A5298)]
              : [Colors.blueAccent, Colors.lightBlueAccent],
        ),
      ),
      child: Center(
        child: Stack(
          children: [
            Container(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black26,
                    blurRadius: 12,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: CircleAvatar(
                radius: 64,
                backgroundColor: Colors.white,
                child: Icon(Icons.person, size: 70, color: Colors.blue[800]),
              ),
            ),
            Positioned(
              bottom: 0,
              right: 0,
              child: GestureDetector(
                onTap: onTap,
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(Icons.camera_alt, color: Colors.blue[800]),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  final String label;
  final IconData icon;
  final TextEditingController controller;
  final bool isEditing;
  final String? Function(String?)? validator;

  const _InfoCard({
    required this.label,
    required this.icon,
    required this.controller,
    required this.isEditing,
    this.validator,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Row(
          children: [
            Icon(icon, color: Colors.blueAccent),
            const SizedBox(width: 12),
            Expanded(
              child: isEditing
                  ? TextFormField(
                controller: controller,
                validator: validator,
                decoration: InputDecoration(
                  labelText: label,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide.none,
                  ),
                  filled: true,
                  fillColor:
                  isDark ? Colors.grey[800] : Colors.grey[100],
                  contentPadding: const EdgeInsets.symmetric(
                      horizontal: 12, vertical: 12),
                ),
              )
                  : Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label,
                      style:
                      TextStyle(fontSize: 12, color: Colors.grey[600])),
                  const SizedBox(height: 4),
                  Text(controller.text,
                      style: const TextStyle(
                          fontSize: 16, fontWeight: FontWeight.w600)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SkeletonProfile extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
      child: Column(
        children: [
          Container(
            height: 220,
            decoration: BoxDecoration(
              borderRadius: const BorderRadius.vertical(bottom: Radius.circular(32)),
              color: Colors.grey[300],
            ),
          ),
          const SizedBox(height: 32),
          ...List.generate(
            3,
                (_) => Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: Container(
                height: 80,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                  color: Colors.grey[300],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}