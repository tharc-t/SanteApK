import 'package:flutter/material.dart';
import 'dart:ui' as ui; // pour le flou
import 'package:exercice2/pages/dashboard_page.dart';
import 'package:exercice2/pages/add_data_page.dart';
import 'package:exercice2/pages/history_page.dart';
import 'package:exercice2/pages/profile_page.dart';
import 'package:exercice2/pages/appointments_page.dart';
import 'package:exercice2/pages/statistics_page.dart';

class MenuPage extends StatelessWidget {
  const MenuPage({super.key});

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text("Suivi Sanitaire" , style: TextStyle(color: Colors.white),),
        centerTitle: true,
      ),
      body: Stack(
        children: [
          // Dégradé d’arrière-plan
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFF9696CB), Color(0xFF3E517E), Color(0xFF7BA6A1)],
              ),
            ),
          ),
          // Flou léger
          Positioned.fill(
            child: BackdropFilter(
              filter: ui.ImageFilter.blur(sigmaX: 4, sigmaY: 4),
              child: Container(color: Colors.transparent),
            ),
          ),

          // Grille des cartes
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24)
                .copyWith(top: 100), // espace pour l'AppBar
            child: GridView.count(
              crossAxisCount: 2,
              crossAxisSpacing: 20,
              mainAxisSpacing: 20,
              childAspectRatio: size.width / (size.height * .55),
              children: [
                _glassCard('Dashboard', Icons.dashboard, () => _go(context, const DashboardPage())),
                _glassCard('Ajouter Donnée', Icons.add_circle_outline, () => _go(context, const AddDataPage())),
                _glassCard('Historique', Icons.history, () => _go(context, const HistoriquePage())),
                _glassCard('Profil', Icons.person, () => _go(context, const ProfilePage())),
                _glassCard('Rendez-vous', Icons.calendar_today, () => _go(context, const AppointmentsPage())),
                _glassCard('Statistiques', Icons.show_chart, () => _go(context, const StatisticsPage())),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /* ------------------------------------------------------- */
  /* Widget carte glass                                        */
  /* ------------------------------------------------------- */
  Widget _glassCard(String title, IconData icon, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(24),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: Colors.white30, width: 1.5),
          gradient: LinearGradient(
            colors: [Colors.white24, Colors.white10],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black12,
              blurRadius: 12,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(24),
          child: BackdropFilter(
            filter: ui.ImageFilter.blur(sigmaX: 8, sigmaY: 8),
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(icon, size: 50, color: Colors.white),
                  const SizedBox(height: 12),
                  Text(
                    title,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 17,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  /* ------------------------------------------------------- */
  /* Navigation rapide                                       */
  /* ------------------------------------------------------- */
  void _go(BuildContext ctx, Widget page) {
    Navigator.push(ctx, MaterialPageRoute(builder: (_) => page));
  }
}