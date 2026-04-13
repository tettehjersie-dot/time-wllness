import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:percent_indicator/percent_indicator.dart';
import 'package:intl/intl.dart';
import '../providers/app_state.dart';

class HomeDashboard extends StatelessWidget {
  const HomeDashboard({super.key});

  @override
  Widget build(BuildContext context) {
    final state = Provider.of<AppState>(context);

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FE),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(),
              const SizedBox(height: 32),
              _buildMainCard(state.todayProgress),
              const SizedBox(height: 32),
              Text('Today', style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(child: _buildStatCard('Tasks', '${state.todayTasksCompleted}/${state.todayTasksTotal}', state.todayTasksTotal > 0 ? state.todayTasksCompleted / state.todayTasksTotal : 0, Colors.green, Icons.check_circle_outline)),
                  const SizedBox(width: 16),
                  Expanded(child: _buildStatCard('Focus', '${state.todayFocusMinutes}m', state.todayFocusMinutes > 0 ? (state.todayFocusMinutes / 120).clamp(0.0, 1.0) : 0, const Color(0xFF6C63FF), Icons.timer_outlined)),
                ],
              ),
              const SizedBox(height: 16),
              _buildStreakCard(state),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(DateFormat('EEEE, MMM d').format(DateTime.now()), style: GoogleFonts.poppins(fontSize: 14, color: Colors.grey)),
        Text('Dashboard', style: GoogleFonts.poppins(fontSize: 24, fontWeight: FontWeight.bold)),
      ],
    );
  }

  Widget _buildMainCard(double progress) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: const LinearGradient(colors: [Color(0xFF6C63FF), Color(0xFF8B84FF)]),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Daily Tasks', style: TextStyle(color: Colors.white.withOpacity(0.8))),
          Text('${(progress * 100).toInt()}% Completed', style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
          const SizedBox(height: 20),
          LinearPercentIndicator(
            lineHeight: 8.0,
            percent: progress.clamp(0.0, 1.0),
            backgroundColor: Colors.white.withOpacity(0.2),
            progressColor: Colors.white,
            barRadius: const Radius.circular(4),
            padding: EdgeInsets.zero,
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard(String title, String val, double percent, Color color, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color),
          const SizedBox(height: 16),
          Text(title, style: const TextStyle(fontSize: 14, color: Colors.grey)),
          Text(val, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
          const SizedBox(height: 8),
          LinearPercentIndicator(lineHeight: 4, percent: percent.clamp(0.0, 1.0), progressColor: color, backgroundColor: color.withOpacity(0.1), padding: EdgeInsets.zero),
        ],
      ),
    );
  }

  Widget _buildStreakCard(AppState state) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 10)],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.orange.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.local_fire_department, color: Colors.orange, size: 24),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('${state.streak}-Day Streak', style: GoogleFonts.poppins(fontWeight: FontWeight.bold)),
                Text(
                  state.streak > 0 ? 'Keep it going!' : 'Complete a task to start!',
                  style: GoogleFonts.poppins(fontSize: 13, color: Colors.grey),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
