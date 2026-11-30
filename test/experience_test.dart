import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:myportofolio_mobile/main.dart';
import 'package:myportofolio_mobile/models/experience.dart';
import 'package:myportofolio_mobile/services/api_client.dart';

// Bentuk data sama dengan ExperienceSerializer di Django.
Map<String, dynamic> dataExperience({String title = 'Asisten Dosen'}) => {
  'id': '33333333-3333-4333-8333-333333333333',
  'title': title,
  'category': 'part-time',
  'category_display': 'Part-Time',
  'description': 'Membantu kelas PBP',
  'thumbnail': null,
  'started_at': '2026-01-05T08:00:00Z',
  'ended_at': null,
  'is_ongoing': true,
  'star_count': 3,
  'is_starred': false,
};

void main() {
  late List<http.Request> permintaan;
  late List<Map<String, dynamic>> tersimpan;
  late int statusGet;
  late int statusPost;

  setUp(() {
    permintaan = [];
    tersimpan = [dataExperience()];
    statusGet = 200;
    statusPost = 201;
  });

  // Backend palsu yang menyimpan hasil POST, supaya GET berikutnya memuatnya.
  ApiClient buatApi() => ApiClient(
    baseUrl: 'http://tes',
    client: MockClient((request) async {
      permintaan.add(request);
      switch ('${request.method} ${request.url.path}') {
        case 'GET /api/v1/experience/':
          return http.Response(jsonEncode(tersimpan), statusGet);
        case 'POST /api/v1/experience/':
          if (statusPost != 201) return http.Response('{}', statusPost);
          final body = jsonDecode(request.body) as Map<String, dynamic>;
          final baru = {...dataExperience(), ...body};
          tersimpan.add(baru);
          return http.Response(jsonEncode(baru), 201);
        case 'POST /api/v1/auth/token/':
          return http.Response('{"token": "abc123"}', 200);
        case 'POST /api/v1/auth/logout/':
          return http.Response('', 204);
      }
      return http.Response('', 404);
    }),
  );

  group('ApiClient', () {
    test('getExperiences membaca JSON Django tanpa token', () async {
      final hasil = (await buatApi().getExperiences()).single;

      expect(hasil.id, '33333333-3333-4333-8333-333333333333');
      expect(hasil.categoryDisplay, 'Part-Time');
      expect(hasil.thumbnail, '');
      expect(hasil.startedAt, DateTime.utc(2026, 1, 5, 8));
      expect(hasil.endedAt, isNull);
      expect(hasil.isOngoing, isTrue);
      expect(hasil.starCount, 3);
      expect(permintaan.single.headers.containsKey('Authorization'), isFalse);
    });

    test('createExperience mengirim token dan hanya field tulis', () async {
      await buatApi().createExperience(
        Experience(
          id: 'tidak-dikirim',
          title: 'Magang',
          category: 'internship',
          description: 'Backend',
          endedAt: DateTime.utc(2026, 8, 1),
          starCount: 99,
        ),
        token: 'abc123',
      );

      expect(permintaan.single.headers['Authorization'], 'Token abc123');
      expect(jsonDecode(permintaan.single.body), {
        'title': 'Magang',
        'category': 'internship',
        'description': 'Backend',
        'thumbnail': '',
        'ended_at': '2026-08-01T00:00:00.000Z',
      });
    });

    test('status non-2xx menjadi ApiException', () async {
      statusGet = 500;
      await expectLater(
        buatApi().getExperiences(),
        throwsA(
          isA<ApiException>().having((e) => e.statusCode, 'statusCode', 500),
        ),
      );
    });
  });

  testWidgets('Server yang tidak merespons dihentikan setelah 20 detik', (
    tester,
  ) async {
    final api = ApiClient(
      baseUrl: 'http://tes',
      client: MockClient((_) => Completer<http.Response>().future),
    );
    final hasil = expectLater(
      api.getExperiences(),
      throwsA(isA<TimeoutException>()),
    );
    await tester.pump(const Duration(seconds: 21));
    await hasil;
  });

  Future<void> bukaKartu(WidgetTester tester, IconData icon) async {
    // Layar ponsel, untuk memastikan semua tombol tetap terjangkau.
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(MyApp(apiClient: buatApi()));
    await tester.ensureVisible(find.byIcon(icon));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(icon));
    await tester.pumpAndSettle();
  }

  Future<void> bukaForm(WidgetTester tester) async {
    await bukaKartu(tester, Icons.post_add);
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Username'),
      'sabri',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Password'),
      'rahasia',
    );
    await tester.tap(find.widgetWithText(FilledButton, 'Login'));
    await tester.pumpAndSettle();
    expect(find.text('Add Experience Form'), findsOneWidget);
  }

  Future<void> tekanSave(WidgetTester tester) async {
    // Lepas fokus lalu gulir sampai bawah, supaya Save berada di atas SnackBar.
    FocusManager.instance.primaryFocus?.unfocus();
    await tester.pump();
    final ScrollableState scroll = tester.state(
      find
          .descendant(of: find.byType(Form), matching: find.byType(Scrollable))
          .first,
    );
    scroll.position.jumpTo(scroll.position.maxScrollExtent);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
  }

  Future<void> isiDanSimpan(WidgetTester tester) async {
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Judul Pengalaman'),
      'Magang Backend',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Deskripsi'),
      'Membuat API',
    );
    await tekanSave(tester);
  }

  testWidgets('Daftar tampil tanpa login dan membuka detail', (tester) async {
    await bukaKartu(tester, Icons.work);
    await tester.tap(find.text('Asisten Dosen'));
    await tester.pumpAndSettle();

    expect(find.text('Part-Time'), findsOneWidget);
    expect(find.text('Membantu kelas PBP'), findsOneWidget);
    expect(find.text('Mulai: 05/01/2026'), findsOneWidget);
    expect(find.text('Selesai: Masih berjalan'), findsOneWidget);
    expect(find.text('Jumlah star: 3'), findsOneWidget);
  });

  testWidgets('Daftar menangani error, Retry, dan data kosong', (tester) async {
    statusGet = 500;
    await bukaKartu(tester, Icons.work);
    expect(find.text('Gagal memuat pengalaman.'), findsOneWidget);

    statusGet = 200;
    tersimpan = [];
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();
    expect(find.text('Belum ada pengalaman.'), findsOneWidget);
  });

  testWidgets('Drawer membuka daftar, dan form dari drawer minta login', (
    tester,
  ) async {
    await tester.pumpWidget(MyApp(apiClient: buatApi()));
    await tester.tap(find.byTooltip('Open navigation menu'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Experience List'));
    await tester.pumpAndSettle();
    expect(find.text('Asisten Dosen'), findsOneWidget);

    await tester.tap(find.byTooltip('Open navigation menu'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Add Experience'));
    await tester.pumpAndSettle();
    expect(find.widgetWithText(FilledButton, 'Login'), findsOneWidget);
  });

  testWidgets('Isian kosong ditolak tanpa mengirim POST', (tester) async {
    await bukaForm(tester);
    await tekanSave(tester);

    expect(find.text('Add Experience Form'), findsOneWidget);
    expect(
      permintaan.where((r) => r.url.path == '/api/v1/experience/'),
      isEmpty,
    );
  });

  testWidgets('Berhasil simpan membuka daftar berisi entri baru', (
    tester,
  ) async {
    await bukaForm(tester);
    await isiDanSimpan(tester);

    expect(find.text('Pengalaman berhasil ditambahkan!'), findsOneWidget);
    expect(find.text('Daftar Pengalaman'), findsOneWidget);
    expect(find.text('Magang Backend'), findsOneWidget);
  });

  testWidgets('Tanggal selesai dikirim sebagai tengah malam UTC', (
    tester,
  ) async {
    await bukaForm(tester);
    await tester.ensureVisible(find.byType(SwitchListTile));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(SwitchListTile));
    await tester.pumpAndSettle();
    final tanggal = find.widgetWithText(TextFormField, 'Tanggal Selesai');
    await tester.ensureVisible(tanggal);
    await tester.pumpAndSettle();
    await tester.tap(tanggal);
    await tester.pumpAndSettle();
    await tester.tap(find.text('1'));
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    await isiDanSimpan(tester);

    final post = permintaan.lastWhere(
      (r) => r.method == 'POST' && r.url.path == '/api/v1/experience/',
    );
    expect(
      (jsonDecode(post.body) as Map)['ended_at'],
      endsWith('-01T00:00:00.000Z'),
    );
  });

  testWidgets('401 menghapus sesi dan meminta login lagi', (tester) async {
    await bukaForm(tester);
    statusPost = 401;
    await isiDanSimpan(tester);

    expect(
      find.text('Sesi login berakhir, silakan login lagi.'),
      findsOneWidget,
    );
    expect(find.widgetWithText(FilledButton, 'Login'), findsOneWidget);
    expect(permintaan.last.url.path, '/api/v1/auth/logout/');
  });

  testWidgets('403 menampilkan pesan dan tetap di form', (tester) async {
    await bukaForm(tester);
    statusPost = 403;
    await isiDanSimpan(tester);

    expect(
      find.text('Hanya pemilik portofolio yang boleh menambah (HTTP 403).'),
      findsOneWidget,
    );
    expect(find.text('Add Experience Form'), findsOneWidget);
  });
}
