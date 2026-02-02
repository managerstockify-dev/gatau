import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
// Import your models
import 'package:inventory_alat/models/models.dart';

class RiwayatPage extends StatefulWidget {
  const RiwayatPage({super.key});

  @override
  State<RiwayatPage> createState() => _RiwayatPageState();
}

class _RiwayatPageState extends State<RiwayatPage> {
  List<LogAktivitas> logList = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadLogData();
  }

  Future<void> _loadLogData() async {
    setState(() => isLoading = true);
    
    try {
      // TODO: Replace with your actual API call
      // Example: final response = await Supabase.instance.client
      //   .from('log_aktifitas')
      //   .select('*, user:users(*)')
      //   .order('created_at', ascending: false);
      
      // For now, using dummy data
      await Future.delayed(const Duration(seconds: 1));
      
      // Dummy data - replace with actual API response parsing
      final dummyData = [
        {
          'id_aktifitas': 1,
          'id_user': '123',
          'aksi': 'Melakukan verifikasi pengembalian alat ID #1LT001',
          'created_at': DateTime.now().subtract(const Duration(minutes: 2)).toIso8601String(),
          'user': {
            'id_user': '123',
            'username': 'Admin Bengkel',
            'role': 'admin',
            'status': true,
            'created_at': DateTime.now().toIso8601String(),
            'updated_at': DateTime.now().toIso8601String(),
          }
        },
        {
          'id_aktifitas': 2,
          'id_user': '123',
          'aksi': 'Menyetujui peminjaman alat Mesin Las oleh Ahmad',
          'created_at': DateTime.now().subtract(const Duration(hours: 1)).toIso8601String(),
          'user': {
            'id_user': '123',
            'username': 'Admin Bengkel',
            'role': 'admin',
            'status': true,
            'created_at': DateTime.now().toIso8601String(),
            'updated_at': DateTime.now().toIso8601String(),
          }
        },
        {
          'id_aktifitas': 3,
          'id_user': '456',
          'aksi': 'Menambahkan alat baru: Bor Listrik',
          'created_at': DateTime.now().subtract(const Duration(hours: 3)).toIso8601String(),
          'user': {
            'id_user': '456',
            'username': 'Petugas Gudang',
            'role': 'petugas',
            'status': true,
            'created_at': DateTime.now().toIso8601String(),
            'updated_at': DateTime.now().toIso8601String(),
          }
        },
      ];
      
      setState(() {
        logList = dummyData.map((json) => LogAktivitas.fromJson(json)).toList();
        isLoading = false;
      });
      
    } catch (e) {
      print('Error loading log data: $e');
      setState(() => isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      body: Column(
        children: [
          Expanded(
            child: RefreshIndicator(
              onRefresh: _loadLogData,
              child: ListView(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                children: [
                  const SizedBox(height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        "Log Aktivitas",
                        style: GoogleFonts.poppins(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                          color: Colors.black,
                        ),
                      ),
                      if (logList.isNotEmpty)
                        Text(
                          "${logList.length} aktivitas",
                          style: GoogleFonts.poppins(
                            fontSize: 12,
                            color: Colors.grey,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  
                  // Loading indicator
                  if (isLoading)
                    Center(
                      child: Padding(
                        padding: const EdgeInsets.all(40),
                        child: CircularProgressIndicator(
                          color: Colors.blue,
                        ),
                      ),
                    )
                  
                  // Empty state
                  else if (logList.isEmpty)
                    Center(
                      child: Padding(
                        padding: const EdgeInsets.all(40),
                        child: Column(
                          children: [
                            Icon(
                              Icons.history,
                              size: 64,
                              color: Colors.grey.shade300,
                            ),
                            const SizedBox(height: 16),
                            Text(
                              "Belum ada aktivitas",
                              style: GoogleFonts.poppins(
                                fontSize: 14,
                                color: Colors.grey,
                              ),
                            ),
                          ],
                        ),
                      ),
                    )
                  
                  // Log list
                  else
                    ...logList.map((log) => _buildLogCard(log)).toList(),
                  
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLogCard(LogAktivitas log) {
    return Container(
      margin: const EdgeInsets.only(bottom: 15),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(25),
        border: Border.all(color: Colors.grey.shade200),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Row(
                  children: [
                    // User role icon
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: _getRoleColor(log.user?.role).withOpacity(0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Icon(
                        _getRoleIcon(log.user?.role),
                        size: 16,
                        color: _getRoleColor(log.user?.role),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        log.user?.username ?? 'Unknown User',
                        style: GoogleFonts.poppins(
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
              Text(
                log.getTimeAgo(),
                style: GoogleFonts.poppins(
                  fontSize: 10,
                  color: Colors.grey,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            log.aksi,
            style: GoogleFonts.poppins(
              fontSize: 12,
              color: Colors.grey.shade600,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }

  Color _getRoleColor(UserRole? role) {
    switch (role) {
      case UserRole.admin:
        return Colors.red;
      case UserRole.petugas:
        return Colors.blue;
      case UserRole.peminjam:
        return Colors.green;
      default:
        return Colors.grey;
    }
  }

  IconData _getRoleIcon(UserRole? role) {
    switch (role) {
      case UserRole.admin:
        return Icons.admin_panel_settings;
      case UserRole.petugas:
        return Icons.work;
      case UserRole.peminjam:
        return Icons.person;
      default:
        return Icons.person_outline;
    }
  }
}
