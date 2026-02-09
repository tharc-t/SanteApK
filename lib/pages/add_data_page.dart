import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class AddDataPage extends StatefulWidget {
  const AddDataPage({super.key});

  @override
  State<AddDataPage> createState() => _AddDataPageState();
}

class _AddDataPageState extends State<AddDataPage> {
  final _formKey = GlobalKey<FormState>();

  final _poids = TextEditingController();
  final _tension = TextEditingController();
  final _temperature = TextEditingController();
  final _frequenceCardiaque = TextEditingController();

  String? _symptome;

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString("token");

    if (token == null) {
      _showSnack("Erreur : token non trouvé", isError: true);
      return;
    }

    final url = Uri.parse("http://10.0.2.2:8000/patient_data");

    final body = {
      "poids": double.tryParse(_poids.text),
      "tension": double.tryParse(_tension.text),
      "temperature": double.tryParse(_temperature.text),
      "frequence_cardiaque": double.tryParse(_frequenceCardiaque.text),
      "symptome": _symptome,
    };

    try {
      final res = await http.post(
        url,
        headers: {
          "Content-Type": "application/json",
          "Authorization": "Bearer $token",
        },
        body: jsonEncode(body),
      );

      if (res.statusCode == 200) {
        _showSnack("Données enregistrées ✅");
        _formKey.currentState!.reset();
        setState(() => _symptome = null);
      } else {
        _showSnack("Erreur : ${res.body}", isError: true);
      }
    } catch (e) {
      _showSnack("Erreur : $e", isError: true);
    }
  }

  void _showSnack(String msg, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: isError ? Colors.redAccent : Colors.green,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  @override
  void dispose() {
    _poids.dispose();
    _tension.dispose();
    _temperature.dispose();
    _frequenceCardiaque.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text("Ajouter une donnée"),
        centerTitle: true,
        elevation: 0,
        backgroundColor: isDark ? Colors.transparent : Colors.blueAccent,
        flexibleSpace: isDark
            ? Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFF1E3C72), Color(0xFF2A5298)],
            ),
          ),
        )
            : null,
      ),
      body: Container(
        height: double.infinity,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: isDark
                ? [Colors.grey.shade900, Colors.black]
                : [Colors.white, Colors.lightBlue.shade50],
          ),
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
          child: Form(
            key: _formKey,
            child: Column(
              children: [
                _Field(
                  label: "Poids (kg)",
                  icon: Icons.monitor_weight_outlined,
                  controller: _poids,
                ),
                const SizedBox(height: 16),
                _Field(
                  label: "Tension (mmHg)",
                  icon: Icons.favorite_border,
                  controller: _tension,
                ),
                const SizedBox(height: 16),
                _Field(
                  label: "Fréquence cardiaque (bpm)",
                  icon: Icons.heart_broken,
                  controller: _frequenceCardiaque,
                ),
                const SizedBox(height: 16),
                _Field(
                  label: "Température (°C)",
                  icon: Icons.thermostat,
                  controller: _temperature,
                ),
                const SizedBox(height: 24),
                DropdownButtonFormField<String>(
                  value: _symptome,
                  decoration: _inputDec("Symptôme", Icons.medical_services_outlined),
                  items: [
                    "Maux de tête",
                    "Fièvre",
                    "Fatigue",
                    "Douleur musculaire",
                    "Aucun"
                  ].map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
                  onChanged: (v) => setState(() => _symptome = v),
                  validator: (v) =>
                  v == null ? "Veuillez choisir un symptôme" : null,
                ),
                const SizedBox(height: 32),
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton(
                    onPressed: _save,
                    style: ElevatedButton.styleFrom(
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      backgroundColor: Colors.transparent,
                      shadowColor: Colors.transparent,
                      padding: EdgeInsets.zero,
                    ),
                    child: Ink(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(16),
                        gradient: const LinearGradient(
                          colors: [Color(0xFF00B4DB), Color(0xFF0083B0)],
                        ),
                      ),
                      child: Container(
                        alignment: Alignment.center,
                        child: const Text(
                          "Enregistrer",
                          style: TextStyle(fontSize: 18, color: Colors.white),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  InputDecoration _inputDec(String label, IconData icon) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return InputDecoration(
      labelText: label,
      prefixIcon: Icon(icon, color: Colors.blueAccent),
      filled: true,
      fillColor: isDark ? Colors.grey[800] : Colors.white,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide.none,
      ),
    );
  }
}

class _Field extends StatelessWidget {
  final String label;
  final IconData icon;
  final TextEditingController controller;

  const _Field({
    required this.label,
    required this.icon,
    required this.controller,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return TextFormField(
      controller: controller,
      keyboardType: TextInputType.number,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, color: Colors.blueAccent),
        filled: true,
        fillColor: isDark ? Colors.grey[800] : Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
      ),
      validator: (v) {
        if (v == null || v.isEmpty) return "Veuillez remplir ce champ";
        if (double.tryParse(v) == null) return "Valeur numérique attendue";
        return null;
      },
    );
  }
}