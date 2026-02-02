import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:inventory_alat/admin/component/header.dart';
import 'package:inventory_alat/admin/component/navbar.dart';
import 'package:inventory_alat/colors.dart';

class DetailAlatPage extends StatefulWidget {
  final Map<String, dynamic> alatData;
  const DetailAlatPage({super.key, required this.alatData});

  @override
  State<DetailAlatPage> createState() => _DetailAlatPageState();
}

class _DetailAlatPageState extends State<DetailAlatPage> {
  @override
  Widget build(BuildContext context) {
    final alat = widget.alatData;
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      body: SingleChildScrollView(
        child: Column(
          children: [
            const CustomHeader(),
            Padding(
              padding: const EdgeInsets.all(25),
              child: Column(
                children: [
                  Row(
                    children: [
                      IconButton(
                        onPressed: () => Navigator.pop(context),
                        icon: const Icon(Icons.arrow_back),
                        style: IconButton.styleFrom(backgroundColor: Colors.white),
                      ),
                      const SizedBox(width: 10),
                      Text("Detail Alat", style: GoogleFonts.poppins(fontSize: 20, fontWeight: FontWeight.bold)),
                    ],
                  ),
                  const SizedBox(height: 25),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(30),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(30),
                      boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 20)],
                    ),
                    child: Column(
                      children: [
                        // DIPERBAIKI: CircleAvatar dengan gambar dari Supabase
                        _buildCircleAvatar(alat),
                        const SizedBox(height: 20),
                        Text(alat['nama_alat'] ?? 'Unknown Alat', 
                            style: GoogleFonts.poppins(fontSize: 22, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 10),
                        _buildTag((alat['kondisi_alat'] ?? '').toUpperCase()),
                        const SizedBox(height: 30),
                        
                        // Alat details grid
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceAround,
                          children: [
                            _detailItem("KATEGORI", alat['kategori']?['nama_kategori'] ?? '-'),
                            _detailItem("STOK", "${alat['stok_alat'] ?? 0} Unit"),
                          ],
                        ),
                        const SizedBox(height: 20),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceAround,
                          children: [
                            _detailItem("KONDISI", (alat['kondisi_alat'] ?? '').toUpperCase()),
                            _detailItem("DIBUAT", alat['created_at']?.toString().split('T').first ?? '-'),
                          ],
                        ),
                        const SizedBox(height: 30),
                        
                        // Description section
                        Align(
                          alignment: Alignment.centerLeft,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text("Deskripsi", 
                                  style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.bold)),
                              const SizedBox(height: 10),
                              Container(
                                padding: const EdgeInsets.all(15),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFF1F4F8),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Text(
                                  alat['deskripsi'] ?? '-',
                                  style: GoogleFonts.poppins(fontSize: 14, color: Colors.black87),
                                ),
                              ),
                            ],
                          ),
                        ),
                        
                        const SizedBox(height: 30),
                        _actionButtons(),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: CustomNavbar(
        selectedIndex: 1,
        onItemTapped: (index) {
          Navigator.pop(context); 
        },
      ),
    );
  }

  // DIPERBAIKI: Widget untuk menampilkan CircleAvatar dengan gambar
  Widget _buildCircleAvatar(Map<String, dynamic> alat) {
    final imageUrl = alat['gambar']?.toString();
    final namaAlat = alat['nama_alat'] ?? '?';
    
    // Cek apakah ada URL gambar dan valid
    final hasValidImage = imageUrl != null && 
                          imageUrl.isNotEmpty && 
                          imageUrl.startsWith('http');

    if (hasValidImage) {
      return CircleAvatar(
        radius: 45,
        backgroundColor: const Color(0xFFE8EEF5),
        backgroundImage: NetworkImage(imageUrl),
        onBackgroundImageError: (exception, stackTrace) {
          // Jika error loading gambar, akan fallback ke child
          print('Error loading image: $exception');
        },
        child: null, // Tidak perlu child jika gambar berhasil load
      );
    } else {
      // Fallback ke huruf awal jika tidak ada gambar
      return CircleAvatar(
        radius: 45,
        backgroundColor: const Color(0xFFE8EEF5),
        child: Text(
          namaAlat.length >= 2 
              ? namaAlat.substring(0, 2).toUpperCase() 
              : namaAlat[0].toUpperCase(), 
          style: const TextStyle(
            fontSize: 32, 
            fontWeight: FontWeight.bold, 
            color: Color(0xFF3B71B9),
          ),
        ),
      );
    }
  }

  Widget _buildTag(String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 5),
      decoration: BoxDecoration(
          color: const Color(0xFFE8EEF5), 
          borderRadius: BorderRadius.circular(10)),
      child: Text(text, 
          style: const TextStyle(color: Color(0xFF3B71B9), fontSize: 10, fontWeight: FontWeight.bold)),
    );
  }

  Widget _detailItem(String label, String value) {
    return Column(
      children: [
        Text(label, 
            style: const TextStyle(fontSize: 10, color: Colors.grey, fontWeight: FontWeight.bold)),
        Text(value, 
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.black)),
      ],
    );
  }

  Widget _actionButtons() {
    return Row(
      children: [
        Expanded(
          child: ElevatedButton(
            onPressed: () {
              // Navigate back to edit form
              Navigator.pop(context);
              // This would typically trigger an edit action
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFF1F4F8),
              foregroundColor: Colors.black,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            child: const Text("EDIT DATA"),
          ),
        ),
        const SizedBox(width: 10),
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
              color: Colors.red.withOpacity(0.1), 
              borderRadius: BorderRadius.circular(12)),
          child: const Icon(Icons.delete_outline, color: Colors.red),
        )
      ],
    );
  }
}
