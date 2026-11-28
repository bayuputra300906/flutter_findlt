import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../data/models/report_model.dart';
import '../screens/report_detail_screen.dart';

class ReportCard extends StatelessWidget {
  final ReportModel report;

  const ReportCard({super.key, required this.report});

  @override
  Widget build(BuildContext context) {
    final formattedDate = DateFormat('dd MMM yyyy, HH:mm').format(report.incidentDate);

    final isLost = report.isLost;
    final isCompleted = report.isCompleted;
    final primaryColor = isLost ? const Color(0xFFE65100) : const Color(0xFF00897B);
    final badgeBg = isLost ? const Color(0xFFFFF3E0) : const Color(0xFFE0F2F1);

    // T14: laporan selesai tampil redup/transparan (US06-AC1)
    return Opacity(
      opacity: isCompleted ? 0.65 : 1.0,
      child: Card(
        elevation: isCompleted ? 0 : 2,
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(
            color: isCompleted ? Colors.grey.shade300 : Colors.grey.shade200,
            width: isCompleted ? 1.5 : 1,
          ),
        ),
        color: isCompleted ? Colors.grey.shade100 : Colors.white,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => ReportDetailScreen(report: report),
              ),
            );
          },
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Gambar Barang dengan Fallback
              Stack(
                children: [
                  Container(
                    height: 180,
                    width: double.infinity,
                    color: Colors.grey.shade100,
                    child: report.imageUrl.isNotEmpty
                        ? Image.network(
                            report.imageUrl,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) {
                              return _buildImagePlaceholder(primaryColor);
                            },
                            loadingBuilder: (context, child, loadingProgress) {
                              if (loadingProgress == null) return child;
                              return Center(
                                child: CircularProgressIndicator(
                                  value: loadingProgress.expectedTotalBytes != null
                                      ? loadingProgress.cumulativeBytesLoaded /
                                          loadingProgress.expectedTotalBytes!
                                      : null,
                                ),
                              );
                            },
                          )
                        : _buildImagePlaceholder(primaryColor),
                  ),
                  // Badge Tipe Laporan (Hilang vs Ditemukan)
                  Positioned(
                    top: 12,
                    left: 12,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                      decoration: BoxDecoration(
                        color: primaryColor,
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.15),
                            blurRadius: 4,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            isLost ? Icons.search : Icons.check_circle_outline,
                            size: 14,
                            color: Colors.white,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            isLost ? 'BARANG HILANG' : 'BARANG DITEMUKAN',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 0.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  // Badge Status: [SELESAI] abu-abu atau AKTIF hijau (T14)
                  Positioned(
                    top: 12,
                    right: 12,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(
                        color: isCompleted ? Colors.grey.shade700 : const Color(0xFF2E7D32),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        isCompleted ? '[SELESAI]' : 'AKTIF',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ],
              ),

              // Konten Teks Laporan
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Kategori Chip
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: isCompleted ? Colors.grey.shade200 : badgeBg,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        report.category,
                        style: TextStyle(
                          color: isCompleted ? Colors.grey.shade600 : primaryColor,
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),

                    // Judul Barang
                    Text(
                      report.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        height: 1.3,
                        color: isCompleted ? Colors.grey.shade600 : Colors.black87,
                        decoration: isCompleted ? TextDecoration.lineThrough : null,
                        decorationColor: Colors.grey.shade500,
                      ),
                    ),
                    const SizedBox(height: 6),

                    // Deskripsi Singkat
                    Text(
                      report.description,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 13,
                        color: Colors.grey.shade600,
                        height: 1.3,
                      ),
                    ),
                    const SizedBox(height: 12),
                    const Divider(height: 1),
                    const SizedBox(height: 10),

                    // Lokasi dan Waktu
                    Row(
                      children: [
                        Icon(Icons.location_on_outlined, size: 16, color: Colors.grey.shade600),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            report.campusLocation,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(fontSize: 12, color: Colors.grey.shade700),
                          ),
                        ),
                        Icon(Icons.access_time, size: 14, color: Colors.grey.shade500),
                        const SizedBox(width: 4),
                        Text(
                          formattedDate,
                          style: TextStyle(fontSize: 11, color: Colors.grey.shade500),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildImagePlaceholder(Color tint) {
    return Container(
      color: tint.withValues(alpha: 0.08),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.image_not_supported_outlined, size: 48, color: tint.withValues(alpha: 0.4)),
            const SizedBox(height: 8),
            Text(
              'Foto barang belum tersedia',
              style: TextStyle(fontSize: 12, color: tint.withValues(alpha: 0.6)),
            ),
          ],
        ),
      ),
    );
  }
}
