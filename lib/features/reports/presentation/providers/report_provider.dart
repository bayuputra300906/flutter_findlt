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

  /// Daftar laporan yang telah difilter berdasarkan tab aktif (Hilang vs Ditemukan)
  List<ReportModel> get filteredReports {
    return _reports.where((report) {
      final matchesType = report.type == _selectedType;
      final matchesCategory = _selectedCategory == 'Semua' ||
          report.category.toLowerCase() == _selectedCategory.toLowerCase();
      final matchesQuery = _searchQuery.isEmpty ||
          report.title.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          report.description.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          report.campusLocation.toLowerCase().contains(_searchQuery.toLowerCase());
      return matchesType && matchesCategory && matchesQuery;
    }).toList();
  }

  /// Ganti jenis laporan aktif (Barang Hilang vs Barang Ditemukan)
  void setSelectedType(String type) {
    if (_selectedType != type) {
      _selectedType = type;
      notifyListeners();
    }
  }

  /// Ganti kategori laporan
  void setSelectedCategory(String category) {
    if (_selectedCategory != category) {
      _selectedCategory = category;
      notifyListeners();
    }
  }

  /// Update query pencarian
  void setSearchQuery(String query) {
    _searchQuery = query;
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
