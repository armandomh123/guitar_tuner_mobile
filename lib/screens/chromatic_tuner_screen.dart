import 'dart:async';
import 'dart:math';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:record/record.dart';
import 'package:pitch_detector_dart/pitch_detector.dart';
import 'package:permission_handler/permission_handler.dart';
import '../theme/app_theme.dart';
import '../widgets/tuner_gauge.dart';
import 'metronome_screen.dart';

class ChromaticTunerScreen extends StatefulWidget {
  const ChromaticTunerScreen({super.key});

  @override
  State<ChromaticTunerScreen> createState() => _ChromaticTunerScreenState();
}

class _ChromaticTunerScreenState extends State<ChromaticTunerScreen> {
  // Tuning Logic Variables
  final _audioRecorder = AudioRecorder();
  final _pitchDetector = PitchDetector();
  StreamSubscription<Uint8List>? _audioSubscription;

  // Audio Buffering
  final List<double> _audioBuffer = [];
  static const int _requiredSamples = 4096;

  double _frequency = 0.0;
  String _note = '-';
  String _octave = '';
  double _cents = 0.0;
  double _needleValue = 0.0;
  bool _isListening = false;

  // Note names for mapping
  final List<String> _noteNames = [
    "C",
    "C#",
    "D",
    "D#",
    "E",
    "F",
    "F#",
    "G",
    "G#",
    "A",
    "A#",
    "B",
  ];

  // Standard Tuning Frequencies
  final List<Map<String, dynamic>> _guitarStrings = [
    {'note': 'E', 'octave': '2', 'freq': 82.41},
    {'note': 'A', 'octave': '2', 'freq': 110.00},
    {'note': 'D', 'octave': '3', 'freq': 146.83},
    {'note': 'G', 'octave': '3', 'freq': 196.00},
    {'note': 'B', 'octave': '3', 'freq': 246.94},
    {'note': 'e', 'octave': '4', 'freq': 329.63},
  ];

  int? _selectedStringIndex;
  bool _isTunerMode = true;

  @override
  void initState() {
    super.initState();
    _initTuner();
  }

  Future<void> _initTuner() async {
    final status = await Permission.microphone.request();
    if (status == PermissionStatus.granted) {
      _startCapture();
    } else {
      debugPrint("Microphone permission denied");
    }
  }

  Future<void> _startCapture() async {
    if (_isListening) return;

    try {
      if (await _audioRecorder.hasPermission()) {
        final stream = await _audioRecorder.startStream(
          const RecordConfig(
            encoder: AudioEncoder.pcm16bits,
            sampleRate: 44100,
            numChannels: 1,
          ),
        );

        _audioSubscription = stream.listen((data) {
          _processAudioBytes(data);
        }, onError: (e) => debugPrint("Audio stream error: $e"));

        setState(() {
          _isListening = true;
        });
      }
    } catch (e) {
      debugPrint("Error starting capture: $e");
    }
  }

  void _processAudioBytes(Uint8List data) {
    // Convert PCM16 (Uint8List bytes) to Float (-1.0 to 1.0)
    // 2 bytes per sample (16 bit)
    final numSamples = data.length ~/ 2;
    final List<double> samples = List.generate(numSamples, (i) {
      final int byteIndex = i * 2;
      // Little Endian: Low byte first, then High byte
      int sample = data[byteIndex] | (data[byteIndex + 1] << 8);

      // Handle signed 16-bit integer (Two's complement)
      if (sample > 32767) {
        sample -= 65536;
      }

      // Normalize to -1.0 to 1.0
      return sample / 32768.0;
    });

    _processAudioChunk(samples);
  }

