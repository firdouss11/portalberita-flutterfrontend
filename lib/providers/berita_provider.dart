import 'package:flutter/material.dart';
import '../models/berita.dart';
import '../services/api_service.dart';

class BeritaProvider extends ChangeNotifier {
  List<Berita> _beritaList = [];
  Berita? _selectedBerita;
  bool _isLoading = false;
  String? _error;
  int _currentPage = 1;
  int _lastPage = 1;

  List<Berita> get beritaList => _beritaList;
  Berita? get selectedBerita => _selectedBerita;
  bool get isLoading => _isLoading;
  String? get error => _error;
  int get currentPage => _currentPage;
  int get lastPage => _lastPage;

  Future<void> getBerita({int page = 1}) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    final result = await ApiService.getBerita(page: page);

    if (result['success']) {
      _beritaList = result['data'];
      _currentPage = result['pagination']['current_page'];
      _lastPage = result['pagination']['last_page'];
      _isLoading = false;
      notifyListeners();
    } else {
      _error = result['message'];
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> getBeritaById(int id) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    final result = await ApiService.getBeritaById(id);

    if (result['success']) {
      _selectedBerita = result['data'];
      _isLoading = false;
      notifyListeners();
    } else {
      _error = result['message'];
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> createBerita({
    required String judul,
    required String isi,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    final result = await ApiService.createBerita(judul: judul, isi: isi);

    if (result['success']) {
      _beritaList.insert(0, result['data']);
      _isLoading = false;
      notifyListeners();
      return true;
    } else {
      _error = result['message'];
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> deleteBerita(int id) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    final result = await ApiService.deleteBerita(id);

    if (result['success']) {
      _beritaList.removeWhere((berita) => berita.id == id);
      _isLoading = false;
      notifyListeners();
      return true;
    } else {
      _error = result['message'];
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> addKomentar({required int beritaId, required String isi}) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    final result = await ApiService.addKomentar(beritaId: beritaId, isi: isi);

    if (result['success']) {
      // Refresh the selected berita to get updated comments
      await getBeritaById(beritaId);
      _isLoading = false;
      notifyListeners();
      return true;
    } else {
      _error = result['message'];
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> deleteKomentar({
    required int beritaId,
    required int komentarId,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    final result = await ApiService.deleteKomentar(
      beritaId: beritaId,
      komentarId: komentarId,
    );

    if (result['success']) {
      // Refresh the selected berita to get updated comments
      await getBeritaById(beritaId);
      _isLoading = false;
      notifyListeners();
      return true;
    } else {
      _error = result['message'];
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<void> nextPage() async {
    if (_currentPage < _lastPage) {
      await getBerita(page: _currentPage + 1);
    }
  }

  Future<void> previousPage() async {
    if (_currentPage > 1) {
      await getBerita(page: _currentPage - 1);
    }
  }
}
