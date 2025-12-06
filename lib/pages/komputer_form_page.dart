import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/komputer.dart';
import '../services/api_service.dart';

// Halaman Form Komputer - untuk CREATE dan UPDATE
// Mode ditentukan dari parameter komputer (null = create, ada data = update)
class KomputerFormPage extends StatefulWidget {
  final Komputer? komputer; // null jika mode tambah, berisi data jika mode edit

  const KomputerFormPage({super.key, this.komputer});

  @override
  State<KomputerFormPage> createState() => _KomputerFormPageState();
}

class _KomputerFormPageState extends State<KomputerFormPage> {
  // Controller untuk input field
  final _namaController = TextEditingController();
  final _hargaController = TextEditingController();
  final _jumlahController = TextEditingController();
  final _tanggalMasukController = TextEditingController();
  
  // Key untuk form validation
  final _formKey = GlobalKey<FormState>();
  
  // Variable untuk loading state
  bool _isLoading = false;
  
  // Variable untuk menyimpan tanggal yang dipilih
  DateTime _selectedDate = DateTime.now();

  @override
  void initState() {
    super.initState();
    
    // Jika mode edit, isi form dengan data yang ada
    if (widget.komputer != null) {
      _namaController.text = widget.komputer!.nama;
      _hargaController.text = widget.komputer!.harga.toString();
      _jumlahController.text = widget.komputer!.jumlah.toString();
      _tanggalMasukController.text = widget.komputer!.tanggalMasuk;
      
      // Parse tanggal untuk date picker
      try {
        _selectedDate = DateTime.parse(widget.komputer!.tanggalMasuk);
      } catch (e) {
        _selectedDate = DateTime.now();
      }
    } else {
      // Jika mode tambah, set tanggal default ke hari ini
      _tanggalMasukController.text = DateFormat('yyyy-MM-dd').format(_selectedDate);
    }
  }

  @override
  void dispose() {
    _namaController.dispose();
    _hargaController.dispose();
    _jumlahController.dispose();
    _tanggalMasukController.dispose();
    super.dispose();
  }

  // Fungsi untuk menampilkan date picker
  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.light(
              primary: Colors.grey[800]!,
              onPrimary: Colors.white,
              onSurface: Colors.black,
            ),
          ),
          child: child!,
        );
      },
    );
    
    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
        _tanggalMasukController.text = DateFormat('yyyy-MM-dd').format(picked);
      });
    }
  }

  // Fungsi untuk handle submit form (create atau update)
  Future<void> _handleSubmit() async {
    // Validasi form
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _isLoading = true;
    });

    // Buat object Komputer dari input
    final komputer = Komputer(
      id: widget.komputer?.id,
      nama: _namaController.text,
      harga: int.parse(_hargaController.text),
      jumlah: int.parse(_jumlahController.text),
      tanggalMasuk: _tanggalMasukController.text,
    );

    // Panggil API (create atau update)
    Map<String, dynamic> result;
    if (widget.komputer == null) {
      // Mode tambah - panggil API create
      result = await ApiService.createKomputer(komputer);
    } else {
      // Mode edit - panggil API update
      result = await ApiService.updateKomputer(widget.komputer!.id!, komputer);
    }

    setState(() {
      _isLoading = false;
    });

    if (!mounted) return;

    // Cek response dari API
    if (result['status'] == 'success') {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(result['message']),
          backgroundColor: Colors.green,
        ),
      );
      
      // Kembali ke halaman sebelumnya dengan result true
      Navigator.pop(context, true);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(result['message']),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    // Tentukan judul berdasarkan mode (tambah atau edit)
    final isEditMode = widget.komputer != null;
    final title = isEditMode ? 'Edit Inventaris Aulia' : 'Tambah Inventaris Aulia';

    return Scaffold(
      // AppBar dengan nama toko sesuai ketentuan
      appBar: AppBar(
        title: Text(title),
        centerTitle: true,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Info mode
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.grey[200],
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        isEditMode ? Icons.edit : Icons.add_circle,
                        color: Colors.grey[700],
                      ),
                      const SizedBox(width: 8),
                      Text(
                        isEditMode ? 'Mode: Edit Data' : 'Mode: Tambah Data Baru',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Colors.grey[700],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                
                // Input Nama
                TextFormField(
                  controller: _namaController,
                  decoration: InputDecoration(
                    labelText: 'Nama Komputer *',
                    hintText: 'Contoh: Laptop Asus ROG',
                    prefixIcon: const Icon(Icons.computer),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Nama tidak boleh kosong';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                
                // Input Harga
                TextFormField(
                  controller: _hargaController,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText: 'Harga *',
                    hintText: 'Contoh: 15000000',
                    prefixIcon: const Icon(Icons.attach_money),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Harga tidak boleh kosong';
                    }
                    if (int.tryParse(value) == null) {
                      return 'Harga harus berupa angka';
                    }
                    if (int.parse(value) < 0) {
                      return 'Harga tidak boleh negatif';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                
                // Input Jumlah/Stok
                TextFormField(
                  controller: _jumlahController,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText: 'Jumlah Stok *',
                    hintText: 'Contoh: 10',
                    prefixIcon: const Icon(Icons.inventory),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Jumlah tidak boleh kosong';
                    }
                    if (int.tryParse(value) == null) {
                      return 'Jumlah harus berupa angka';
                    }
                    if (int.parse(value) < 0) {
                      return 'Jumlah tidak boleh negatif';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                
                // Input Tanggal Masuk dengan Date Picker
                TextFormField(
                  controller: _tanggalMasukController,
                  readOnly: true,
                  decoration: InputDecoration(
                    labelText: 'Tanggal Masuk *',
                    hintText: 'Pilih tanggal',
                    prefixIcon: const Icon(Icons.calendar_today),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  onTap: () => _selectDate(context),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Tanggal masuk tidak boleh kosong';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 24),
                
                // Informasi field wajib
                Text(
                  '* Field wajib diisi',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey[600],
                    fontStyle: FontStyle.italic,
                  ),
                ),
                const SizedBox(height: 24),
                
                // Tombol Submit
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    onPressed: _isLoading ? null : _handleSubmit,
                    child: _isLoading
                        ? const CircularProgressIndicator(color: Colors.white)
                        : Text(
                            isEditMode ? 'Simpan Perubahan' : 'Tambah Data',
                            style: const TextStyle(fontSize: 16),
                          ),
                  ),
                ),
                const SizedBox(height: 12),
                
                // Tombol Batal
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: OutlinedButton(
                    onPressed: _isLoading
                        ? null
                        : () => Navigator.pop(context),
                    style: OutlinedButton.styleFrom(
                      side: BorderSide(color: Colors.grey[700]!),
                    ),
                    child: const Text(
                      'Batal',
                      style: TextStyle(fontSize: 16),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
