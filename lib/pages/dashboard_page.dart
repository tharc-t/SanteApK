import 'package:flutter/material.dart';
import 'package:exercice2/models/patient_data_model.dart';
import 'package:exercice2/models/rendez_vous_model.dart';
import 'package:exercice2/models/docteur_model.dart';
import 'package:exercice2/services/api_service_secure.dart';
import 'package:exercice2/extensions/patient_data_ext.dart';
class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  late final Future<_DashboardFull> _future;

  @override
  void initState() {
    super.initState();
    _future = _loadFullData();
  }

  Future<_DashboardFull> _loadFullData() async {
    final todayData = await ApiServiceSecure().getTodayData();
    final rdvList = await ApiServiceSecure().getRdvThisMonth();
    final medList = await ApiServiceSecure().getDocteurs();
    return _DashboardFull(
      todayData: todayData,
      rdvList: rdvList,
      medList: medList,
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Tableau de bord'),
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
      body: FutureBuilder<_DashboardFull>(
        future: _future,
        builder: (_, snap) {
          if (snap.connectionState == ConnectionState.waiting) {
            return _ShimmerDashboard();
          }
          if (snap.hasError) {
            return Center(
              child: Text(
                'Erreur : ${snap.error}',
                style: const TextStyle(color: Colors.red),
              ),
            );
          }
          final d = snap.data!;

          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Column(
              children: [
                _HealthCard(data: d.todayData),
                const SizedBox(height: 16),
                _RdvCard(rdvList: d.rdvList),
                const SizedBox(height: 16),
                _DoctorCard(medList: d.medList),
              ],
            ),
          );
        },
      ),
    );
  }
}

/* -------------------------------------------------------------------------- */
/*                               MODERN CARDS                                 */
/* -------------------------------------------------------------------------- */

class _HealthCard extends StatelessWidget {
  final PatientData? data;

  const _HealthCard({this.data});

  @override
  Widget build(BuildContext context) {
    return _StyledCard(
      icon: Icons.favorite,
      iconColor: Colors.redAccent,
      title: 'Votre santé aujourd’hui',
      child: data == null
          ? const Text('Aucune saisie aujourd’hui',
          style: TextStyle(color: Colors.grey))
          : Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _InfoRow(label: 'Poids', value: '${data!.weight} kg'),
          _InfoRow(label: 'Date', value: '${data!.createdAt}'),
        ],
      ),
    );
  }
}

class _RdvCard extends StatelessWidget {
  final List<RendezVous> rdvList;

  const _RdvCard({required this.rdvList});

  @override
  Widget build(BuildContext context) {
    return _StyledCard(
      icon: Icons.calendar_today,
      iconColor: Colors.green,
      title: 'Rendez-vous du mois',
      subtitle: '${rdvList.length} rendez-vous',
      child: rdvList.isEmpty
          ? const Text('Aucun rendez-vous ce mois',
          style: TextStyle(color: Colors.grey))
          : Column(
        children: rdvList
            .map((r) => _InfoRow(
          label:
          '${r.dateRdv.day}/${r.dateRdv.month} à ${r.dateRdv.hour}:${r.dateRdv.minute.toString().padLeft(2, '0')}',
          value: 'Dr ${r.idDoc ?? 'Non renseigné'}',
        ))
            .toList(),
      ),
    );
  }
}

class _DoctorCard extends StatelessWidget {
  final List<Docteur> medList;

  const _DoctorCard({required this.medList});

  @override
  Widget build(BuildContext context) {
    return _StyledCard(
      icon: Icons.people,
      iconColor: Colors.orange,
      title: 'Docteurs disponibles',
      subtitle: '${medList.length} docteurs',
      child: medList.isEmpty
          ? const Text('Aucun docteur référencé',
          style: TextStyle(color: Colors.grey))
          : Column(
        children: medList
            .map((m) => _InfoRow(
          label: 'Dr ${m.fullnameDoc ?? 'Non renseigné'}',
          value: m.specialty ?? 'Spécialité non renseignée',
        ))
            .toList(),
      ),
    );
  }
}

/* -------------------------------------------------------------------------- */
/*                              REUSABLE WIDGETS                              */
/* -------------------------------------------------------------------------- */

class _StyledCard extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String title;
  final String? subtitle;
  final Widget child;

  const _StyledCard({
    required this.icon,
    required this.iconColor,
    required this.title,
    this.subtitle,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: iconColor, size: 28),
                const SizedBox(width: 12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title,
                        style: const TextStyle(
                            fontSize: 18, fontWeight: FontWeight.bold)),
                    if (subtitle != null)
                      Text(subtitle!,
                          style:
                          TextStyle(fontSize: 14, color: Colors.grey[600])),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 12),
            child,
          ],
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;

  const _InfoRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontWeight: FontWeight.w500)),
          Text(value, style: TextStyle(color: Colors.grey[700])),
        ],
      ),
    );
  }
}

/* -------------------------------------------------------------------------- */
/*                            SKELETON LOADER                                 */
/* -------------------------------------------------------------------------- */

class _ShimmerDashboard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          _ShimmerCard(),
          const SizedBox(height: 16),
          _ShimmerCard(),
          const SizedBox(height: 16),
          _ShimmerCard(),
        ],
      ),
    );
  }
}

class _ShimmerCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: 140,
      decoration: BoxDecoration(
        color: Colors.grey[300],
        borderRadius: BorderRadius.circular(20),
      ),
    );
  }
}

/* -------------------------------------------------------------------------- */
/*                              DATA CLASS                                    */
/* -------------------------------------------------------------------------- */

class _DashboardFull {
  final PatientData? todayData;
  final List<RendezVous> rdvList;
  final List<Docteur> medList;

  _DashboardFull({
    required this.todayData,
    required this.rdvList,
    required this.medList,
  });
}