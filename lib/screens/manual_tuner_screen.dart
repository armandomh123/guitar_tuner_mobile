import 'package:flutter/material.dart';
import 'package:audioplayers/audioplayers.dart';
import '../theme/app_theme.dart';

class ManualTunerScreen extends StatefulWidget {
  const ManualTunerScreen({super.key});

  @override
  State<ManualTunerScreen> createState() => _ManualTunerScreenState();
}

class _ManualTunerScreenState extends State<ManualTunerScreen> with SingleTickerProviderStateMixin {
  int? _activeStringIndex; // 0-5
  late AnimationController _vibrationController;
  final AudioPlayer _audioPlayer = AudioPlayer();

  // URLs for Standard Tuning (E2, A2, D3, G3, B3, E4)
  final List<String> _noteUrls = [
    'https://raw.githubusercontent.com/gleitz/midi-js-soundfonts/master/FluidR3_GM/acoustic_guitar_nylon-mp3/D3.mp3', // 0: D (This seems wrong in original code indices?)
    // Wait, let's check the UI layout in build method.
    // Original code: 
    // _buildPegButton(0, 'D', '3'... Left Top
    // _buildPegButton(1, 'A', '2'... Left Mid
    // _buildPegButton(2, 'E', '2'... Left Bot
    // _buildPegButton(3, 'G', '3'... Right Top
    // _buildPegButton(4, 'B', '3'... Right Mid
    // _buildPegButton(5, 'E', '4'... Right Bot
    
    // Correct Standard Guitar Mapping (Bottom-Up or Top-Down on Headstock):
    // Left Side (Top to Bottom): D3, A2, E2 (Low E)
    // Right Side (Top to Bottom): G3, B3, E4 (High E)
    // This matches the UI indices 0, 1, 2, 3, 4, 5.
    
    'https://raw.githubusercontent.com/gleitz/midi-js-soundfonts/master/FluidR3_GM/acoustic_guitar_nylon-mp3/D3.mp3', // 0
    'https://raw.githubusercontent.com/gleitz/midi-js-soundfonts/master/FluidR3_GM/acoustic_guitar_nylon-mp3/A2.mp3', // 1
    'https://raw.githubusercontent.com/gleitz/midi-js-soundfonts/master/FluidR3_GM/acoustic_guitar_nylon-mp3/E2.mp3', // 2
    'https://raw.githubusercontent.com/gleitz/midi-js-soundfonts/master/FluidR3_GM/acoustic_guitar_nylon-mp3/G3.mp3', // 3
    'https://raw.githubusercontent.com/gleitz/midi-js-soundfonts/master/FluidR3_GM/acoustic_guitar_nylon-mp3/B3.mp3', // 4
    'https://raw.githubusercontent.com/gleitz/midi-js-soundfonts/master/FluidR3_GM/acoustic_guitar_nylon-mp3/E4.mp3', // 5
  ];

