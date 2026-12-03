import 'package:flutter/material.dart';

class LearningReflectionCard extends StatefulWidget {
  const LearningReflectionCard({super.key});

  @override
  State<LearningReflectionCard> createState() => _LearningReflectionCardState();
}

class _LearningReflectionCardState extends State<LearningReflectionCard> {
  String? _selectedUnderstanding;
  final TextEditingController _noteController = TextEditingController();

  static const List<_ReflectionOption> _options = [
    _ReflectionOption(
      label: 'Sudah Paham',
      description: 'Saya memahami materi dengan baik.',
      icon: Icons.check_circle_outline,
      color: Colors.green,
    ),
    _ReflectionOption(
      label: 'Cukup Paham',
      description: 'Saya masih perlu sedikit pengulangan.',
      icon: Icons.lightbulb_outline,
      color: Colors.orange,
    ),
    _ReflectionOption(
      label: 'Perlu Belajar Lagi',
      description: 'Saya membutuhkan waktu belajar tambahan.',
      icon: Icons.menu_book_outlined,
      color: Colors.blue,
    ),
  ];

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  void _saveReflection() {
    if (_selectedUnderstanding == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Pilih tingkat pemahaman terlebih dahulu.'),
        ),
      );
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Refleksi belajar berhasil dicatat sementara.'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: colorScheme.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Bagaimana pemahamanmu?',
            style: Theme.of(context).textTheme.titleMedium
                ?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 6),
          Text(
            'Luangkan waktu untuk mengevaluasi proses belajarmu.',
            style: Theme.of(context).textTheme.bodySmall
                ?.copyWith(color: colorScheme.onSurfaceVariant),
          ),
          const SizedBox(height: 16),
          ..._options.map((option) {
            final selected = _selectedUnderstanding == option.label;

            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: InkWell(
                borderRadius: BorderRadius.circular(14),
                onTap: () {
                  setState(() {
                    _selectedUnderstanding = option.label;
                  });
                },
                child: Container(
                  padding: const EdgeInsets.all(13),
                  decoration: BoxDecoration(
                    color: selected
                        ? option.color.withValues(alpha: 0.10)
                        : colorScheme.surface,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: selected
                          ? option.color
                          : colorScheme.outlineVariant,
                      width: selected ? 1.5 : 1,
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(option.icon, color: option.color),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              option.label,
                              style: Theme.of(context).textTheme.titleSmall
                                  ?.copyWith(fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              option.description,
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ),
                      if (selected)
                        Icon(Icons.check_circle, color: option.color),
                    ],
                  ),
                ),
              ),
            );
          }),
          const SizedBox(height: 8),
          Text(
            'Catatan Refleksi',
            style: Theme.of(context).textTheme.titleSmall
                ?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          TextField(
            controller: _noteController,
            minLines: 3,
            maxLines: 5,
            decoration: InputDecoration(
              hintText:
                  'Tuliskan materi yang sudah dipahami atau masih sulit...',
              alignLabelWithHint: true,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: _saveReflection,
              icon: const Icon(Icons.save_outlined),
              label: const Text('Simpan Refleksi'),
            ),
          ),
        ],
      ),
    );
  }
}

class _ReflectionOption {
  const _ReflectionOption({
    required this.label,
    required this.description,
    required this.icon,
    required this.color,
  });

  final String label;
  final String description;
  final IconData icon;
  final Color color;
}
