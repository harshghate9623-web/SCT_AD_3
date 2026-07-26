import 'package:flutter/material.dart';
import 'dart:async';

void main() {
  runApp(const StopwatchApp());
}

class StopwatchApp extends StatelessWidget {
  const StopwatchApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: StopwatchScreen(),
    );
  }
}

class StopwatchScreen extends StatefulWidget {
  const StopwatchScreen({super.key});

  @override
  State<StopwatchScreen> createState() => _StopwatchScreenState();
}

class _StopwatchScreenState extends State<StopwatchScreen> {
  static const Color bgColor = Color(0xFF1C1C1E);
  static const Color cardColor = Color(0xFF2C2C2E);
  static const Color accentColor = Color(0xFFD79B4A);
  static const Color doneColor = Color(0xFF2E8B57);

  final Stopwatch _stopwatch = Stopwatch();
  Timer? _timer;
  final List<Duration> _laps = [];
  bool get _isRunning => _stopwatch.isRunning;

  void _start() {
    setState(() {
      _stopwatch.start();
      _timer = Timer.periodic(const Duration(milliseconds: 30), (_) {
        setState(() {});
      });
    });
  }

  void _pause() {
    setState(() {
      _stopwatch.stop();
      _timer?.cancel();
    });
  }

  void _reset() {
    setState(() {
      _stopwatch.stop();
      _stopwatch.reset();
      _timer?.cancel();
      _laps.clear();
    });
  }

  void _lap() {
    setState(() {
      _laps.insert(0, _stopwatch.elapsed);
    });
  }

  String _formatTime(Duration d, {bool withMillis = true}) {
    final minutes = d.inMinutes.remainder(60).toString().padLeft(2, '0');
    final seconds = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    final millis = (d.inMilliseconds.remainder(1000) ~/ 10)
        .toString()
        .padLeft(2, '0');
    return withMillis ? '$minutes:$seconds.$millis' : '$minutes:$seconds';
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final elapsed = _stopwatch.elapsed;
    final minSec = _formatTime(elapsed, withMillis: false);
    final millis =
    (elapsed.inMilliseconds.remainder(1000) ~/ 10).toString().padLeft(2, '0');

    return Scaffold(
      backgroundColor: bgColor,
      body: SafeArea(
        child: Column(
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: const [
                      SizedBox(width: 6),
                      Text(
                        'StopWatch',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 22,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                  const Icon(Icons.history, color: Colors.white70, size: 24),
                ],
              ),
            ),

            // Status label + big timer
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 24, 20, 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _isRunning
                        ? 'Running'
                        : (elapsed == Duration.zero ? 'Ready' : 'Paused'),
                    style: const TextStyle(color: Colors.white38, fontSize: 16),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    children: [
                      Text(
                        minSec,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 56,
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                      Text(
                        '.$millis',
                        style: const TextStyle(
                          color: Colors.white38,
                          fontSize: 28,
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            // Controls
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                children: [
                  Expanded(
                    child: _controlButton(
                      label: elapsed == Duration.zero ? 'Lap' : 'Lap',
                      bg: cardColor,
                      fg: Colors.white,
                      onTap: _isRunning ? _lap : null,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _controlButton(
                      label: _isRunning ? 'Pause' : 'Start',
                      bg: _isRunning ? accentColor : doneColor,
                      fg: Colors.white,
                      onTap: _isRunning ? _pause : _start,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _controlButton(
                      label: 'Reset',
                      bg: cardColor,
                      fg: Colors.white,
                      onTap: (elapsed == Duration.zero && !_isRunning) ? null : _reset,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // Lap list
            Expanded(
              child: _laps.isEmpty
                  ? const Center(
                child: Text(
                  'Laps will appear here',
                  style: TextStyle(color: Colors.white38, fontSize: 16),
                ),
              )
                  : ListView.separated(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                itemCount: _laps.length,
                separatorBuilder: (_, __) => const SizedBox(height: 12),
                itemBuilder: (context, index) {
                  final lapNumber = _laps.length - index;
                  final lapTime = _laps[index];
                  final prevTime =
                  index + 1 < _laps.length ? _laps[index + 1] : Duration.zero;
                  final diff = lapTime - prevTime;

                  return Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 18, vertical: 16),
                    decoration: BoxDecoration(
                      color: cardColor,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            Container(
                              width: 30,
                              height: 30,
                              alignment: Alignment.center,
                              decoration: const BoxDecoration(
                                shape: BoxShape.circle,
                                color: Color(0xFF3A3A3C),
                              ),
                              child: Text(
                                '$lapNumber',
                                style: const TextStyle(
                                  color: Colors.white70,
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            const SizedBox(width: 14),
                            Text(
                              '+${_formatTime(diff)}',
                              style: const TextStyle(
                                color: Colors.white38,
                                fontSize: 14,
                              ),
                            ),
                          ],
                        ),
                        Text(
                          _formatTime(lapTime),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 17,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _controlButton({
    required String label,
    required Color bg,
    required Color fg,
    required VoidCallback? onTap,
  }) {
    return ElevatedButton(
      style: ElevatedButton.styleFrom(
        backgroundColor: bg,
        foregroundColor: fg,
        disabledBackgroundColor: bg.withOpacity(0.4),
        disabledForegroundColor: fg.withOpacity(0.4),
        elevation: 0,
        padding: const EdgeInsets.symmetric(vertical: 18),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
      ),
      onPressed: onTap,
      child: Text(
        label,
        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
      ),
    );
  }
}