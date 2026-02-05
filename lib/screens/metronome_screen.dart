import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../theme/app_theme.dart';

class MetronomeContent extends StatefulWidget {
  const MetronomeContent({super.key});

  @override
  State<MetronomeContent> createState() => _MetronomeContentState();
}

class _MetronomeContentState extends State<MetronomeContent> {
  int _bpm = 120;
  bool _isPlaying = false;
  int _currentBeat = 0;
  Timer? _timer;
  final int _beatsPerMeasure = 4;

  void _togglePlay() {
    if (_isPlaying) {
      _stop();
    } else {
      _start();
    }
  }

  void _start() {
    setState(() {
      _isPlaying = true;
      _currentBeat = 0;
    });

    _scheduleTick();
  }

  void _stop() {
    _timer?.cancel();
    setState(() {
      _isPlaying = false;
      _currentBeat = 0;
    });
  }

  void _scheduleTick() {
    final interval = 60000 / _bpm;
    _timer = Timer(Duration(milliseconds: interval.round()), () {
      if (!_isPlaying) return;
      setState(() {
        _currentBeat = (_currentBeat + 1) % _beatsPerMeasure;
      });
      // Play system click sound
      SystemSound.play(SystemSoundType.click);
      _scheduleTick();
    });
  }

  void _adjustBpm(int delta) {
    setState(() {
      _bpm = (_bpm + delta).clamp(40, 220);
    });
    if (_isPlaying) {
      _timer?.cancel();
      _scheduleTick();
    }
  }

  String _getTempoName(int bpm) {
    if (bpm < 60) return 'Largo';
    if (bpm < 66) return 'Larghetto';
    if (bpm < 76) return 'Adagio';
    if (bpm < 108) return 'Andante';
    if (bpm < 120) return 'Moderato';
    if (bpm < 168) return 'Allegro';
    if (bpm < 200) return 'Presto';
    return 'Prestissimo';
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.backgroundDark,
      child: Column(
        children: [
          // Top Bar Removed for embedding
          const SizedBox(height: 20),

          const Spacer(),

          // Beat Visualizer
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(_beatsPerMeasure, (index) {
              final isActive = _isPlaying && _currentBeat == index;
              return AnimatedContainer(
                duration: const Duration(milliseconds: 100),
                margin: const EdgeInsets.symmetric(horizontal: 6),
                width: isActive ? 20 : 12,
                height: isActive ? 20 : 12,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: isActive ? AppColors.primary : Colors.white24,
                  boxShadow: isActive
                      ? [
                          BoxShadow(
                            color: AppColors.primary.withOpacity(0.6),
                            blurRadius: 10,
                          ),
                        ]
                      : null,
                ),
              );
            }),
          ),

          const SizedBox(height: 40),

          // BPM Display
          Text(
            '$_bpm',
            style: const TextStyle(
              fontSize: 120,
              fontWeight: FontWeight.bold,
              height: 1.0,
              color: Colors.white,
              letterSpacing: -4,
            ),
          ),
          Text(
            _getTempoName(_bpm).toUpperCase(),
            style: const TextStyle(
              color: AppColors.primary,
              fontSize: 18,
              fontWeight: FontWeight.bold,
              letterSpacing: 2,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Tap to set tempo',
            style: TextStyle(color: Colors.white38, fontSize: 12),
          ),

          const SizedBox(height: 40),

          // Controls
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24.0),
            child: Row(
              children: [
                _buildCircleButton(Icons.remove, () => _adjustBpm(-1)),
                Expanded(
                  child: SliderTheme(
                    data: SliderTheme.of(context).copyWith(
                      trackHeight: 4,
                      activeTrackColor: AppColors.primary,
                      inactiveTrackColor: Colors.white12,
                      thumbColor: AppColors.primary,
                      thumbShape: const RoundSliderThumbShape(
                        enabledThumbRadius: 12,
                      ),
                      overlayColor: AppColors.primary.withOpacity(0.2),
                    ),
                    child: Slider(
                      value: _bpm.toDouble(),
                      min: 40,
                      max: 220,
                      onChanged: (val) {
                        setState(() {
                          _bpm = val.round();
                        });
                        if (_isPlaying) {
                          _timer?.cancel();
                          _scheduleTick();
                        }
                      },
                    ),
                  ),
                ),
                _buildCircleButton(Icons.add, () => _adjustBpm(1)),
              ],
            ),
          ),

          const SizedBox(height: 30),

          // Settings Grid
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24.0),
            child: Row(
              children: [
                Expanded(child: _buildSettingCard('Time Sig', '4/4')),
                const SizedBox(width: 16),
                Expanded(
                  child: _buildSettingCard(
                    'Subdivision',
                    null,
                    icon: Icons.music_note,
                  ),
                ),
              ],
            ),
          ),

          const Spacer(),

          // Play Button Area
          Container(
            padding: const EdgeInsets.only(bottom: 40, top: 20),
            child: GestureDetector(
              onTap: _togglePlay,
              child: Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.primary,
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primary.withOpacity(0.4),
                      blurRadius: 20,
                      spreadRadius: 2,
                    ),
                  ],
                ),
                child: Icon(
                  _isPlaying ? Icons.pause : Icons.play_arrow,
                  size: 40,
                  color: AppColors.backgroundDark,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCircleButton(IconData icon, VoidCallback onPressed) {
    return InkWell(
      onTap: onPressed,
      borderRadius: BorderRadius.circular(30),
      child: Container(
        width: 50,
        height: 50,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: AppColors.surfaceDark,
          border: Border.all(color: Colors.white12),
        ),
        child: Icon(icon, color: Colors.white70),
      ),
    );
  }

  Widget _buildSettingCard(String title, String? value, {IconData? icon}) {
    return Container(
      height: 70,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: AppColors.surfaceDark,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white12),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(color: Colors.white38, fontSize: 12),
              ),
              const SizedBox(height: 4),
              if (value != null)
                Text(
                  value,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                  ),
                ),
              if (icon != null) Icon(icon, color: Colors.white, size: 20),
            ],
          ),
          const Icon(Icons.expand_more, color: Colors.white38),
        ],
      ),
    );
  }
}
