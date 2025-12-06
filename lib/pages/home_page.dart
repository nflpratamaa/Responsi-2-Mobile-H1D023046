import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/komputer.dart';
import '../services/api_service.dart';
import 'komputer_form_page.dart';
import 'login_page.dart';

// Halaman Home - Menampilkan list inventaris komputer
// Fitur: READ (tampilkan data), navigasi ke CREATE, UPDATE, DELETE
class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  // List untuk menyimpan data komputer
  List<Komputer> _komputers = [];
  
  // Variable untuk loading state
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  // Fungsi untuk load data dari API
  Future<void> _loadData() async {
    setState(() {
      _isLoading = true;
    });

    // Panggil API untuk get data komputer
    final komputers = await ApiService.getKomputer();

    setState(() {
      _komputers = komputers;
      _isLoading = false;
    });
  }

  // Fungsi untuk handle logout
  Future<void> _handleLogout() async {
    // Tampilkan dialog konfirmasi
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Konfirmasi Logout'),
        content: const Text('Apakah Anda yakin ingin keluar?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Logout'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      // Hapus token dan kembali ke login
      await ApiService.logout();
      if (!mounted) return;
      
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const LoginPage()),
      );
    }
  }

  // Fungsi untuk handle delete dengan konfirmasi
  Future<void> _handleDelete(Komputer komputer) async {
    // Tampilkan dialog konfirmasi
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Konfirmasi Hapus'),
        content: Text('Apakah Anda yakin ingin menghapus "${komputer.nama}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
            ),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      // Panggil API delete
      final result = await ApiService.deleteKomputer(komputer.id!);
      
      if (!mounted) return;
      
      if (result['status'] == 'success') {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(result['message']),
            backgroundColor: Colors.green,
          ),
        );
        // Reload data
        _loadData();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(result['message']),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  // Format currency untuk harga
  String _formatCurrency(int amount) {
    final formatter = NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp ',
      decimalDigits: 0,
    );
    return formatter.format(amount);
  }

  // Format tanggal
  String _formatDate(String dateString) {
    try {
      final date = DateTime.parse(dateString);
      return DateFormat('dd MMMM yyyy', 'id_ID').format(date);
    } catch (e) {
      return dateString;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // AppBar dengan nama toko sesuai ketentuan
      appBar: AppBar(
        title: const Text('Inventaris Komputer Aulia'),
        centerTitle: true,
        actions: [
          // Tombol logout
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: _handleLogout,
            tooltip: 'Logout',
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _komputers.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.inventory_2_outlined,
                        size: 100,
                        color: Colors.grey[400],
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'Belum ada data inventaris',
                        style: TextStyle(
                          fontSize: 18,
                          color: Colors.grey[600],
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Klik tombol + untuk menambah data',
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey[500],
                        ),
                      ),
                    ],
                  ),
                )
              : RefreshIndicator(
                  onRefresh: _loadData,
                  child: ListView.builder(
                    padding: const EdgeInsets.all(8),
                    itemCount: _komputers.length,
                    itemBuilder: (context, index) {
                      final komputer = _komputers[index];
                      
                      return Card(
                        elevation: 2,
                        margin: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        child: ListTile(
                          contentPadding: const EdgeInsets.all(16),
                          // Icon komputer
                          leading: CircleAvatar(
                            backgroundColor: Colors.grey[700],
                            child: const Icon(
                              Icons.computer,
                              color: Colors.white,
                            ),
                          ),
                          // Nama dan harga
                          title: Text(
                            komputer.nama,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const SizedBox(height: 8),
                              Text(
                                _formatCurrency(komputer.harga),
                                style: TextStyle(
                                  color: Colors.grey[700],
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Row(
                                children: [
                                  Icon(
                                    Icons.inventory,
                                    size: 16,
                                    color: Colors.grey[600],
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    'Stok: ${komputer.jumlah} unit',
                                    style: TextStyle(
                                      color: Colors.grey[600],
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 4),
                              Row(
                                children: [
                                  Icon(
                                    Icons.calendar_today,
                                    size: 16,
                                    color: Colors.grey[600],
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    _formatDate(komputer.tanggalMasuk),
                                    style: TextStyle(
                                      color: Colors.grey[600],
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                          // Tombol edit dan delete
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              // Tombol Edit
                              IconButton(
                                icon: const Icon(Icons.edit),
                                color: Colors.blue,
                                onPressed: () async {
                                  // Navigate ke halaman form (mode edit)
                                  final result = await Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) => KomputerFormPage(
                                        komputer: komputer,
                                      ),
                                    ),
                                  );
                                  
                                  // Reload data jika ada perubahan
                                  if (result == true) {
                                    _loadData();
                                  }
                                },
                              ),
                              // Tombol Delete
                              IconButton(
                                icon: const Icon(Icons.delete),
                                color: Colors.red,
                                onPressed: () => _handleDelete(komputer),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
      // Floating Action Button untuk tambah data
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          // Navigate ke halaman form (mode tambah)
          final result = await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const KomputerFormPage(),
            ),
          );
          
          // Reload data jika ada perubahan
          if (result == true) {
            _loadData();
          }
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}
