import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/berita_provider.dart';

class StatsScreen extends StatefulWidget {
  const StatsScreen({Key? key}) : super(key: key);

  @override
  State<StatsScreen> createState() => _StatsScreenState();
}

class _StatsScreenState extends State<StatsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadData();
    });
  }

  void _loadData() {
    context.read<BeritaProvider>().getBerita();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.blue.shade600,
        title: const Text('Statistik Portal'),
        elevation: 0,
      ),
      body: Consumer<BeritaProvider>(
        builder: (context, beritaProvider, _) {
          if (beritaProvider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          final totalBerita = beritaProvider.beritaList.length;
          final totalKomentar = beritaProvider.beritaList.fold<int>(
            0,
            (sum, berita) => sum + berita.komentar.length,
          );

          // Group komentar by user
          final Map<int, int> komentarByUser = {};
          final Map<int, String> userName = {};
          for (final berita in beritaProvider.beritaList) {
            for (final komentar in berita.komentar) {
              komentarByUser.update(
                komentar.userId,
                (value) => value + 1,
                ifAbsent: () => 1,
              );
              userName[komentar.userId] = komentar.user.name;
            }
          }

          // Group berita by user
          final Map<int, int> beritaByUser = {};
          for (final berita in beritaProvider.beritaList) {
            beritaByUser.update(
              berita.userId,
              (value) => value + 1,
              ifAbsent: () => 1,
            );
          }

          return SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Summary Cards
                  Row(
                    children: [
                      Expanded(
                        child: _StatCard(
                          icon: Icons.newspaper,
                          title: 'Total Berita',
                          value: totalBerita.toString(),
                          color: Colors.blue,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _StatCard(
                          icon: Icons.chat,
                          title: 'Total Komentar',
                          value: totalKomentar.toString(),
                          color: Colors.green,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  // Tabel Pengguna (User Stats)
                  const Text(
                    'Data Pengguna Aktif',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 12),
                  _buildUserTable(beritaByUser),
                  const SizedBox(height: 24),
                  // Tabel Berita
                  const Text(
                    'Daftar Berita',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 12),
                  _buildBeritaTable(beritaProvider.beritaList),
                  const SizedBox(height: 24),
                  // Tabel Komentar
                  const Text(
                    'Aktivitas Pengguna (Komentar)',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 12),
                  _buildKomentarTable(komentarByUser, userName),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildUserTable(Map<int, int> beritaByUser) {
    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey.shade300),
        borderRadius: BorderRadius.circular(8),
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: DataTable(
          columns: const [
            DataColumn(label: Text('No')),
            DataColumn(label: Text('ID User')),
            DataColumn(label: Text('Berita Dibuat')),
          ],
          rows: List<DataRow>.generate(beritaByUser.length, (index) {
            final userId = beritaByUser.keys.toList()[index];
            final count = beritaByUser[userId] ?? 0;
            return DataRow(
              cells: [
                DataCell(Text('${index + 1}')),
                DataCell(Text(userId.toString())),
                DataCell(
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.blue.shade100,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      '$count berita',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Colors.blue,
                      ),
                    ),
                  ),
                ),
              ],
            );
          }),
        ),
      ),
    );
  }

  Widget _buildBeritaTable(List<dynamic> beritaList) {
    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey.shade300),
        borderRadius: BorderRadius.circular(8),
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: DataTable(
          columns: const [
            DataColumn(label: Text('No')),
            DataColumn(label: Text('Judul')),
            DataColumn(label: Text('Penulis')),
            DataColumn(label: Text('Komentar')),
          ],
          rows: List<DataRow>.generate(beritaList.length, (index) {
            final berita = beritaList[index];
            return DataRow(
              cells: [
                DataCell(Text('${index + 1}')),
                DataCell(
                  SizedBox(
                    width: 150,
                    child: Text(
                      berita.judul,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),
                DataCell(Text(berita.user.name)),
                DataCell(
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.green.shade100,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      '${berita.komentar.length}',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Colors.green,
                      ),
                    ),
                  ),
                ),
              ],
            );
          }),
        ),
      ),
    );
  }

  Widget _buildKomentarTable(
    Map<int, int> komentarByUser,
    Map<int, String> userName,
  ) {
    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey.shade300),
        borderRadius: BorderRadius.circular(8),
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: DataTable(
          columns: const [
            DataColumn(label: Text('No')),
            DataColumn(label: Text('Nama Pengguna')),
            DataColumn(label: Text('Total Komentar')),
          ],
          rows: List<DataRow>.generate(komentarByUser.length, (index) {
            final userId = komentarByUser.keys.toList()[index];
            final count = komentarByUser[userId] ?? 0;
            final name = userName[userId] ?? 'Unknown';
            return DataRow(
              cells: [
                DataCell(Text('${index + 1}')),
                DataCell(Text(name)),
                DataCell(
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.orange.shade100,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      count.toString(),
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Colors.orange,
                      ),
                    ),
                  ),
                ),
              ],
            );
          }),
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String value;
  final Color color;

  const _StatCard({
    required this.icon,
    required this.title,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 32),
          const SizedBox(height: 12),
          Text(
            title,
            style: TextStyle(color: Colors.grey.shade700, fontSize: 12),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}
