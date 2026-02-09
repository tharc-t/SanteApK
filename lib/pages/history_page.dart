// historique_page.dart
import 'package:exercice2/services/api_service_secure.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:exercice2/models/rendez_vous_model.dart';
import 'package:exercice2/models/patient_data_model.dart';

class HistoriquePage extends StatefulWidget {
  const HistoriquePage({super.key});

  @override
  State<HistoriquePage> createState() => _HistoriquePageState();
}

class _HistoriquePageState extends State<HistoriquePage>
    with TickerProviderStateMixin {
  late TabController _tabController;
  final _api = ApiServiceSecure();

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  /* -------------------  DATA  ------------------- */
  Future<List<RendezVous>> _loadRdvs() async {
    final user = await _api.getProfile();
    if (user == null) return [];
    final all = await _api.getRendezVousHistory();
    all.sort((a, b) => b.dateRdv.compareTo(a.dateRdv));
    return all;
  }

  Future<List<PatientData>> _loadSante() async {
    try {
      final user = await _api.getProfile();
      if (user == null) return [];
      return await _api.getPatientData();
    } catch (e) {
      return [];
    }
  }

  /* -------------------  SNACKBAR  ------------------- */
  void _showSnack(String msg) => ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text(msg),
      behavior: SnackBarBehavior.floating,
      shape:
      RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    ),
  );

  /* -------------------  UI  ------------------- */
  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: const Text('Mon historique'),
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
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: Colors.white,
          tabs: const [
            Tab(text: 'Rendez-vous'),
            Tab(text: 'Données de santé'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildRdvTab(),
          _buildSanteTab(),
        ],
      ),
    );
  }

  /* -------------------  RDV TAB  ------------------- */
  Widget _buildRdvTab() {
    return FutureBuilder<List<RendezVous>>(
      future: _loadRdvs(),
      builder: (_, snap) {
        if (snap.connectionState != ConnectionState.done) return _SkeletonList();
        if (!snap.hasData || snap.data!.isEmpty) {
          return const Center(child: Text('Aucun rendez-vous'));
        }
        final now = DateTime.now();
        return RefreshIndicator(
          onRefresh: () async => setState(() {}),
          child: ListView.builder(
            padding: const EdgeInsets.fromLTRB(16, 24, 16, 16),
            itemCount: snap.data!.length,
            itemBuilder: (_, i) {
              final r = snap.data![i];
              final isPast = r.dateRdv.isBefore(DateTime(now.year, now.month, now.day));
              return Card(
                elevation: 4,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                color: isPast ? Colors.grey[100] : Colors.white,
                margin: const EdgeInsets.only(bottom: 12),
                child: ListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                  leading: Container(
                    width: 50,
                    height: 50,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: isPast
                            ? [Colors.grey, Colors.grey.shade400]
                            : [Colors.blueAccent, Colors.lightBlueAccent],
                      ),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(isPast ? Icons.history : Icons.schedule,
                        color: Colors.white),
                  ),
                  title: Text(
                    '${DateFormat('dd/MM/yyyy').format(r.dateRdv)} à ${DateFormat('HH:mm').format(DateFormat('HH:mm:ss').parse(r.heureRdv))}',
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  subtitle: Text('Dr ${r.fullnameDoc}\n${r.hopital}',
                      style: TextStyle(color: Colors.grey[700])),
                ),
              );
            },
          ),
        );
      },
    );
  }

  /* -------------------  SANTE TAB  ------------------- */
  Widget _buildSanteTab() {
    return FutureBuilder<List<PatientData>>(
      future: _loadSante(),
      builder: (_, snap) {
        if (snap.connectionState != ConnectionState.done) return _SkeletonList();
        if (!snap.hasData || snap.data!.isEmpty) {
          return const Center(child: Text('Aucune donnée de santé'));
        }
        return RefreshIndicator(
          onRefresh: () async => setState(() {}),
          child: ListView.builder(
            padding: const EdgeInsets.fromLTRB(16, 24, 16, 16),
            itemCount: snap.data!.length,
            itemBuilder: (_, i) {
              final s = snap.data![i];
              return Card(
                elevation: 4,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                margin: const EdgeInsets.only(bottom: 12),
                child: ListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                  leading: Container(
                    width: 50,
                    height: 50,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Colors.redAccent, Colors.orangeAccent],
                      ),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(Icons.monitor_heart, color: Colors.white),
                  ),
                  title: Text('Poids : ${s.weight} kg',
                      style: const TextStyle(fontWeight: FontWeight.w600)),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Température : ${s.temperature} °C'),
                      Text('Fréquence cardiaque : ${s.heartRate} bpm'),
                      Text('Pression : ${s.systolic}/${s.diastolic} mmHg'),
                      Text('Date : ${DateFormat('dd/MM/yyyy').format(s.createdAt)}'),
                    ],
                  ),
                  isThreeLine: true,
                ),
              );
            },
          ),
        );
      },
    );
  }

  /* -------------------  SKELETON  ------------------- */
  Widget _SkeletonList() => ListView.builder(
    padding: const EdgeInsets.fromLTRB(16, 24, 16, 16),
    itemCount: 6,
    itemBuilder: (_, __) => Container(
      height: 110,
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        color: Colors.grey[300],
      ),
    ),
  );
}