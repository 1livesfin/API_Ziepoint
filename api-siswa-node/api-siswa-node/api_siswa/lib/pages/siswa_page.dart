import 'package:flutter/material.dart';
import '../models/siswa.dart';
import 'package:api_siswa/services/api_services.dart';

class SiswaPage extends StatefulWidget {
  const SiswaPage({super.key});

  @override
  State<SiswaPage> createState() => _SiswaPageState();
}

class _SiswaPageState extends State<SiswaPage> {
  List<Siswa> _siswaList = [];
  bool _isLoading = true;

  // 🎨 Warna Hijau Pastel
  static const Color pastelGreen = Color(0xFFA8E6CF);
  static const Color mintGreen = Color(0xFF56C596);
  static const Color darkMint = Color(0xFF379683);
  static const Color lightBackground = Color(0xFFF0FFF7);

  @override
  void initState() {
    super.initState();
    _loadSiswa();
  }

  Future<void> _loadSiswa() async {
    setState(() => _isLoading = true);
    try {
      final data = await ApiService.getSiswa();
      setState(() {
        _siswaList = data;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      _showSnackBar('Gagal memuat data: $e');
    }
  }

  void _showSnackBar(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: darkMint,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    );
  }

  String _getInitial(String name) {
    return name.isNotEmpty ? name[0].toUpperCase() : '?';
  }

  void _showForm({Siswa? siswa}) {
    final namaCtrl = TextEditingController(text: siswa?.nama ?? '');
    final kelasCtrl = TextEditingController(text: siswa?.kelas ?? '');
    final nisCtrl = TextEditingController(text: siswa?.nis ?? '');

    showDialog(
      context: context,
      builder: (_) => Dialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  siswa == null ? 'Tambah Siswa' : 'Edit Siswa',
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: darkMint,
                  ),
                ),
                const SizedBox(height: 20),
                TextField(
                  controller: namaCtrl,
                  decoration: InputDecoration(
                    labelText: 'Nama',
                    prefixIcon: const Icon(Icons.person, color: darkMint),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: mintGreen),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: kelasCtrl,
                  decoration: InputDecoration(
                    labelText: 'Kelas',
                    prefixIcon: const Icon(Icons.class_, color: darkMint),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: mintGreen),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: nisCtrl,
                  decoration: InputDecoration(
                    labelText: 'NIS',
                    prefixIcon: const Icon(Icons.badge, color: darkMint),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: mintGreen),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('Batal',
                          style: TextStyle(color: Colors.grey)),
                    ),
                    const SizedBox(width: 8),
                    ElevatedButton.icon(
                      onPressed: () async {
                        final data = Siswa(
                          nama: namaCtrl.text.trim(),
                          kelas: kelasCtrl.text.trim(),
                          nis: nisCtrl.text.trim(),
                        );

                        try {
                          if (siswa == null) {
                            await ApiService.addSiswa(data);
                            _showSnackBar('Data berhasil ditambahkan!');
                          } else {
                            await ApiService.updateSiswa(
                                siswa.id!, data);
                            _showSnackBar('Data berhasil diperbarui!');
                          }
                          Navigator.pop(context);
                          _loadSiswa();
                        } catch (e) {
                          _showSnackBar('Error: $e');
                        }
                      },
                      icon: const Icon(Icons.save, color: Colors.white),
                      label: Text(
                        siswa == null ? 'Simpan' : 'Update',
                        style: const TextStyle(color: Colors.white),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: mintGreen,
                        padding: const EdgeInsets.symmetric(
                            horizontal: 20, vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ],
                )
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _deleteSiswa(int id) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        title: const Text('Hapus Siswa'),
        content: const Text('Yakin ingin menghapus data ini?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.redAccent,
            ),
            onPressed: () => Navigator.pop(context, true),
            icon: const Icon(Icons.delete, color: Colors.white),
            label: const Text('Hapus',
                style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await ApiService.deleteSiswa(id);
      _showSnackBar('Data berhasil dihapus!');
      _loadSiswa();
    }
  }

  Widget _buildEmptyState() {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.school, size: 80, color: darkMint),
          SizedBox(height: 16),
          Text(
            'Belum ada data siswa',
            style: TextStyle(fontSize: 18, color: darkMint),
          ),
        ],
      ),
    );
  }

  Widget _buildCard(Siswa s) {
    return Card(
      color: Colors.white,
      elevation: 3,
      margin: const EdgeInsets.symmetric(vertical: 6),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: ListTile(
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: CircleAvatar(
          radius: 26,
          backgroundColor: pastelGreen,
          foregroundColor: darkMint,
          child: Text(
            _getInitial(s.nama),
            style: const TextStyle(
                fontSize: 18, fontWeight: FontWeight.bold),
          ),
        ),
        title: Text(
          s.nama,
          style: const TextStyle(
              fontWeight: FontWeight.bold, fontSize: 16),
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 4),
          child: Text('Kelas: ${s.kelas} • NIS: ${s.nis}'),
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              icon: const Icon(Icons.edit, color: darkMint),
              onPressed: () => _showForm(siswa: s),
            ),
            IconButton(
              icon: const Icon(Icons.delete, color: Colors.redAccent),
              onPressed: () => _deleteSiswa(s.id!),
            ),
          ],
        ),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      title: const Text('Data Siswa'),
      centerTitle: true,
      elevation: 0,
      backgroundColor: Colors.transparent,
      flexibleSpace: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [pastelGreen, mintGreen],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
      ),
      actions: [
        IconButton(
          icon: const Icon(Icons.refresh),
          onPressed: _loadSiswa,
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: lightBackground,
      appBar: _buildAppBar(),
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 300),
        child: _isLoading
            ? const Center(
                child: CircularProgressIndicator(color: mintGreen))
            : _siswaList.isEmpty
                ? _buildEmptyState()
                : ListView.builder(
                    padding: const EdgeInsets.all(12),
                    itemCount: _siswaList.length,
                    itemBuilder: (_, i) =>
                        _buildCard(_siswaList[i]),
                  ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showForm(),
        backgroundColor: mintGreen,
        icon: const Icon(Icons.add, color: Colors.white),
        label: const Text('Tambah',
            style: TextStyle(color: Colors.white)),
      ),
    );
  }
}