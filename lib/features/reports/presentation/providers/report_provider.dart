import 'package:flutter/foundation.dart';
import '../../data/models/report_model.dart';
import '../../data/repositories/report_repository.dart';

class ReportProvider extends ChangeNotifier {
  final ReportRepository _repository;

  ReportProvider({ReportRepository? repository})
      : _repository = repository ?? ReportRepository();

  List<ReportModel> _reports = [];
  bool _isLoading = false;
  String? _errorMessage;
  String _selectedType = 'lost'; // 'lost' atau 'found'
  String _selectedCategory = 'Semua';
  String _searchQuery = '';

  List<ReportModel> get reports => _reports;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  String get selectedType => _selectedType;
  String get selectedCategory => _selectedCategory;
  String get searchQuery => _searchQuery;

  /// Kategori yang tersedia di aplikasi
  static const List<String> categories = [
    'Semua',
    'Elektronik',
    'Kartu/Dompet',
    'Kunci',
    'Dokumen',
    'Lainnya',
  ];

  /// Daftar laporan yang telah difilter berdasarkan tipe, kategori, dan kata kunci pencarian
  List<ReportModel> get filteredReports {
    final query = _searchQuery.trim().toLowerCase();
    final category = _selectedCategory.trim().toLowerCase();

    return _reports.where((report) {
      // 1. Filter Tipe (Lost vs Found)
      final matchesType = report.type == _selectedType;
      if (!matchesType) return false;

      // 2. Filter Kategori
      final matchesCategory = _selectedCategory == 'Semua' ||
          report.category.toLowerCase() == category;
      if (!matchesCategory) return false;

      // 3. Pencarian Kata Kunci Case-Insensitive (Judul, Deskripsi, Lokasi Kampus, Kategori)
      if (query.isEmpty) return true;

      final titleMatch = report.title.toLowerCase().contains(query);
      final descMatch = report.description.toLowerCase().contains(query);
      final locationMatch = report.campusLocation.toLowerCase().contains(query);
      final categoryMatch = report.category.toLowerCase().contains(query);

      return titleMatch || descMatch || locationMatch || categoryMatch;
    }).toList();
  }

  /// Ganti jenis laporan aktif (Barang Hilang vs Barang Ditemukan)
  void setSelectedType(String type) {
    if (_selectedType != type) {
      _selectedType = type;
      notifyListeners();
    }
  }

  /// Ganti kategori laporan yang dipilih
  void setSelectedCategory(String category) {
    if (_selectedCategory != category) {
      _selectedCategory = category;
      notifyListeners();
    }
  }

  /// Update kata kunci pencarian
  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  /// Bersihkan kata kunci pencarian
  void clearSearch() {
    if (_searchQuery.isNotEmpty) {
      _searchQuery = '';
      notifyListeners();
    }
  }

  /// Reset semua filter ke default
  void resetFilter() {
    _selectedCategory = 'Semua';
    _searchQuery = '';
    notifyListeners();
  }

  /// Mengambil data laporan dari repository
  Future<void> fetchReports() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final data = await _repository.getReports();
      _reports = data;
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      _errorMessage = 'Koneksi internet terputus atau server tidak dapat dijangkau.';
      notifyListeners();
    }
  }
}