  void _processAudioChunk(List<double> samples) async {
    _audioBuffer.addAll(samples);

    if (_audioBuffer.length >= _requiredSamples) {
      final processBuffer = _audioBuffer.sublist(0, _requiredSamples);
      _audioBuffer.removeRange(0, _requiredSamples);

      final result = await _pitchDetector.getPitchFromFloatBuffer(
        processBuffer,
      );

      if (result.pitched && result.pitch > 60 && result.probability > 0.85) {
        final pitch = result.pitch;
        if (mounted) {
          setState(() {
            _frequency = pitch;

            if (_selectedStringIndex != null) {
              // Manual Mode
              final targetData = _guitarStrings[_selectedStringIndex!];
              final double targetFreq = targetData['freq'];

              _note = targetData['note'];
              _octave = targetData['octave'];

              // Calculate cents relative to target
              // cents = 1200 * log2(pitch / target)
              final double calculatedCents =
                  1200 * (log(pitch / targetFreq) / ln2);
              _cents = calculatedCents;
              _needleValue = (calculatedCents / 50.0).clamp(-1.0, 1.0);
            } else {
              // Auto (Chromatic) Mode
              final double midiNote = 69 + 12 * (log(pitch / 440.0) / ln2);
              final int roundedMidi = midiNote.round();
              final double diff = midiNote - roundedMidi;
              final double calculatedCents = diff * 100;

              final int noteIndex = roundedMidi % 12;
              final int octave = (roundedMidi / 12).floor() - 1;

              _note = _noteNames[noteIndex];
              _octave = octave.toString();
              _cents = calculatedCents;
              _needleValue = (calculatedCents / 50.0).clamp(-1.0, 1.0);
            }
          });
        }
      }
    }
  }

  Future<void> _stopCapture() async {
    await _audioSubscription?.cancel();
    await _audioRecorder.stop();
    setState(() {
      _isListening = false;
    });
  }

  @override
  void dispose() {
    _stopCapture();
    _audioRecorder.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Determine status text/color
    final bool inTune = _needleValue.abs() < 0.1 && _frequency > 0;

    return Scaffold(
      backgroundColor: AppColors.backgroundDark,
      body: Column(
        children: [
          // Top Bar
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: 16.0,
              vertical: 8.0,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                IconButton(
                  icon: const Icon(Icons.menu),
                  onPressed: () {},
                  color: Colors.white70,
                ),
                Text(
                  _isTunerMode ? 'CHROMATIC TUNER' : 'METRONOME',
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.2,
                    color: Colors.white70,
                  ),
                ),
                // Only show Mic button in Tuner mode
                Opacity(
                  opacity: _isTunerMode ? 1.0 : 0.0,
                  child: IconButton(
                    icon: _isListening
                        ? const Icon(Icons.mic)
                        : const Icon(Icons.mic_off),
                    onPressed: _isTunerMode
                        ? (_isListening ? _stopCapture : _startCapture)
                        : null,
                    color: _isListening ? AppColors.primary : Colors.red,
                  ),
                ),
              ],
            ),
          ),

