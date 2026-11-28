import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/report_provider.dart';
import '../widgets/filter_chips.dart';
import '../widgets/report_card.dart';

class FeedScreen extends StatefulWidget {
  const FeedScreen({super.key});

  @override
  State<FeedScreen> createState() => _FeedScreenState();
}

class _FeedScreenState extends State<FeedScreen> {
  late final TextEditingController _searchController;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ReportProvider>().fetchReports();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final reportProvider = context.watch<ReportProvider>();
    final selectedType = reportProvider.selectedType;
    final isLostSelected = selectedType == 'lost';
    final hasActiveFilter = reportProvider.searchQuery.isNotEmpty || reportProvider.selectedCategory != 'Semua';

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.primary,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: const Icon(Icons.explore, color: Colors.white, size: 18),
                ),
                const SizedBox(width: 8),
                const Text(
                  'FindIt',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20),
                ),
              ],
            ),
            const Text(
              'Barang Hilang & Ditemukan Kampus',
              style: TextStyle(fontSize: 11, color: Colors.grey),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Segarkan Laporan',
            onPressed: () {
              reportProvider.fetchReports();
            },
          ),
        ],
      ),
      body: Column(
        children: [
          // 1. Search Bar Responsif (< 2 Detik, Case-Insensitive)
          Container(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            color: Colors.white,
            child: TextField(
              controller: _searchController,
              onChanged: (value) {
                reportProvider.setSearchQuery(value);
              },
              decoration: InputDecoration(
                hintText: 'Cari nama barang, ciri, atau lokasi kampus...',
                hintStyle: TextStyle(fontSize: 13, color: Colors.grey.shade500),
                prefixIcon: const Icon(Icons.search, size: 20),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear, size: 18),
                        onPressed: () {
                          _searchController.clear();
                          reportProvider.clearSearch();
                        },
                      )
                    : null,
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 0),
                filled: true,
                fillColor: const Color(0xFFF1F5F9),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(24),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),

          // 2. Chip Filter Kategori Horisontal
          Container(
            color: Colors.white,
            padding: const EdgeInsets.only(bottom: 10),
            child: const FilterChipsWidget(),
          ),

          // 3. Tab Toggle: [Barang Hilang] vs [Barang Ditemukan]
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            color: Colors.white,
            child: Container(
              height: 46,
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: Colors.grey.shade100,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: Colors.grey.shade300),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: GestureDetector(
                      onTap: () => reportProvider.setSelectedType('lost'),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        decoration: BoxDecoration(
                          color: isLostSelected ? const Color(0xFFE65100) : Colors.transparent,
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: isLostSelected
                              ? [
                                  BoxShadow(
                                    color: const Color(0xFFE65100).withValues(alpha: 0.3),
                                    blurRadius: 4,
                                    offset: const Offset(0, 2),
                                  ),
                                ]
                              : null,
                        ),
                        alignment: Alignment.center,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.search,
                              size: 16,
                              color: isLostSelected ? Colors.white : Colors.grey.shade700,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              'Barang Hilang',
                              style: TextStyle(
                                color: isLostSelected ? Colors.white : Colors.grey.shade800,
                                fontWeight: isLostSelected ? FontWeight.bold : FontWeight.w500,
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  Expanded(
                    child: GestureDetector(
                      onTap: () => reportProvider.setSelectedType('found'),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        decoration: BoxDecoration(
                          color: !isLostSelected ? const Color(0xFF00897B) : Colors.transparent,
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: !isLostSelected
                              ? [
                                  BoxShadow(
                                    color: const Color(0xFF00897B).withValues(alpha: 0.3),
                                    blurRadius: 4,
                                    offset: const Offset(0, 2),
                                  ),
                                ]
                              : null,
                        ),
                        alignment: Alignment.center,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.check_circle_outline,
                              size: 16,
                              color: !isLostSelected ? Colors.white : Colors.grey.shade700,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              'Barang Ditemukan',
                              style: TextStyle(
                                color: !isLostSelected ? Colors.white : Colors.grey.shade800,
                                fontWeight: !isLostSelected ? FontWeight.bold : FontWeight.w500,
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const Divider(height: 1, thickness: 1),

          // 4. Konten Feed Laporan
          Expanded(
            child: Builder(
              builder: (context) {
                if (reportProvider.isLoading) {
                  return const Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        CircularProgressIndicator(),
                        SizedBox(height: 16),
                        Text('Memuat laporan barang kampus...', style: TextStyle(color: Colors.grey)),
                      ],
                    ),
                  );
                }

                if (reportProvider.errorMessage != null) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.wifi_off_rounded, size: 64, color: Colors.grey.shade400),
                          const SizedBox(height: 16),
                          const Text(
                            'Koneksi Gagal',
                            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            reportProvider.errorMessage!,
                            textAlign: TextAlign.center,
                            style: TextStyle(color: Colors.grey.shade600),
                          ),
                          const SizedBox(height: 20),
                          ElevatedButton.icon(
                            onPressed: () => reportProvider.fetchReports(),
                            icon: const Icon(Icons.refresh),
                            label: const Text('Coba Lagi'),
                          ),
                        ],
                      ),
                    ),
                  );
                }

                final reports = reportProvider.filteredReports;

                // Kasus Negatif (US02-AC2): Data / Hasil Pencarian Kosong
                if (reports.isEmpty) {
                  return Center(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.all(32),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            hasActiveFilter ? Icons.search_off_rounded : Icons.inbox_outlined,
                            size: 64,
                            color: Colors.grey.shade400,
                          ),
                          const SizedBox(height: 16),
                          const Text(
                            'Laporan tidak ditemukan',
                            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            hasActiveFilter
                                ? 'Tidak ada laporan yang cocok dengan kata kunci "${reportProvider.searchQuery}" atau filter kategori "${reportProvider.selectedCategory}".'
                                : (isLostSelected
                                    ? 'Belum ada laporan barang hilang.'
                                    : 'Belum ada laporan barang ditemukan.'),
                            textAlign: TextAlign.center,
                            style: TextStyle(color: Colors.grey.shade600, height: 1.4),
                          ),
                          if (hasActiveFilter) ...[
                            const SizedBox(height: 20),
                            OutlinedButton.icon(
                              onPressed: () {
                                _searchController.clear();
                                reportProvider.resetFilter();
                              },
                              icon: const Icon(Icons.restart_alt, size: 18),
                              label: const Text('Reset Pencarian & Filter'),
                            ),
                          ],
                        ],
                      ),
                    ),
                  );
                }

                return RefreshIndicator(
                  onRefresh: () => reportProvider.fetchReports(),
                  child: ListView.builder(
                    itemCount: reports.length,
                    padding: const EdgeInsets.only(top: 8, bottom: 24),
                    itemBuilder: (context, index) {
                      return ReportCard(report: reports[index]);
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