  @override
  void initState() {
    super.initState();
    _vibrationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 50), // Faster vibration
    )..repeat(reverse: true);
    
    // Configure audio player
    _audioPlayer.setReleaseMode(ReleaseMode.loop); // Loop the note
  }

  @override
  void dispose() {
    _vibrationController.dispose();
    _audioPlayer.dispose();
    super.dispose();
  }

  Future<void> _playNote(int index) async {
    if (_activeStringIndex == index) return; // Already playing

    setState(() {
      _activeStringIndex = index;
    });

    try {
      await _audioPlayer.stop(); // Stop previous
      await _audioPlayer.play(UrlSource(_noteUrls[index]));
    } catch (e) {
      debugPrint("Error playing note: $e");
    }
  }

  Future<void> _stopSound() async {
    setState(() {
      _activeStringIndex = null;
    });
    await _audioPlayer.stop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundDark,
      body: Column(
        children: [
          // Top Bar
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                IconButton(
                  icon: const Icon(Icons.arrow_back),
                  onPressed: () {},
                  color: Colors.white,
                ),
                Text(
                  'MANUAL REFERENCE',
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1.2,
                        color: Colors.white70,
                      ),
                ),
                IconButton(
                  icon: const Icon(Icons.settings),
                  onPressed: () {},
                  color: const Color(0xFF9db9a6),
                ),
              ],
            ),
          ),

          // Instrument Toggle
          Container(
            width: 200,
            height: 40,
            decoration: BoxDecoration(
              color: AppColors.surfaceDark,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Colors.white12),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Container(
                    margin: const EdgeInsets.all(2),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: const Center(
                      child: Text(
                        'Acoustic',
                        style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: Center(
                    child: Text(
                      'Electric',
                      style: TextStyle(
                        fontSize: 12,
                        color: const Color(0xFF9db9a6),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),

          Expanded(
            child: Stack(
              alignment: Alignment.center,
              children: [
                // Headstock Visual
                Positioned(
                  top: 20,
                  bottom: 80, // Leave space for Stop button
                  child: SizedBox(
                    width: 220,
                    child: CustomPaint(
                      painter: _HeadstockPainter(),
                    ),
                  ),
                ),

                // Strings
                Positioned(
                  top: 80,
                  bottom: 0,
                  width: 100,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: List.generate(6, (index) {
                      final isActive = _activeStringIndex == index;
                      return AnimatedBuilder(
                        animation: _vibrationController,
                        builder: (context, child) {
                          double offset = 0;
                          if (isActive) {
                            offset = (_vibrationController.value - 0.5) * 2;
                          }
                          return Transform.translate(
                            offset: Offset(offset, 0),
                            child: Container(
                              width: 2,
                              decoration: BoxDecoration(
                                color: isActive ? AppColors.primary : Colors.white.withOpacity(0.3 + (index * 0.05)), // Thicker/visible strings logic
                                boxShadow: isActive
                                    ? [
                                        BoxShadow(
                                          color: AppColors.primary,
                                          blurRadius: 8,
                                          spreadRadius: 1,
                                        )
                                      ]
                                    : null,
                              ),
                            ),
                          );
                        },
                      );
                    }),
                  ),
                ),

                // Peg Buttons (Left Side)
                _buildPegButton(0, 'D', '3', Alignment.topLeft, const Offset(-80, 80)),
                _buildPegButton(1, 'A', '2', Alignment.centerLeft, const Offset(-80, -20)),
                _buildPegButton(2, 'E', '2', Alignment.bottomLeft, const Offset(-80, -120)),

                // Peg Buttons (Right Side)
                _buildPegButton(3, 'G', '3', Alignment.topRight, const Offset(80, 80)),
                _buildPegButton(4, 'B', '3', Alignment.centerRight, const Offset(80, -20)),
                _buildPegButton(5, 'E', '4', Alignment.bottomRight, const Offset(80, -120)),

                // Stop Sound Button
                Positioned(
                  bottom: 20,
                  child: ElevatedButton.icon(
                    onPressed: _stopSound,
                    icon: Icon(Icons.volume_off, color: AppColors.primary),
                    label: const Text('Stop Sound'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.surfaceDark.withOpacity(0.9),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(30),
                        side: BorderSide(color: Colors.white12),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPegButton(int index, String note, String octave, Alignment alignment, Offset offset) {
    // Determine position based on alignment logic roughly matching the design
    // The design has absolute positioning.
    // Let's use Positioned relative to center of stack? 
    // Easier to hardcode approximate top/left/right values.
    
    double? top;
    double? left;
    double? right;

    // Headstock height approx 500. Center is ~250.
    // D3 (0): Top Left. 
    // A2 (1): Mid Left.
    // E2 (2): Bot Left.
    // G3 (3): Top Right.
    // B3 (4): Mid Right.
    // E4 (5): Bot Right.

    const double startY = 80;
    const double gapY = 120;
    const double sideOffset = 40; // From center

    if (index == 0) { top = startY; left = sideOffset; }
    if (index == 1) { top = startY + gapY; left = sideOffset; }
    if (index == 2) { top = startY + gapY * 2; left = sideOffset; }
    if (index == 3) { top = startY; right = sideOffset; }
    if (index == 4) { top = startY + gapY; right = sideOffset; }
    if (index == 5) { top = startY + gapY * 2; right = sideOffset; }

    bool isActive = _activeStringIndex == index;

    return Positioned(
      top: top,
      left: left != null ? 20.0 : null, // Push out from edge
      right: right != null ? 20.0 : null,
      child: GestureDetector(
        onTap: () => _playNote(index),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          textDirection: right != null ? TextDirection.rtl : TextDirection.ltr,
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isActive ? AppColors.primary : AppColors.surfaceDark,
                border: Border.all(
                  color: isActive ? AppColors.primary : Colors.white24,
                ),
                boxShadow: isActive
                    ? [BoxShadow(color: AppColors.primary.withOpacity(0.5), blurRadius: 15)]
                    : [const BoxShadow(color: Colors.black26, blurRadius: 4)],
              ),
              child: Center(
                child: RichText(
                  text: TextSpan(
                    text: note,
                    style: TextStyle(
                      fontFamily: 'Space Grotesk',
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: isActive ? AppColors.backgroundDark : Colors.white,
                    ),
                    children: [
                      TextSpan(
                        text: octave,
                        style: TextStyle(
                          fontSize: 12,
                          color: isActive ? AppColors.backgroundDark.withOpacity(0.7) : Colors.white54,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            Container(
              width: 40,
              height: 2,
              color: isActive ? AppColors.primary : Colors.white12,
            ),
          ],
        ),
      ),
    );
  }
}

class _HeadstockPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xFF1a1a1a), Color(0xFF0a0a0a)],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));

    final path = Path();
    // Simplified headstock shape
    final w = size.width;
    final h = size.height;
    
    path.moveTo(w * 0.1, 0);
    path.lineTo(w * 0.9, 0);
    path.quadraticBezierTo(w, h * 0.1, w, h * 0.2);
    path.lineTo(w * 0.9, h);
    path.lineTo(w * 0.1, h);
    path.lineTo(0, h * 0.2);
    path.quadraticBezierTo(0, h * 0.1, w * 0.1, 0);
    path.close();

    canvas.drawShadow(path, Colors.black, 10, true);
    canvas.drawPath(path, paint);

    // Nut
    canvas.drawRect(
      Rect.fromLTWH(w * 0.25, h - 20, w * 0.5, 20),
      Paint()..color = const Color(0xFFe0e0e0),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}