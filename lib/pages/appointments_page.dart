// appointments_page.dart
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:exercice2/models/docteur_model.dart';
import 'package:exercice2/models/rendez_vous_model.dart';
import 'package:exercice2/models/user_model.dart';
import 'package:exercice2/services/api_service_secure.dart';

class AppointmentsPage extends StatefulWidget {
  const AppointmentsPage({super.key});

  @override
  State<AppointmentsPage> createState() => _AppointmentsPageState();
}

class _AppointmentsPageState extends State<AppointmentsPage> {
  final _api = ApiServiceSecure();
  final _formKey = GlobalKey<FormState>();
  final _dateC = TextEditingController();
  final _timeC = TextEditingController();
  final _hopitalC = TextEditingController();

  User? _user;
  List<Docteur> _docs = [];
  Docteur? _selectedDoc;
  late Future<List<RendezVous>> _rdvsFuture;

  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _rdvsFuture = _loadData();
  }

  @override
  void dispose() {
    _dateC.dispose();
    _timeC.dispose();
    _hopitalC.dispose();
    super.dispose();
  }

  /* ----------------  DATA  ---------------- */
  Future<List<RendezVous>> _loadData() async {
    try {
      _user = await _api.getProfile();
      _docs = await _api.getDocteurs() ?? [];
      final all = await _api.getRendezVous();
      return all.where((r) => r.userId == _user?.id).toList();
    } catch (e) {
      _showSnack('Erreur chargement : $e', isError: true);
      return [];
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _refresh() async {
    setState(() => _rdvsFuture = _loadData());
  }

  /* ----------------  SNACKBAR  ---------------- */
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

  /* ----------------  ADD / UPDATE / DELETE  ---------------- */
  Future<void> _addRdv() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedDoc == null) {
      _showSnack('Choisissez un médecin', isError: true);
      return;
    }

    final date = DateTime.parse(_dateC.text);
    final heure24 =
    DateFormat('HH:mm:ss').format(DateFormat('HH:mm').parse(_timeC.text));

    final rdv = RendezVous(
      userId: _user!.id,
      idDoc: _selectedDoc!.idDoc,
      fullname: _user!.fullname,
      email: _user!.email,
      fullnameDoc: _selectedDoc!.fullnameDoc,
      mailDoc: _selectedDoc!.mailDoc,
      dateRdv: date,
      heureRdv: heure24,
      hopital: _hopitalC.text,
    );

    try {
      final newRdv = await _api.addRendezVous(rdv);
      if (newRdv?.idRdv != null) {
        _showSnack('Rendez-vous ajouté ✅');
        _refresh();
        Navigator.pop(context);
      } else {
        _showSnack('Échec ajout', isError: true);
      }
    } catch (e) {
      _showSnack('Erreur : $e', isError: true);
    }
  }

  Future<void> _updateRdv(RendezVous old) async {
    final date = DateTime.parse(_dateC.text);
    final heure24 =
    DateFormat('HH:mm:ss').format(DateFormat('HH:mm').parse(_timeC.text));

    final payload = {
      'id_rdv': old.idRdv,
      'id_doc': _selectedDoc?.idDoc ?? old.idDoc,
      'date_rdv': date.toUtc().toIso8601String(),
      'heure_rdv': heure24,
      'hopital': _hopitalC.text,
    };

    try {
      await _api.updateRendezVous(old.idRdv!, payload);
      _showSnack('Mis à jour ✅');
      _refresh();
      Navigator.pop(context);
    } catch (e) {
      _showSnack('Erreur : $e', isError: true);
    }
  }

  Future<void> _deleteRdv(String idRdv) async {
    try {
      final id=int.parse(idRdv);
      await _api.deleteRendezVous(id);
      _showSnack('Supprimé ✅');
      _refresh();
    } catch (e) {
      _showSnack('Erreur : $e', isError: true);
    }
  }

  /* ----------------  DIALOGS  ---------------- */
  void _showAddDialog() {
    _clearControllers();
    _selectedDoc = null;
    showDialog(
      context: context,
      builder: (_) => _buildDialog(title: 'Nouveau rendez-vous', onSave: _addRdv),
    );
  }

  void _showEditDialog(RendezVous rdv) {
    _dateC.text = DateFormat('yyyy-MM-dd').format(rdv.dateRdv);
    _timeC.text =
        DateFormat('HH:mm').format(DateFormat('HH:mm:ss').parse(rdv.heureRdv));
    _hopitalC.text = rdv.hopital;
    _selectedDoc = _docs
        .cast<Docteur?>()
        .firstWhere((d) => d?.idDoc == rdv.idDoc, orElse: () => null);
    showDialog(
      context: context,
      builder: (_) => _buildDialog(
        title: 'Modifier rendez-vous',
        onSave: () => _updateRdv(rdv),
        deleteBtn: TextButton(
          onPressed: () async {
            // Demander confirmation avant suppression
            final confirm = await showDialog<bool>(
              context: context,
              builder: (_) => AlertDialog(
                title: const Text('Confirmer la suppression'),
                content: const Text('Voulez-vous vraiment supprimer ce rendez-vous ?'),
                actions: [
                  TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Annuler')),
                  ElevatedButton(
                    onPressed: () => Navigator.pop(context, true),
                    style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                    child: const Text('Supprimer'),
                  ),
                ],
              ),
            );

            if (confirm == true) {
              Navigator.pop(context); // Fermer le dialogue principal
              _deleteRdv(rdv.idRdv!.toString());
            }
          },
          child: const Text('Supprimer', style: TextStyle(color: Colors.red)),
        ),
      ),
    );
  }

  Widget _buildDialog({
    required String title,
    required VoidCallback onSave,
    Widget? deleteBtn,
  }) =>
      StatefulBuilder(
        builder: (ctx, setStateDialog) => AlertDialog(
          shape:
          RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
          title: Text(title),
          content: SingleChildScrollView(
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _dateField(),
                  const SizedBox(height: 12),
                  _timeField(),
                  const SizedBox(height: 12),
                  _hopitalField(),
                  const SizedBox(height: 12),
                  _doctorDropdown(setStateDialog),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text('Annuler')),
            if (deleteBtn != null) deleteBtn,
            ElevatedButton(onPressed: onSave, child: const Text('Sauvegarder')),
          ],
        ),
      );

  /* ----------------  FORM FIELDS  ---------------- */
  Widget _dateField() => TextFormField(
    controller: _dateC,
    readOnly: true,
    decoration: _inputDec('Date'),
    validator: (v) => v!.isEmpty ? 'Requis' : null,
    onTap: () async {
      final picked = await showDatePicker(
        context: context,
        initialDate: DateTime.now(),
        firstDate: DateTime.now(),
        lastDate: DateTime(2100),
      );
      if (picked != null) _dateC.text = DateFormat('yyyy-MM-dd').format(picked);
    },
  );

  Widget _timeField() => TextFormField(
    controller: _timeC,
    readOnly: true,
    decoration: _inputDec('Heure'),
    validator: (v) => v!.isEmpty ? 'Requis' : null,
    onTap: () async {
      final picked = await showTimePicker(
        context: context,
        initialTime: TimeOfDay.now(),
      );
      if (picked != null) {
        _timeC.text =
        '${picked.hour.toString().padLeft(2, '0')}:${picked.minute.toString().padLeft(2, '0')}';
      }
    },
  );

  Widget _hopitalField() => TextFormField(
    controller: _hopitalC,
    decoration: _inputDec('Hôpital'),
    validator: (v) => v!.isEmpty ? 'Requis' : null,
  );

  Widget _doctorDropdown(void Function(void Function()) setStateDialog) =>
      DropdownButtonFormField<Docteur>(
        value: _selectedDoc,
        decoration: _inputDec('Médecin'),
        items: _docs
            .map((d) => DropdownMenuItem(value: d, child: Text('${d.fullnameDoc}  (${d.specialty})')))
            .toList(),
        onChanged: (v) => setStateDialog(() => _selectedDoc = v),
        validator: (v) => v == null ? 'Requis' : null,
      );

  InputDecoration _inputDec(String label) => InputDecoration(
    labelText: label,
    border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
    filled: true,
    fillColor: Theme.of(context).brightness == Brightness.dark
        ? Colors.grey[800]
        : Colors.grey[100],
    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
  );

  /* ----------------  UI  ---------------- */
  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: const Text('Rendez-vous'),
        centerTitle: true,
        elevation: 0,
        backgroundColor: Colors.transparent,
        flexibleSpace: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: isDark
                  ? [const Color(0xFF1E3C72), const Color(0xFF2A5298)]
                  : [Colors.blueAccent, Colors.lightBlueAccent],
            ),
          ),
        ),
      ),
      body: _isLoading
          ? _SkeletonList()
          : RefreshIndicator(
        onRefresh: _refresh,
        child: FutureBuilder<List<RendezVous>>(
          future: _rdvsFuture,
          builder: (_, snap) {
            if (snap.connectionState != ConnectionState.done) {
              return _SkeletonList();
            }
            if (snap.hasError || snap.data == null || snap.data!.isEmpty) {
              return Center(
                child: Text(
                  snap.hasError ? 'Erreur' : 'Aucun rendez-vous',
                  style: TextStyle(color: Colors.grey[600]),
                ),
              );
            }
            final rdvs = snap.data!;
            return ListView.builder(
              padding: const EdgeInsets.fromLTRB(16, 100, 16, 16),
              itemCount: rdvs.length,
              itemBuilder: (_, i) {
                final r = rdvs[i];
                return Card(
                  elevation: 4,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20)),
                  margin: const EdgeInsets.only(bottom: 12),
                  child: ListTile(
                    contentPadding: const EdgeInsets.symmetric(
                        horizontal: 20, vertical: 12),
                    leading: Container(
                      width: 50,
                      height: 50,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            Colors.blueAccent,
                            Colors.lightBlueAccent
                          ],
                        ),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(Icons.calendar_month,
                          color: Colors.white),
                    ),
                    title: Text(
                      '${DateFormat('dd/MM/yyyy').format(r.dateRdv)}  à  ${DateFormat('HH:mm').format(DateFormat('HH:mm:ss').parse(r.heureRdv))}',
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    subtitle: Text('Dr ${r.fullnameDoc}\n${r.hopital}',
                        style: TextStyle(color: Colors.grey[700])),
                    onTap: () => _showEditDialog(r),
                  ),
                );
              },
            );
          },
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showAddDialog,
        icon: const Icon(Icons.add),
        label: const Text('Ajouter'),
        backgroundColor: Colors.blueAccent,
      ),
    );
  }

  /* ----------------  HELPERS  ---------------- */
  void _clearControllers() {
    _dateC.clear();
    _timeC.clear();
    _hopitalC.clear();
    _selectedDoc = null;
  }

  Widget _SkeletonList() => ListView.builder(
    padding: const EdgeInsets.fromLTRB(16, 100, 16, 16),
    itemCount: 6,
    itemBuilder: (_, __) => Container(
      height: 90,
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        color: Colors.grey[300],
      ),
    ),
  );
}