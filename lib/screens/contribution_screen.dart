import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'dart:convert';
import 'package:intl/intl.dart';
import '../providers/auth_provider.dart';
import '../services/api_service.dart';

class ContributionScreen extends StatefulWidget {
  const ContributionScreen({super.key});

  @override
  _ContributionScreenState createState() => _ContributionScreenState();
}

class _ContributionScreenState extends State<ContributionScreen> {
  final TextEditingController _amountController = TextEditingController();
  bool _isLoading = false;
  late Future<Map<String, dynamic>> _nextPaymentMonth;

  @override
  void initState() {
    super.initState();
    _fetchNextMonth();
  }

  // Mengambil bulan pembayaran berikutnya untuk pengguna yang sedang login
  void _fetchNextMonth() {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    _nextPaymentMonth = ApiService()
        .fetchNextContributionMonth(authProvider.token!)
        .then((response) {
          if (response.statusCode == 200) {
            return jsonDecode(response.body);
          } else {
            throw Exception('Gagal mengambil bulan pembayaran berikutnya');
          }
        });
  }

  // Mengirim data pembayaran kas anggota
  void _submitContribution(int month, int year) async {
    setState(() {
      _isLoading = true;
    });

    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final apiService = ApiService();

    // Hapus format mata uang (Rp, .) sebelum parsing
    final amountText = _amountController.text.replaceAll(
      RegExp(r'[Rp.,\s]'),
      '',
    );
    final amount = double.tryParse(amountText) ?? 0.0;

    try {
      final response = await apiService.createContribution(
        authProvider.token!,
        amount,
        'Iuran bulanan', // Deskripsi default karena tidak ada input deskripsi
        month,
        year,
      );

      if (response.statusCode >= 200 && response.statusCode < 300) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Pembayaran kas anggota berhasil dicatat!'),
          ),
        );
        Navigator.of(context).pushReplacementNamed('/home');
      } else {
        final errorData = jsonDecode(response.body);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Pembayaran gagal: ${errorData['message'] ?? 'Silakan coba lagi.'}',
            ),
          ),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Terjadi kesalahan. Periksa koneksi Anda.'),
        ),
      );
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text(
          'Pembayaran Kas Anggota',
          style: TextStyle(color: Colors.black87, fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        foregroundColor: Colors.black87,
      ),
      body: FutureBuilder<Map<String, dynamic>>(
        future: _nextPaymentMonth,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          } else if (snapshot.hasData) {
            final nextMonth = snapshot.data!['next_month'];
            final nextYear = snapshot.data!['next_year'];
            // Menggunakan intl untuk nama bulan
            final monthName = DateFormat(
              'MMMM',
              'id',
            ).format(DateTime.utc(nextYear, nextMonth));

            return SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: 8.0,
                        vertical: 16.0,
                      ),
                      child: Text(
                        'Catat pembayaran iuran Anda untuk bulan berikutnya.',
                        style: TextStyle(fontSize: 16, color: Colors.black54),
                      ),
                    ),
                    Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.grey.withOpacity(0.3),
                            spreadRadius: 2,
                            blurRadius: 10,
                            offset: const Offset(0, 5),
                          ),
                        ],
                      ),
                      padding: const EdgeInsets.all(24.0),
                      child: Column(
                        children: [
                          Text(
                            'Pembayaran iuran untuk:',
                            style: TextStyle(
                              fontSize: 16,
                              color: Colors.black54,
                            ),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 8),
                          Card(
                            color: const Color(0xFFE3F2FD),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            elevation: 0,
                            child: Padding(
                              padding: const EdgeInsets.all(16.0),
                              child: Text(
                                '$monthName $nextYear',
                                style: TextStyle(
                                  fontSize: 24,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.blue.shade800,
                                ),
                                textAlign: TextAlign.center,
                              ),
                            ),
                          ),
                          const SizedBox(height: 24),
                          TextFormField(
                            controller: _amountController,
                            decoration: const InputDecoration(
                              labelText: 'Jumlah',
                              labelStyle: TextStyle(color: Colors.grey),
                              prefixText: 'Rp ',
                              prefixStyle: TextStyle(
                                color: Colors.black,
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                              enabledBorder: UnderlineInputBorder(
                                borderSide: BorderSide(color: Colors.grey),
                              ),
                              focusedBorder: UnderlineInputBorder(
                                borderSide: BorderSide(
                                  color: Color(0xFF00C6FF),
                                ),
                              ),
                            ),
                            keyboardType: TextInputType.number,
                            style: const TextStyle(
                              color: Colors.black,
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          // Input Deskripsi dihapus karena tidak lagi diperlukan untuk fungsionalitas ini
                        ],
                      ),
                    ),
                    const SizedBox(height: 32),
                    _isLoading
                        ? const Center(child: CircularProgressIndicator())
                        : Container(
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [Color(0xFF8E2DE2), Color(0xFF4A00E0)],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: ElevatedButton(
                            onPressed:
                                () => _submitContribution(nextMonth, nextYear),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.transparent,
                              shadowColor: Colors.transparent,
                              padding: const EdgeInsets.symmetric(
                                vertical: 16.0,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              elevation: 0,
                            ),
                            child: const Text(
                              'Bayar Iuran',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),
                  ],
                ),
              ),
            );
          } else {
            return const Center(
              child: Text('Tidak ada data bulan yang tersedia.'),
            );
          }
        },
      ),
    );
  }
}
