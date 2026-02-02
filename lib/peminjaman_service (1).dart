// ============================================================================
// PEMINJAM SERVICE - Supabase Integration
// ============================================================================

import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:inventory_alat/peminjam/models/peminjam_models.dart';

class PeminjamanService {
  final _supabase = Supabase.instance.client;

  // Get current user ID
  String? get currentUserId => _supabase.auth.currentUser?.id;

  // ============================================================================
  // ALAT OPERATIONS
  // ============================================================================

  /// Get all available alat (for browsing)
  Future<List<Alat>> getAllAlat() async {
    try {
      final response = await _supabase
          .from('alat')
          .select('''
            id_alat,
            nama_alat,
            stok_alat,
            kondisi_alat,
            deskripsi,
            gambar,
            id_kategori,
            kategori(id_kategori, nama_kategori)
          ''')
          .is_('deleted_at', null)
          .order('nama_alat');

      return (response as List)
          .map((json) => Alat.fromJson(json))
          .where((alat) => alat.stokAlat > 0) // Only show available items
          .toList();
    } catch (e) {
      print('Error fetching alat: $e');
      rethrow;
    }
  }

  /// Search alat by name
  Future<List<Alat>> searchAlat(String query) async {
    try {
      final response = await _supabase
          .from('alat')
          .select('''
            id_alat,
            nama_alat,
            stok_alat,
            kondisi_alat,
            deskripsi,
            gambar,
            id_kategori,
            kategori(id_kategori, nama_kategori)
          ''')
          .is_('deleted_at', null)
          .ilike('nama_alat', '%$query%')
          .order('nama_alat');

      return (response as List)
          .map((json) => Alat.fromJson(json))
          .where((alat) => alat.stokAlat > 0)
          .toList();
    } catch (e) {
      print('Error searching alat: $e');
      rethrow;
    }
  }

  /// Get alat by category
  Future<List<Alat>> getAlatByKategori(int kategoriId) async {
    try {
      final response = await _supabase
          .from('alat')
          .select('''
            id_alat,
            nama_alat,
            stok_alat,
            kondisi_alat,
            deskripsi,
            gambar,
            id_kategori,
            kategori(id_kategori, nama_kategori)
          ''')
          .is_('deleted_at', null)
          .eq('id_kategori', kategoriId)
          .order('nama_alat');

      return (response as List)
          .map((json) => Alat.fromJson(json))
          .where((alat) => alat.stokAlat > 0)
          .toList();
    } catch (e) {
      print('Error fetching alat by kategori: $e');
      rethrow;
    }
  }

  // ============================================================================
  // KATEGORI OPERATIONS
  // ============================================================================

  /// Get all categories
  Future<List<Kategori>> getAllKategori() async {
    try {
      final response = await _supabase
          .from('kategori')
          .select()
          .order('nama_kategori');

      return (response as List)
          .map((json) => Kategori.fromJson(json))
          .toList();
    } catch (e) {
      print('Error fetching kategori: $e');
      rethrow;
    }
  }

  // ============================================================================
  // PEMINJAMAN OPERATIONS
  // ============================================================================

  /// Create new peminjaman (checkout cart)
  Future<void> createPeminjaman({
    required List<KeranjangItem> items,
    required DateTime batasPengembalian,
  }) async {
    try {
      final userId = currentUserId;
      if (userId == null) {
        throw Exception('User not logged in');
      }

      // Get user class
      final userResponse = await _supabase
          .from('users')
          .select('class')
          .eq('id_user', userId)
          .single();

      final userClass = userResponse['class'];

      // Create peminjaman for each item in cart
      for (var item in items) {
        await _supabase.from('peminjaman').insert({
          'id_user': userId,
          'id_alat': item.alat.idAlat,
          'jumlah': item.jumlah,
          'tingkatan_kelas': userClass,
          'tanggal_pinjam': DateTime.now().toIso8601String().split('T')[0],
          'batas_pengembalian': batasPengembalian.toIso8601String().split('T')[0],
          'status': 'diajukan',
          'created_at': DateTime.now().toIso8601String(),
          'updated_at': DateTime.now().toIso8601String(),
        });

        // Create log activity
        await _supabase.from('log_aktifitas').insert({
          'id_user': userId,
          'aksi': 'Mengajukan peminjaman ${item.alat.namaAlat} (${item.jumlah} unit)',
          'created_at': DateTime.now().toIso8601String(),
        });
      }
    } catch (e) {
      print('Error creating peminjaman: $e');
      rethrow;
    }
  }

  /// Get user's peminjaman history
  Future<List<PeminjamanItem>> getUserPeminjaman() async {
    try {
      final userId = currentUserId;
      if (userId == null) {
        throw Exception('User not logged in');
      }

      final response = await _supabase
          .from('peminjaman')
          .select('''
            id_peminjaman,
            tanggal_pinjam,
            batas_pengembalian,
            status,
            jumlah,
            alat(
              nama_alat,
              gambar,
              kategori(nama_kategori)
            )
          ''')
          .eq('id_user', userId)
          .order('created_at', ascending: false);

      return (response as List)
          .map((json) => PeminjamanItem.fromJson(json))
          .toList();
    } catch (e) {
      print('Error fetching user peminjaman: $e');
      rethrow;
    }
  }

  /// Get active peminjaman count
  Future<int> getActivePeminjamanCount() async {
    try {
      final userId = currentUserId;
      if (userId == null) return 0;

      final response = await _supabase
          .from('peminjaman')
          .select('id_peminjaman', const FetchOptions(count: CountOption.exact))
          .eq('id_user', userId)
          .eq('status', 'disetujui');

      return response.count ?? 0;
    } catch (e) {
      print('Error counting active peminjaman: $e');
      return 0;
    }
  }

  // ============================================================================
  // USER PROFILE
  // ============================================================================

  /// Get current user profile
  Future<Map<String, dynamic>?> getUserProfile() async {
    try {
      final userId = currentUserId;
      if (userId == null) return null;

      final response = await _supabase
          .from('users')
          .select('username, class, role')
          .eq('id_user', userId)
          .single();

      return response;
    } catch (e) {
      print('Error fetching user profile: $e');
      return null;
    }
  }

  // ============================================================================
  // RECENT SEARCHES (Local Storage)
  // ============================================================================

  List<String> _recentSearches = [];

  void addRecentSearch(String query) {
    if (query.isEmpty) return;
    
    // Remove if already exists
    _recentSearches.remove(query);
    
    // Add to beginning
    _recentSearches.insert(0, query);
    
    // Keep only last 10
    if (_recentSearches.length > 10) {
      _recentSearches = _recentSearches.sublist(0, 10);
    }
  }

  List<String> getRecentSearches() {
    return List.from(_recentSearches);
  }

  void clearRecentSearches() {
    _recentSearches.clear();
  }
}