          // Segmented Control (Toggle)
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
            decoration: BoxDecoration(
              color: AppColors.surfaceDark,
              borderRadius: BorderRadius.circular(30),
              border: Border.all(color: Colors.white12),
            ),
            child: Row(
              children: [
                Expanded(
                  child: GestureDetector(
                    onTap: () {
                      if (!_isTunerMode) {
                        setState(() {
                          _isTunerMode = true;
                        });
                        // Optional: Auto-start capture when switching back?
                        _startCapture();
                      }
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      decoration: BoxDecoration(
                        color: _isTunerMode
                            ? AppColors.primary
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(30),
                      ),
                      child: Center(
                        child: Text(
                          'Tuner',
                          style: TextStyle(
                            color: _isTunerMode
                                ? AppColors.backgroundDark
                                : Colors.white54,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: GestureDetector(
                    onTap: () {
                      if (_isTunerMode) {
                        _stopCapture(); // Stop mic
                        setState(() {
                          _isTunerMode = false;
                        });
                      }
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      decoration: BoxDecoration(
                        color: !_isTunerMode
                            ? AppColors.primary
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(30),
                      ),
                      child: Center(
                        child: Text(
                          'Metronome',
                          style: TextStyle(
                            color: !_isTunerMode
                                ? AppColors.backgroundDark
                                : Colors.white54,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Main Content
          Expanded(
            child: _isTunerMode
                ? _buildTunerBody(inTune)
                : const MetronomeContent(),
          ),
        ],
      ),
    );
  }

  Widget _buildTunerBody(bool inTune) {
    return Column(
      children: [
        const Spacer(),

        // Main Tuner Area
        Stack(
          alignment: Alignment.center,
          children: [
            TunerGauge(value: _needleValue),
            Positioned(
              bottom: 0,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'FLAT',
                    style: TextStyle(
                      color: Colors.white38,
                      fontSize: 12,
                      letterSpacing: 1.5,
                    ),
                  ),
                  const SizedBox(width: 180),
                  Text(
                    'SHARP',
                    style: TextStyle(
                      color: Colors.white38,
                      fontSize: 12,
                      letterSpacing: 1.5,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),

        const SizedBox(height: 30),

        // Note Display
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
          decoration: BoxDecoration(
            color: inTune
                ? AppColors.primary.withOpacity(0.1)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: inTune
                  ? AppColors.primary.withOpacity(0.2)
                  : Colors.transparent,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (inTune)
                Icon(Icons.check_circle, size: 16, color: AppColors.primary),
              if (inTune) const SizedBox(width: 6),
              Text(
                inTune
                    ? 'IN TUNE'
                    : (_frequency > 0 ? 'TUNING...' : 'LISTENING'),
                style: TextStyle(
                  color: inTune ? AppColors.primary : Colors.white38,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.5,
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 10),

        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            Text(
              _note,
              style: const TextStyle(
                fontSize: 100,
                fontWeight: FontWeight.bold,
                height: 1.0,
                shadows: [Shadow(color: AppColors.primary, blurRadius: 20)],
              ),
            ),
            if (_octave.isNotEmpty)
              Text(
                _octave,
                style: const TextStyle(
                  fontSize: 40,
                  fontWeight: FontWeight.bold,
                  color: Colors.white54,
                ),
              ),
          ],
        ),

        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            Text(
              _frequency > 0 ? _frequency.toStringAsFixed(1) : '--.-',
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w500),
            ),
            const SizedBox(width: 4),
            Text(
              'Hz',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: AppColors.primary.withOpacity(0.8),
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          _frequency > 0
              ? '${_cents > 0 ? '+' : ''}${_cents.toStringAsFixed(1)} cents'
              : 'Play a string',
          style: const TextStyle(color: Colors.white38, fontSize: 14),
        ),

        const Spacer(),

        // String Selection Buttons
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: List.generate(_guitarStrings.length, (index) {
              final stringData = _guitarStrings[index];
              final isSelected = _selectedStringIndex == index;

              return GestureDetector(
                onTap: () {
                  setState(() {
                    if (_selectedStringIndex == index) {
                      _selectedStringIndex =
                          null; // Toggle off to return to Auto
                    } else {
                      _selectedStringIndex = index;
                      // Reset display immediately to the selected target
                      _note = stringData['note'];
                      _octave = stringData['octave'];
                      _frequency = 0.0;
                      _cents = 0.0;
                      _needleValue = 0.0;
                    }
                  });
                },
                child: Container(
                  width: 45,
                  height: 45,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: isSelected
                        ? AppColors.primary
                        : AppColors.surfaceDark,
                    border: Border.all(
                      color: isSelected ? AppColors.primary : Colors.white24,
                      width: 2,
                    ),
                    boxShadow: isSelected
                        ? [
                            BoxShadow(
                              color: AppColors.primary.withOpacity(0.5),
                              blurRadius: 10,
                              spreadRadius: 2,
                            ),
                          ]
                        : [],
                  ),
                  child: Center(
                    child: Text(
                      stringData['note'],
                      style: TextStyle(
                        color: isSelected
                            ? AppColors.backgroundDark
                            : Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                      ),
                    ),
                  ),
                ),
              );
            }),
          ),
        ),
        const SizedBox(height: 20),
      ],
    );
  }
}
