import 'package:flutter/material.dart';
import 'package:myportofolio_mobile/models/experience.dart';
import 'package:myportofolio_mobile/screens/experience_detail.dart';
import 'package:myportofolio_mobile/services/api_client.dart';
import 'package:myportofolio_mobile/widgets/left_drawer.dart';
import 'package:provider/provider.dart';

/// Daftar pengalaman dari Django. Bisa dilihat tanpa login.
class ExperienceListScreen extends StatefulWidget {
  const ExperienceListScreen({super.key});

  @override
  State<ExperienceListScreen> createState() => _ExperienceListScreenState();
}

class _ExperienceListScreenState extends State<ExperienceListScreen> {
  // Dibuat di initState, bukan di build(), supaya request tidak diulang
  // setiap kali widget di-rebuild.
  late Future<List<Experience>> _experiences;

  @override
  void initState() {
    super.initState();
    _experiences = context.read<ApiClient>().getExperiences();
  }

  Future<void> _refresh() async {
    final future = context.read<ApiClient>().getExperiences();
    setState(() {
      _experiences = future;
    });
    try {
      await future;
    } catch (_) {
      // Error sudah ditampilkan oleh FutureBuilder.
    }
  }

  // ListView agar RefreshIndicator tetap bisa ditarik walau isinya sedikit.
  Widget _pesan(List<Widget> children) => ListView(
    physics: const AlwaysScrollableScrollPhysics(),
    padding: const EdgeInsets.all(32),
    children: children,
  );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Daftar Pengalaman'),
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Colors.white,
      ),
      drawer: const LeftDrawer(),
      body: RefreshIndicator(
        onRefresh: _refresh,
        child: FutureBuilder<List<Experience>>(
          future: _experiences,
          builder: (context, snapshot) {
            if (snapshot.connectionState != ConnectionState.done) {
              return const Center(child: CircularProgressIndicator());
            }
            if (snapshot.hasError) {
              return _pesan([
                const Icon(Icons.cloud_off, size: 48),
                const SizedBox(height: 8),
                const Text(
                  'Gagal memuat pengalaman.',
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                Center(
                  child: FilledButton(
                    onPressed: _refresh,
                    child: const Text('Retry'),
                  ),
                ),
              ]);
            }
            final experiences = snapshot.data!;
            if (experiences.isEmpty) {
              return _pesan([
                const Text(
                  'Belum ada pengalaman.',
                  textAlign: TextAlign.center,
                ),
              ]);
            }
            return ListView.builder(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(8),
              itemCount: experiences.length,
              itemBuilder: (context, index) {
                final experience = experiences[index];
                return Card(
                  child: ListTile(
                    title: Text(experience.title),
                    subtitle: Text(
                      '${experience.categoryDisplay}\n${experience.description}',
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                    ),
                    isThreeLine: true,
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) =>
                            ExperienceDetailScreen(experience: experience),
                      ),
                    ),
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }
}
