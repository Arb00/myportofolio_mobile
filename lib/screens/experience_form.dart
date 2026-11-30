import 'package:flutter/material.dart';
import 'package:myportofolio_mobile/models/experience.dart';
import 'package:myportofolio_mobile/screens/experience_list.dart';
import 'package:myportofolio_mobile/services/api_client.dart';
import 'package:myportofolio_mobile/services/auth_state.dart';
import 'package:myportofolio_mobile/utils/form_validators.dart';
import 'package:myportofolio_mobile/widgets/auth_guard.dart';
import 'package:myportofolio_mobile/widgets/left_drawer.dart';
import 'package:provider/provider.dart';

/// Formulir untuk mengirim pengalaman baru ke Django.
class ExperienceFormPage extends StatefulWidget {
  const ExperienceFormPage({super.key});

  @override
  State<ExperienceFormPage> createState() => _ExperienceFormPageState();
}

class _ExperienceFormPageState extends State<ExperienceFormPage> {
  final _formKey = GlobalKey<FormState>();

  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _thumbnailController = TextEditingController();
  final _selesaiController = TextEditingController();

  // Sama dengan EXPERIENCE_CHOICES di model Django.
  static const Map<String, String> _daftarKategori = {
    'internship': 'Internship',
    'research': 'Research',
    'volunteer': 'Volunteer',
    'part-time': 'Part-Time',
    'full-time': 'Full-Time',
    'freelance': 'Freelance',
    'seasonal': 'Seasonal',
  };

  String _kategori = 'full-time';
  DateTime? _tanggalSelesai;
  bool _masihBerjalan = true;
  bool _submitting = false;

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _thumbnailController.dispose();
    _selesaiController.dispose();
    super.dispose();
  }

  InputDecoration _dekorasi(String label, {Widget? suffixIcon}) {
    return InputDecoration(
      labelText: label,
      suffixIcon: suffixIcon,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(5.0)),
    );
  }

  void _pesan(String teks) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(teks)));
  }

  Future<void> _pilihTanggalSelesai() async {
    final hariIni = DateTime.now();
    final terpilih = await showDatePicker(
      context: context,
      initialDate: _tanggalSelesai ?? hariIni,
      firstDate: DateTime(1950),
      lastDate: DateTime(hariIni.year + 10, 12, 31),
    );
    if (terpilih == null || !mounted) return;

    setState(() {
      _tanggalSelesai = terpilih;
      _selesaiController.text = FormValidators.formatTanggal(terpilih);
    });
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (!await ensureLoggedIn(context)) return;
    if (!mounted) return;

    final api = context.read<ApiClient>();
    final auth = context.read<AuthState>();
    final selesai = _masihBerjalan ? null : _tanggalSelesai;
    final experience = Experience(
      title: _titleController.text.trim(),
      category: _kategori,
      description: _descriptionController.text.trim(),
      thumbnail: _thumbnailController.text.trim(),
      // Tengah malam UTC: jika memakai waktu lokal (WIB), tanggal yang tersimpan
      // di Django mundur satu hari.
      endedAt: selesai == null
          ? null
          : DateTime.utc(selesai.year, selesai.month, selesai.day),
    );

    setState(() => _submitting = true);
    try {
      await api.createExperience(experience, token: auth.token!);
      if (!mounted) return;
      _pesan('Pengalaman berhasil ditambahkan!');
      // Daftar baru mengambil data lagi, jadi entri baru langsung terlihat.
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const ExperienceListScreen()),
      );
    } on ApiException catch (e) {
      if (!mounted) return;
      if (e.statusCode == 401) {
        // Token sudah tidak berlaku di server: logout lalu minta login ulang.
        await auth.logout();
        if (!mounted) return;
        _pesan('Sesi login berakhir, silakan login lagi.');
        await ensureLoggedIn(context);
      } else if (e.statusCode == 403) {
        _pesan('Hanya pemilik portofolio yang boleh menambah (HTTP 403).');
      } else {
        _pesan('Gagal menyimpan pengalaman (HTTP ${e.statusCode}).');
      }
    } catch (_) {
      if (!mounted) return;
      _pesan('Tidak bisa terhubung ke server.');
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final warnaUtama = Theme.of(context).colorScheme.primary;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Add Experience Form'),
        centerTitle: true,
        backgroundColor: warnaUtama,
        foregroundColor: Colors.white,
      ),
      drawer: const LeftDrawer(),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            // Ruang bawah ekstra agar Save bisa digulir ke atas SnackBar.
            padding: const EdgeInsets.fromLTRB(16.0, 16.0, 16.0, 88.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 16.0,
              children: [
                TextFormField(
                  controller: _titleController,
                  textInputAction: TextInputAction.next,
                  decoration: _dekorasi('Judul Pengalaman'),
                  validator: (value) => FormValidators.wajib(
                    value,
                    'Judul pengalaman',
                    maxLength: 255,
                  ),
                ),
                DropdownButtonFormField<String>(
                  initialValue: _kategori,
                  decoration: _dekorasi('Kategori'),
                  items: _daftarKategori.entries
                      .map(
                        (kategori) => DropdownMenuItem(
                          value: kategori.key,
                          child: Text(kategori.value),
                        ),
                      )
                      .toList(),
                  onChanged: (value) => setState(() => _kategori = value!),
                ),
                TextFormField(
                  controller: _descriptionController,
                  maxLines: 5,
                  decoration: _dekorasi('Deskripsi'),
                  validator: (value) =>
                      FormValidators.wajib(value, 'Deskripsi', maxLength: 2000),
                ),
                TextFormField(
                  controller: _thumbnailController,
                  // Batas URLField di Django.
                  maxLength: 200,
                  keyboardType: TextInputType.url,
                  decoration: _dekorasi('URL Thumbnail (opsional)'),
                  validator: (value) => FormValidators.url(
                    value,
                    'URL thumbnail',
                    wajibDiisi: false,
                  ),
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Masih berjalan'),
                  value: _masihBerjalan,
                  onChanged: (value) => setState(() => _masihBerjalan = value),
                ),
                // Tanggal mulai tidak ada di form karena diisi otomatis oleh Django.
                if (!_masihBerjalan)
                  TextFormField(
                    controller: _selesaiController,
                    readOnly: true,
                    onTap: _pilihTanggalSelesai,
                    decoration: _dekorasi(
                      'Tanggal Selesai',
                      suffixIcon: const Icon(Icons.event_available),
                    ),
                    validator: (_) =>
                        FormValidators.tanggalSelesai(null, _tanggalSelesai),
                  ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: warnaUtama,
                    foregroundColor: Colors.white,
                  ),
                  onPressed: _submitting ? null : _submit,
                  child: _submitting
                      ? const SizedBox.square(
                          dimension: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text('Save'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
