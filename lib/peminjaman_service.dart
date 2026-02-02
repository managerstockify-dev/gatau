import 'package:supabase_flutter/supabase_flutter.dart';
import '../core/supabase_config.dart';

class PeminjamanService {
  final _supabase = SupabaseConfig.client;

  // Fetch semua users untuk dropdown
  Future<List<Map<String, dynamic>>> getUsers() async {
    try {
      final response = await _supabase
          .from('users')
          .select('id_user, username, class')
          .eq('status', true)
          .order('username');
      return List<Map<String, dynamic>>.from(response);
    } catch (e) {
      print('Error fetching users: $e');
      return [];
    }
  }

  // Fetch semua alat untuk dropdown
  Future<List<Map<String, dynamic>>> getAlat() async {
    try {
      final response = await _supabase
          .from('alat')
          .select('id_alat, nama_alat, stok_alat, kondisi_alat')
          .is_('deleted_at', null)
          .gt('stok_alat', 0)
          .order('nama_alat');
      return List<Map<String, dynamic>>.from(response);
    } catch (e) {
      print('Error fetching alat: $e');
      return [];
    }
  }

  // Search user by name (untuk autocomplete)
  Future<List<Map<String, dynamic>>> searchUsers(String query) async {
    try {
      final response = await _supabase
          .from('users')
          .select('id_user, username, class')
          .eq('status', true)
          .ilike('username', '%$query%')
          .limit(10);
      return List<Map<String, dynamic>>.from(response);
    } catch (e) {
      print('Error searching users: $e');
      return [];
    }
  }

  // Search alat by name (untuk autocomplete)
  Future<List<Map<String, dynamic>>> searchAlat(String query) async {
    try {
      final response = await _supabase
          .from('alat')
          .select('id_alat, nama_alat, stok_alat')
          .is_('deleted_at', null)
          .gt('stok_alat', 0)
          .ilike('nama_alat', '%$query%')
          .limit(10);
      return List<Map<String, dynamic>>.from(response);
    } catch (e) {
      print('Error searching alat: $e');
      return [];
    }
  }

  // Create peminjaman baru
  Future<bool> createPeminjaman({
    required String idUser,
    required String tingkatanKelas,
    required int idAlat,
    required int jumlah,
    required String tanggalPinjam,
    required String batasPengembalian,
  }) async {
    try {
      await _supabase.from('peminjaman').insert({
        'id_user': idUser,
        'tingkatan_kelas': tingkatanKelas,
        'id_alat': idAlat,
        'jumlah': jumlah,
        'tanggal_pinjam': tanggalPinjam,
        'batas_pengembalian': batasPengembalian,
        'status': 'diajukan',
      });
      return true;
    } catch (e) {
      print('Error creating peminjaman: $e');
      return false;
    }
  }

  // Update peminjaman
  Future<bool> updatePeminjaman({
    required int idPeminjaman,
    required String idUser,
    required String tingkatanKelas,
    required int idAlat,
    required int jumlah,
    required String tanggalPinjam,
    required String batasPengembalian,
  }) async {
    try {
      await _supabase
          .from('peminjaman')
          .update({
            'id_user': idUser,
            'tingkatan_kelas': tingkatanKelas,
            'id_alat': idAlat,
            'jumlah': jumlah,
            'tanggal_pinjam': tanggalPinjam,
            'batas_pengembalian': batasPengembalian,
          })
          .eq('id_peminjaman', idPeminjaman);
      return true;
    } catch (e) {
      print('Error updating peminjaman: $e');
      return false;
    }
  }

  // Delete peminjaman
  Future<bool> deletePeminjaman(int idPeminjaman) async {
    try {
      await _supabase
          .from('peminjaman')
          .delete()
          .eq('id_peminjaman', idPeminjaman);
      return true;
    } catch (e) {
      print('Error deleting peminjaman: $e');
      return false;
    }
  }

  // Get detail peminjaman
  Future<Map<String, dynamic>?> getDetailPeminjaman(int idPeminjaman) async {
    try {
      final response = await _supabase
          .from('peminjaman')
          .select('''
            *,
            users!peminjaman_id_user_fkey(username, class),
            alat!peminjaman_id_alat_fkey(nama_alat),
            users!peminjaman_disetujui_oleh_fkey(username)
          ''')
          .eq('id_peminjaman', idPeminjaman)
          .single();
      return response;
    } catch (e) {
      print('Error fetching detail: $e');
      return null;
    }
  }

  // Get list peminjaman dengan filter
  Future<List<Map<String, dynamic>>> getListPeminjaman({
    String? status,
  }) async {
    try {
      var query = _supabase
          .from('peminjaman')
          .select('''
            *,
            users!peminjaman_id_user_fkey(username),
            alat!peminjaman_id_alat_fkey(nama_alat)
          ''')
          .order('created_at', ascending: false);

      if (status != null) {
        query = query.eq('status', status);
      }

      final response = await query;
      return List<Map<String, dynamic>>.from(response);
    } catch (e) {
      print('Error fetching peminjaman list: $e');
      return [];
    }
  }
}
