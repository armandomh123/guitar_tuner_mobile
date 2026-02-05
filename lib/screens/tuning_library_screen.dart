import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class TuningLibraryScreen extends StatelessWidget {
  const TuningLibraryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundDark,
      body: Column(
        children: [
          // Header with Search
          Container(
            padding: const EdgeInsets.only(left: 16, right: 16, top: 10, bottom: 16),
            color: AppColors.backgroundDark.withOpacity(0.95),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.arrow_back),
                      onPressed: () {},
                      color: Colors.white,
                    ),
                    const Text(
                      'TUNING LIBRARY',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.settings),
                      onPressed: () {},
                      color: Colors.white,
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                TextField(
                  decoration: InputDecoration(
                    hintText: 'Search tunings (e.g. Drop D)...',
                    hintStyle: const TextStyle(color: Colors.white38),
                    prefixIcon: const Icon(Icons.search, color: Color(0xFF9db9a6)),
                    filled: true,
                    fillColor: AppColors.surfaceDark,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(30),
                      borderSide: BorderSide.none,
                    ),
                    contentPadding: const EdgeInsets.symmetric(vertical: 0),
                  ),
                  style: const TextStyle(color: Colors.white),
                ),
              ],
            ),
          ),

          // Filter Chips
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              children: [
                _buildFilterChip('Popular', true),
                _buildFilterChip('Drop Tunings', false),
                _buildFilterChip('Open Tunings', false),
                _buildFilterChip('Lowered', false),
              ],
            ),
          ),

          // Tuning List
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                _buildTuningCard(
                  context,
                  title: 'Standard',
                  subtitle: 'THE DEFAULT',
                  notes: ['E', 'A', 'D', 'G', 'B', 'E'],
                  isActive: true,
                ),
                _buildTuningCard(
                  context,
                  title: 'Drop D',
                  subtitle: 'ROCK / METAL',
                  notes: ['D', 'A', 'D', 'G', 'B', 'E'],
                  isActive: false,
                  highlightIndex: 0,
                ),
                _buildTuningCard(
                  context,
                  title: 'DADGAD',
                  subtitle: 'CELTIC / FOLK',
                  notes: ['D', 'A', 'D', 'G', 'A', 'D'],
                  isActive: false,
                ),
                _buildTuningCard(
                  context,
                  title: 'Open G',
                  subtitle: 'BLUES / SLIDE',
                  notes: ['D', 'G', 'D', 'G', 'B', 'D'],
                  isActive: false,
                ),
                const SizedBox(height: 40), // Bottom padding
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChip(String label, bool isSelected) {
    return Container(
      margin: const EdgeInsets.only(right: 12),
      child: Chip(
        label: Text(
          label,
          style: TextStyle(
            color: isSelected ? AppColors.backgroundDark : Colors.white70,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: isSelected ? AppColors.primary : AppColors.surfaceDark,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide.none,
        ),
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 0),
      ),
    );
  }

  Widget _buildTuningCard(
    BuildContext context, {
    required String title,
    required String subtitle,
    required List<String> notes,
    required bool isActive,
    int? highlightIndex, // Index of note that is changed/highlighted
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surfaceDark,
        borderRadius: BorderRadius.circular(24),
        border: isActive
            ? Border.all(color: AppColors.primary.withOpacity(0.3))
            : Border.all(color: Colors.transparent),
        boxShadow: isActive
            ? [BoxShadow(color: AppColors.primary.withOpacity(0.1), blurRadius: 10)]
            : [],
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: isActive ? AppColors.primary.withOpacity(0.1) : Colors.white.withOpacity(0.05),
                    ),
                    child: Icon(
                      Icons.music_note,
                      color: isActive ? AppColors.primary : Colors.white38,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      Text(
                        subtitle,
                        style: const TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          color: Colors.white38,
                          letterSpacing: 1.0,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              Row(
                children: [
                  Icon(
                    isActive ? Icons.favorite : Icons.favorite_border,
                    color: isActive ? AppColors.primary : Colors.white38,
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  const Icon(Icons.chevron_right, color: Colors.white38),
                ],
              ),
            ],
          ),
          const SizedBox(height: 20),
          // String Indicators
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.backgroundDark.withOpacity(0.5),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: List.generate(6, (index) {
                // Reverse index for display (6 to 1)
                final stringNum = 6 - index;
                final note = notes[index];
                final isHighlight = highlightIndex == index;

                return Column(
                  children: [
                    Text(
                      '$stringNum',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        color: isHighlight ? AppColors.primary : Colors.white38,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Container(
                      width: 32,
                      height: 32,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: isHighlight ? AppColors.primary.withOpacity(0.1) : Colors.white.withOpacity(0.05),
                        border: Border.all(
                          color: isHighlight ? AppColors.primary : Colors.white24,
                        ),
                      ),
                      child: Center(
                        child: Text(
                          note,
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: isHighlight ? AppColors.primary : Colors.white,
                          ),
                        ),
                      ),
                    ),
                  ],
                );
              }),
            ),
          ),
        ],
      ),
    );
  }
}