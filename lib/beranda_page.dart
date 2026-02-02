import 'package:flutter/material.dart';
import 'package:inventory_alat/admin/component/navbar.dart';
import 'package:inventory_alat/admin/component/stat_card.dart';
import 'package:inventory_alat/admin/component/activity_card.dart';
import 'package:inventory_alat/admin/component/header.dart';
import 'package:inventory_alat/admin/screen/admin.dart';
import 'package:inventory_alat/admin/screen/admin/transaksi/transaksi.dart';
import 'package:inventory_alat/admin/screen/log_aktivitas.dart';
import 'package:inventory_alat/colors.dart';
import 'package:google_fonts/google_fonts.dart';
// Import your models
import 'package:inventory_alat/models/models.dart';

class BerandaPage extends StatefulWidget {
  const BerandaPage({super.key});

  @override
  State<BerandaPage> createState() => _BerandaPageState();
}

class _BerandaPageState extends State<BerandaPage> {
  int _currentIndex = 0;
  DashboardStats? dashboardStats;
  List<LogAktivitas> recentActivities = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadDashboardData();
  }

  Future<void> _loadDashboardData() async {
    setState(() => isLoading = true);
    
    try {
      // TODO: Replace with your actual API calls
      // Example using Supabase:
      // 
      // final userCount = await Supabase.instance.client
      //   .from('users')
      //   .select('id_user')
      //   .count();
      //
      // final alatCount = await Supabase.instance.client
      //   .from('alat')
      //   .select('id_alat')
      //   .is_('deleted_at', null)
      //   .count();
      //
      // final transaksiCount = await Supabase.instance.client
      //   .from('peminjaman')
      //   .select('id_peminjaman')
      //   .count();
      //
      // final kategoriCount = await Supabase.instance.client
      //   .from('kategori')
      //   .select('id_kategori')
      //   .count();
      //
      // final recentLogs = await Supabase.instance.client
      //   .from('log_aktifitas')
      //   .select('*, user:users(*)')
      //   .order('created_at', ascending: false)
      //   .limit(5);
      
      // Dummy data for demonstration
      await Future.delayed(const Duration(seconds: 1));
      
      setState(() {
        dashboardStats = DashboardStats(
          totalUsers: 110,
          totalAlat: 95,
          totalTransaksi: 360,
          totalKategori: 9,
          peminjamanAktif: 23,
          peminjamanTerlambat: 5,
        );
        
        // Parse recent activities
        final dummyLogs = [
          {
            'id_aktifitas': 1,
            'id_user': '123',
            'aksi': 'Verifikasi pengembalian alat #1LT001',
            'created_at': DateTime.now().subtract(const Duration(minutes: 5)).toIso8601String(),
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
            'id_user': '456',
            'aksi': 'Peminjaman baru: Mesin Las',
            'created_at': DateTime.now().subtract(const Duration(hours: 1)).toIso8601String(),
            'user': {
              'id_user': '456',
              'username': 'Ahmad S.',
              'role': 'peminjam',
              'status': true,
              'created_at': DateTime.now().toIso8601String(),
              'updated_at': DateTime.now().toIso8601String(),
            }
          },
        ];
        
        recentActivities = dummyLogs.map((json) => LogAktivitas.fromJson(json)).toList();
        isLoading = false;
      });
      
    } catch (e) {
      print('Error loading dashboard data: $e');
      setState(() => isLoading = false);
    }
  }

  Widget _buildBody() {
    switch (_currentIndex) {
      case 0:
        return _buildMainContent();
      case 1:
        return const AdminPage();
      case 2:
        return const Transaksi();
      case 3:
        return const RiwayatPage();
      default:
        return _buildMainContent();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFBFBFB),
      bottomNavigationBar: CustomNavbar(
        selectedIndex: _currentIndex,
        onItemTapped: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
      ),
      body: Column(
        children: [
          const CustomHeader(),
          Expanded(
            child: _buildBody(),
          ),
        ],
      ),
    );
  }

  Widget _buildMainContent() {
    return RefreshIndicator(
      onRefresh: _loadDashboardData,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 25),
            Row(
              children: [
                Icon(Icons.grid_view_rounded, color: AppColors.selly, size: 28),
                const SizedBox(width: 10),
                Text(
                  "Sistem",
                  style: GoogleFonts.poppins(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            
            // Stats Grid
            if (isLoading)
              Center(
                child: Padding(
                  padding: const EdgeInsets.all(40),
                  child: CircularProgressIndicator(color: AppColors.selly),
                ),
              )
            else if (dashboardStats != null)
              GridView.count(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisCount: 2,
                childAspectRatio: 1.4,
                mainAxisSpacing: 15,
                crossAxisSpacing: 15,
                children: [
                  StatCard(
                    title: "USER",
                    value: "${dashboardStats!.totalUsers}",
                    icon: Icons.people_alt_rounded,
                    color: const Color(0xFF4C73B3),
                  ),
                  StatCard(
                    title: "ALAT",
                    value: "${dashboardStats!.totalAlat}",
                    icon: Icons.build_rounded,
                    color: const Color(0xFF8B6DF0),
                  ),
                  StatCard(
                    title: "TRANSAKSI",
                    value: "${dashboardStats!.totalTransaksi}",
                    icon: Icons.swap_horiz_rounded,
                    color: Colors.orange,
                  ),
                  StatCard(
                    title: "KATEGORI",
                    value: "${dashboardStats!.totalKategori}",
                    icon: Icons.local_offer,
                    color: const Color(0xFF27AE60),
                  ),
                ],
              ),
            
            const SizedBox(height: 25),
            
            // Recent Activities Section
            if (!isLoading) ...[
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    "Aktivitas Terbaru",
                    style: GoogleFonts.poppins(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  TextButton(
                    onPressed: () {
                      setState(() => _currentIndex = 3);
                    },
                    child: Text(
                      "Lihat Semua",
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        color: AppColors.selly,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              
              if (recentActivities.isEmpty)
                Container(
                  padding: const EdgeInsets.all(30),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Center(
                    child: Text(
                      "Belum ada aktivitas",
                      style: GoogleFonts.poppins(
                        fontSize: 14,
                        color: Colors.grey,
                      ),
                    ),
                  ),
                )
              else
                ...recentActivities.map((log) => _buildActivityItem(log)).toList(),
            ],
            
            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }

  Widget _buildActivityItem(LogAktivitas log) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: Colors.grey.shade100),
      ),
      child: Row(
        children: [
          // Icon
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.blue.withOpacity(0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(
              Icons.history,
              size: 20,
              color: Colors.blue,
            ),
          ),
          const SizedBox(width: 12),
          
          // Content
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  log.user?.username ?? 'Unknown User',
                  style: GoogleFonts.poppins(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  log.aksi,
                  style: GoogleFonts.poppins(
                    fontSize: 11,
                    color: Colors.grey.shade600,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          
          // Time
          Text(
            log.getTimeAgo(),
            style: GoogleFonts.poppins(
              fontSize: 9,
              color: Colors.grey,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}
