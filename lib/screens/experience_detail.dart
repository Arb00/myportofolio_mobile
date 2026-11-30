import 'package:flutter/material.dart';
import 'package:myportofolio_mobile/models/experience.dart';
import 'package:myportofolio_mobile/utils/form_validators.dart';

class ExperienceDetailScreen extends StatelessWidget {
  const ExperienceDetailScreen({super.key, required this.experience});

  final Experience experience;

  // Tanggal dibiarkan dalam UTC, sama seperti yang tampil di website Django.
  String _tanggal(DateTime? tanggal) =>
      tanggal == null ? '-' : FormValidators.formatTanggal(tanggal);

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final selesai = experience.isOngoing
        ? 'Masih berjalan'
        : _tanggal(experience.endedAt);

    return Scaffold(
      appBar: AppBar(
        title: Text(experience.title),
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Colors.white,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (experience.thumbnail.isNotEmpty) ...[
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Image.network(
                experience.thumbnail,
                fit: BoxFit.cover,
                semanticLabel: 'Gambar ${experience.title}',
                errorBuilder: (context, error, stackTrace) =>
                    const Icon(Icons.broken_image, size: 48),
              ),
            ),
            const SizedBox(height: 16),
          ],
          Text(experience.title, style: textTheme.headlineSmall),
          const SizedBox(height: 8),
          Text(experience.categoryDisplay, style: textTheme.labelLarge),
          const SizedBox(height: 16),
          Text(experience.description),
          const SizedBox(height: 16),
          Text('Mulai: ${_tanggal(experience.startedAt)}'),
          Text('Selesai: $selesai'),
          Text('Jumlah star: ${experience.starCount}'),
        ],
      ),
    );
  }
}
