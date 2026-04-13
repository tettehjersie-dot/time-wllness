import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:circular_countdown_timer/circular_countdown_timer.dart';
import 'package:provider/provider.dart';
import '../providers/app_state.dart';

class FocusScreen extends StatefulWidget {
  const FocusScreen({super.key});

  @override
  State<FocusScreen> createState() => _FocusScreenState();
}

class _FocusScreenState extends State<FocusScreen> {
  final CountDownController _controller = CountDownController();
  bool _isPaused = true;
  bool _hasStarted = false;
  int _duration = 1500; // 25 minutes
  bool _completedThisSession = false;

  void _onComplete() {
    if (mounted) {
      final state = Provider.of<AppState>(context, listen: false);
      state.logFocusSession(_duration);

      setState(() {
        _isPaused = true;
        _hasStarted = false;
        _completedThisSession = true;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Focus session complete! Take a break.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FE),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24.0),
            child: Column(
              children: [
                const SizedBox(height: 24),
                Row(
                  children: [
                    Text(
                      'Focus Timer',
                      style: GoogleFonts.poppins(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: const Color(0xFF1E1E2E),
                      ),
                    ),
                    const Spacer(),
                    IconButton(
                      icon: const Icon(Icons.info_outline_rounded),
                      onPressed: () {
                        showDialog(
                          context: context,
                          builder: (context) => AlertDialog(
                            title: const Text('Focus Mode'),
                            content: const Text('Use this timer to focus on your tasks. The Pomodoro technique suggests 25 minutes of focus followed by a 5-minute break.'),
                            actions: [
                              TextButton(onPressed: () => Navigator.pop(context), child: const Text('Got it')),
                            ],
                          ),
                        );
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 40),
                _buildTimer(),
                const SizedBox(height: 40),
                _buildControls(),
                const SizedBox(height: 40),
                _buildPresets(),
                if (_completedThisSession) ...[
                  const SizedBox(height: 24),
                  _buildBreakSuggestion(),
                ],
                const SizedBox(height: 40),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTimer() {
    double timerSize = MediaQuery.of(context).size.width / 1.6;
    if (timerSize > 300) timerSize = 300;

    return CircularCountDownTimer(
      duration: _duration,
      initialDuration: 0,
      controller: _controller,
      width: timerSize,
      height: timerSize,
      ringColor: Colors.white,
      ringGradient: null,
      fillColor: const Color(0xFF6C63FF),
      fillGradient: null,
      backgroundColor: Colors.white,
      backgroundGradient: null,
      strokeWidth: 15.0,
      strokeCap: StrokeCap.round,
      textStyle: GoogleFonts.poppins(
        fontSize: 48.0,
        color: const Color(0xFF1E1E2E),
        fontWeight: FontWeight.bold,
      ),
      textFormat: CountdownTextFormat.MM_SS,
      isReverse: true,
      isReverseAnimation: true,
      isTimerTextShown: true,
      autoStart: false,
      onStart: () {
        setState(() {
          _isPaused = false;
          _hasStarted = true;
          _completedThisSession = false;
        });
      },
      onComplete: _onComplete,
    );
  }

  Widget _buildControls() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _buildRoundButton(
          icon: Icons.refresh_rounded,
          onTap: () {
            _controller.restart(duration: _duration);
            setState(() {
              _isPaused = false;
              _hasStarted = true;
              _completedThisSession = false;
            });
          },
          color: Colors.grey.shade200,
          iconColor: Colors.grey.shade700,
        ),
        const SizedBox(width: 32),
        _buildRoundButton(
          icon: _isPaused ? Icons.play_arrow_rounded : Icons.pause_rounded,
          onTap: () {
            if (!_hasStarted) {
              _controller.start();
            } else {
              if (_isPaused) {
                _controller.resume();
              } else {
                _controller.pause();
              }
            }
            setState(() => _isPaused = !_isPaused);
          },
          color: const Color(0xFF6C63FF),
          iconColor: Colors.white,
          isLarge: true,
        ),
        const SizedBox(width: 32),
        _buildRoundButton(
          icon: Icons.stop_rounded,
          onTap: () {
            _controller.reset();
            setState(() {
              _isPaused = true;
              _hasStarted = false;
            });
          },
          color: Colors.grey.shade200,
          iconColor: Colors.grey.shade700,
        ),
      ],
    );
  }

  Widget _buildRoundButton({
    required IconData icon,
    required VoidCallback onTap,
    required Color color,
    required Color iconColor,
    bool isLarge = false,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: EdgeInsets.all(isLarge ? 24 : 16),
        decoration: BoxDecoration(
          color: color,
          shape: BoxShape.circle,
          boxShadow: isLarge
              ? [
                  BoxShadow(
                    color: color.withOpacity(0.3),
                    blurRadius: 20,
                    offset: const Offset(0, 10),
                  )
                ]
              : [],
        ),
        child: Icon(icon, color: iconColor, size: isLarge ? 32 : 24),
      ),
    );
  }

  Widget _buildPresets() {
    return Wrap(
      alignment: WrapAlignment.center,
      spacing: 12,
      runSpacing: 12,
      children: [
        _buildPresetChip('15m', 900),
        _buildPresetChip('25m', 1500),
        _buildPresetChip('45m', 2700),
      ],
    );
  }

  Widget _buildPresetChip(String label, int seconds) {
    bool isSelected = _duration == seconds;
    return GestureDetector(
      onTap: () {
        setState(() {
          _duration = seconds;
          _hasStarted = false;
          _isPaused = true;
          _completedThisSession = false;
          _controller.restart(duration: seconds);
          _controller.pause();
        });
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF6C63FF).withOpacity(0.1) : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? const Color(0xFF6C63FF) : Colors.grey.shade200,
          ),
        ),
        child: Text(
          label,
          style: GoogleFonts.poppins(
            color: isSelected ? const Color(0xFF6C63FF) : Colors.grey.shade600,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }

  Widget _buildBreakSuggestion() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.teal.withOpacity(0.08),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.teal.withOpacity(0.2)),
      ),
      child: Row(
        children: [
          const Icon(Icons.self_improvement, color: Colors.teal),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              'Take a 5-minute break. Stretch, hydrate, rest your eyes.',
              style: GoogleFonts.poppins(fontSize: 13, color: Colors.teal.shade800),
            ),
          ),
        ],
      ),
    );
  }
}
