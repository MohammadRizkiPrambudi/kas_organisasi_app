import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:flutter_speed_dial/flutter_speed_dial.dart';
import 'package:fl_chart/fl_chart.dart';
import '../providers/auth_provider.dart';
import '../providers/kas_provider.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

// Tambahkan TickerProviderStateMixin untuk AnimationController
class _HomeScreenState extends State<HomeScreen> with TickerProviderStateMixin {
  // Instance untuk format mata uang
  final formatCurrency = NumberFormat.currency(
    locale: 'id_ID',
    symbol: 'Rp ',
    decimalDigits: 0,
  );

  // Deklarasi AnimationController
  late AnimationController _animationController;

  @override
  void initState() {
    super.initState();
    // Inisialisasi AnimationController dengan durasi 1000ms
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    );

    // Memanggil fetch data setelah frame pertama selesai di-render
    // Menggunakan context.read untuk mendapatkan instance provider tanpa mendengarkan perubahan
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _fetchData();
      _animationController.forward();
    });
  }

  @override
  void dispose() {
    // Memastikan controller di-dispose untuk menghindari kebocoran memori
    _animationController.dispose();
    super.dispose();
  }

  // Menggabungkan logika fetch data ke dalam satu fungsi
  Future<void> _fetchData() async {
    final authProvider = context.read<AuthProvider>();
    final kasProvider = context.read<KasProvider>();

    final token = authProvider.token;
    if (token != null) {
      // Menggunakan await untuk memastikan data dimuat sebelum melanjutkan
      await Future.wait([
        kasProvider.fetchSummary(token),
        kasProvider.fetchDailyTransactions(token),
      ]);
    }
  }

  // Fungsi untuk logout
  void _logout() {
    final authProvider = context.read<AuthProvider>();
    authProvider.logout();
    Navigator.of(context).pushReplacementNamed('/login');
  }

  @override
  Widget build(BuildContext context) {
    // Menggunakan context.watch untuk mendengarkan perubahan pada provider
    final authProvider = context.watch<AuthProvider>();
    final kasProvider = context.watch<KasProvider>();
    final user = authProvider.user;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text(
          'Dashboard',
          style: TextStyle(color: Colors.black87, fontWeight: FontWeight.bold),
        ),
        automaticallyImplyLeading: false,
        backgroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout, color: Colors.black87),
            onPressed: _logout,
          ),
        ],
      ),
      body:
          kasProvider.isLoading
              ? const Center(child: CircularProgressIndicator())
              : RefreshIndicator(
                onRefresh: () async {
                  await _fetchData();
                  _animationController.reset();
                  _animationController.forward();
                },
                child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (user != null)
                        FadeTransition(
                          opacity: _animationController.drive(
                            Tween<double>(begin: 0.0, end: 1.0).chain(
                              CurveTween(curve: const Interval(0.0, 0.5)),
                            ),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.fromLTRB(24, 16, 24, 4),
                            child: Text(
                              'Halo, ${user['name']}!',
                              style: const TextStyle(
                                fontSize: 28,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF1E272E),
                              ),
                            ),
                          ),
                        ),
                      FadeTransition(
                        opacity: _animationController.drive(
                          Tween<double>(
                            begin: 0.0,
                            end: 1.0,
                          ).chain(CurveTween(curve: const Interval(0.1, 0.6))),
                        ),
                        child: const Padding(
                          padding: EdgeInsets.symmetric(
                            horizontal: 24.0,
                            vertical: 4.0,
                          ),
                          child: Text(
                            'Ringkasan Keuangan Anda',
                            style: TextStyle(
                              fontSize: 16,
                              color: Colors.black54,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ),
                      _buildSummarySection(kasProvider.summaryData),
                      _buildAnimatedChartSection(kasProvider),
                      FadeTransition(
                        opacity: _animationController.drive(
                          Tween<double>(
                            begin: 0.0,
                            end: 1.0,
                          ).chain(CurveTween(curve: const Interval(0.3, 0.8))),
                        ),
                        child: const Padding(
                          padding: EdgeInsets.symmetric(
                            horizontal: 24.0,
                            vertical: 8.0,
                          ),
                          child: Text(
                            'Transaksi Hari Ini',
                            style: TextStyle(
                              fontSize: 16,
                              color: Colors.black54,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ),
                      _buildDailyTransactionsList(kasProvider),
                    ],
                  ),
                ),
              ),
      floatingActionButton: _buildSpeedDial(),
    );
  }

  Widget _buildSummarySection(Map<String, dynamic>? data) {
    if (data == null) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(16.0),
          child: Text('Gagal memuat data ringkasan.'),
        ),
      );
    }

    final kasMasuk = num.tryParse(data['total_pemasukan'].toString()) ?? 0;
    final kasKeluar = num.tryParse(data['total_pengeluaran'].toString()) ?? 0;
    final saldo = num.tryParse(data['saldo_saat_ini'].toString()) ?? 0;

    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        children: [
          // Animasi untuk kartu Saldo
          SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0, 0.5),
              end: Offset.zero,
            ).animate(
              CurvedAnimation(
                parent: _animationController,
                curve: const Interval(0.2, 0.8, curve: Curves.easeOut),
              ),
            ),
            child: FadeTransition(
              opacity: Tween<double>(begin: 0.0, end: 1.0).animate(
                CurvedAnimation(
                  parent: _animationController,
                  curve: const Interval(0.2, 0.8),
                ),
              ),
              child: _summaryCard(
                title: 'Saldo Saat Ini',
                value: saldo,
                icon: Icons.account_balance_wallet_rounded,
                gradient: const LinearGradient(
                  colors: [Color(0xFF8E2DE2), Color(0xFF4A00E0)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                // Animasi untuk kartu Kas Masuk
                child: SlideTransition(
                  position: Tween<Offset>(
                    begin: const Offset(-0.5, 0),
                    end: Offset.zero,
                  ).animate(
                    CurvedAnimation(
                      parent: _animationController,
                      curve: const Interval(0.3, 0.9, curve: Curves.easeOut),
                    ),
                  ),
                  child: FadeTransition(
                    opacity: Tween<double>(begin: 0.0, end: 1.0).animate(
                      CurvedAnimation(
                        parent: _animationController,
                        curve: const Interval(0.3, 0.9),
                      ),
                    ),
                    child: _summaryCard(
                      title: 'Kas Masuk',
                      value: kasMasuk,
                      icon: Icons.arrow_downward_rounded,
                      gradient: const LinearGradient(
                        colors: [Color(0xFF55E6C1), Color(0xFF00C6FF)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                // Animasi untuk kartu Kas Keluar
                child: SlideTransition(
                  position: Tween<Offset>(
                    begin: const Offset(0.5, 0),
                    end: Offset.zero,
                  ).animate(
                    CurvedAnimation(
                      parent: _animationController,
                      curve: const Interval(0.4, 1.0, curve: Curves.easeOut),
                    ),
                  ),
                  child: FadeTransition(
                    opacity: Tween<double>(begin: 0.0, end: 1.0).animate(
                      CurvedAnimation(
                        parent: _animationController,
                        curve: const Interval(0.4, 1.0),
                      ),
                    ),
                    child: _summaryCard(
                      title: 'Kas Keluar',
                      value: kasKeluar,
                      icon: Icons.arrow_upward_rounded,
                      gradient: const LinearGradient(
                        colors: [Color(0xFFFF6B6B), Color(0xFFFF4F4F)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _summaryCard({
    required String title,
    required num value,
    required IconData icon,
    required LinearGradient gradient,
  }) {
    return Container(
      decoration: BoxDecoration(
        gradient: gradient,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: gradient.colors.first.withOpacity(0.3),
            spreadRadius: 2,
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: Colors.white, size: 24),
              const SizedBox(width: 10),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            formatCurrency.format(value),
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAnimatedChartSection(KasProvider kasProvider) {
    return FadeTransition(
      opacity: _animationController.drive(
        Tween<double>(
          begin: 0.0,
          end: 1.0,
        ).chain(CurveTween(curve: const Interval(0.5, 1.0))),
      ),
      child: _buildChartSection(kasProvider),
    );
  }

  Widget _buildChartSection(KasProvider kasProvider) {
    // Memproses data grafik di sini untuk memisahkan logika dari widget build utama
    final now = DateTime.now();
    final List<String> monthLabels = [];
    final Map<String, double> monthlyIncome = {};
    final Map<String, double> monthlyOutcome = {};

    for (int i = 11; i >= 0; i--) {
      final date = DateTime(now.year, now.month - i, 1);
      final monthKey = DateFormat('MMM yyyy').format(date);
      monthLabels.add(DateFormat('MMM').format(date));
      monthlyIncome[monthKey] = 0;
      monthlyOutcome[monthKey] = 0;
    }

    for (var t in kasProvider.dailyTransactions) {
      final transactionDate = DateTime.parse(t['created_at']);
      final monthKey = DateFormat('MMM yyyy').format(transactionDate);
      final amount = num.tryParse(t['amount'].toString()) ?? 0;
      if (t['type'] == 'kas_keluar' || amount.isNegative) {
        monthlyOutcome[monthKey] =
            (monthlyOutcome[monthKey] ?? 0) + amount.abs().toDouble();
      } else {
        monthlyIncome[monthKey] =
            (monthlyIncome[monthKey] ?? 0) + amount.toDouble();
      }
    }

    final List<FlSpot> incomeSpots = [];
    final List<FlSpot> outcomeSpots = [];
    for (int i = 0; i < 12; i++) {
      final date = DateTime(now.year, now.month - 11 + i, 1);
      final monthKey = DateFormat('MMM yyyy').format(date);
      incomeSpots.add(FlSpot(i.toDouble(), monthlyIncome[monthKey] ?? 0));
      outcomeSpots.add(FlSpot(i.toDouble(), monthlyOutcome[monthKey] ?? 0));
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 16.0),
      child: Container(
        height: 250,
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
        padding: const EdgeInsets.all(16),
        child:
            kasProvider.isTransactionsLoading
                ? const Center(child: CircularProgressIndicator())
                : (incomeSpots.isEmpty && outcomeSpots.isEmpty)
                ? const Center(
                  child: Text(
                    'Tidak ada data untuk grafik satu tahun terakhir.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.grey),
                  ),
                )
                : LineChart(
                  LineChartData(
                    lineBarsData: [
                      LineChartBarData(
                        spots: incomeSpots,
                        isCurved: true,
                        color: const Color(0xFF55E6C1),
                        barWidth: 4,
                        isStrokeCapRound: true,
                        belowBarData: BarAreaData(
                          show: true,
                          gradient: LinearGradient(
                            colors: [
                              const Color(0xFF55E6C1).withOpacity(0.3),
                              const Color(0xFF55E6C1).withOpacity(0.0),
                            ],
                            stops: const [0.5, 1.0],
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                          ),
                        ),
                        dotData: const FlDotData(show: false),
                      ),
                      LineChartBarData(
                        spots: outcomeSpots,
                        isCurved: true,
                        color: const Color(0xFFFF6B6B),
                        barWidth: 4,
                        isStrokeCapRound: true,
                        belowBarData: BarAreaData(
                          show: true,
                          gradient: LinearGradient(
                            colors: [
                              const Color(0xFFFF6B6B).withOpacity(0.3),
                              const Color(0xFFFF6B6B).withOpacity(0.0),
                            ],
                            stops: const [0.5, 1.0],
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                          ),
                        ),
                        dotData: const FlDotData(show: false),
                      ),
                    ],
                    titlesData: FlTitlesData(
                      bottomTitles: AxisTitles(
                        sideTitles: SideTitles(
                          showTitles: true,
                          reservedSize: 22,
                          getTitlesWidget: (value, meta) {
                            final index = value.toInt();
                            if (index >= 0 && index < monthLabels.length) {
                              return Padding(
                                padding: const EdgeInsets.only(top: 8.0),
                                child: Text(
                                  monthLabels[index],
                                  style: const TextStyle(
                                    color: Colors.black54,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 10,
                                  ),
                                ),
                              );
                            }
                            return const SizedBox.shrink();
                          },
                        ),
                      ),
                      leftTitles: AxisTitles(
                        sideTitles: SideTitles(
                          showTitles: true,
                          reservedSize: 40,
                          getTitlesWidget: (value, meta) {
                            return Text(
                              formatCurrency.format(value),
                              style: const TextStyle(
                                color: Colors.black54,
                                fontSize: 10,
                              ),
                              textAlign: TextAlign.left,
                            );
                          },
                        ),
                      ),
                      rightTitles: const AxisTitles(
                        sideTitles: SideTitles(showTitles: false),
                      ),
                      topTitles: const AxisTitles(
                        sideTitles: SideTitles(showTitles: false),
                      ),
                    ),
                    gridData: FlGridData(
                      show: true,
                      drawVerticalLine: false,
                      getDrawingHorizontalLine: (value) {
                        return FlLine(
                          color: Colors.grey.withOpacity(0.2),
                          strokeWidth: 1,
                        );
                      },
                    ),
                    borderData: FlBorderData(show: false),
                  ),
                ),
      ),
    );
  }

  // Mengubah parameter agar lebih mudah diakses di luar
  Widget _buildDailyTransactionsList(KasProvider kasProvider) {
    if (kasProvider.isTransactionsLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (kasProvider.dailyTransactions.isEmpty) {
      return const Padding(
        padding: EdgeInsets.all(16.0),
        child: Center(child: Text('Tidak ada transaksi hari ini.')),
      );
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      child: Container(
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
        child: ListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: kasProvider.dailyTransactions.length,
          itemBuilder: (context, index) {
            final transaction = kasProvider.dailyTransactions[index];
            final transactionType = transaction['type'];
            final amount = num.tryParse(transaction['amount'].toString()) ?? 0;

            String description;
            IconData icon;
            Color iconColor;

            if (transactionType == 'kas_keluar' || amount.isNegative) {
              description = transaction['description'] ?? 'Pengeluaran';
              icon = Icons.arrow_upward_rounded;
              iconColor = Colors.red;
            } else if (transactionType == 'kas_masuk_iuran') {
              final month = transaction['month'] ?? 0;
              final year = transaction['year'] ?? 0;
              final monthName = DateFormat.MMMM(
                'id_ID',
              ).format(DateTime(year, month));
              description = 'Iuran kas bulan $monthName $year';
              icon = Icons.arrow_downward_rounded;
              iconColor = Colors.green;
            } else {
              description = transaction['description'] ?? 'Kas Masuk';
              icon = Icons.arrow_downward_rounded;
              iconColor = Colors.green;
            }

            // Wrap setiap ListTile dengan animasi
            return SlideTransition(
              position: Tween<Offset>(
                begin: const Offset(0, 0.5),
                end: Offset.zero,
              ).animate(
                CurvedAnimation(
                  parent: _animationController,
                  curve: Interval(
                    0.6 + (index * 0.1), // Efek staggered
                    1.0,
                    curve: Curves.easeOut,
                  ),
                ),
              ),
              child: FadeTransition(
                opacity: Tween<double>(begin: 0.0, end: 1.0).animate(
                  CurvedAnimation(
                    parent: _animationController,
                    curve: Interval(
                      0.6 + (index * 0.1), // Efek staggered
                      1.0,
                    ),
                  ),
                ),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: iconColor.withOpacity(0.1),
                    child: Icon(icon, color: iconColor),
                  ),
                  title: Text(
                    description,
                    style: const TextStyle(fontWeight: FontWeight.w500),
                  ),
                  subtitle: Text(
                    DateFormat(
                      'dd MMM yyyy, HH:mm',
                    ).format(DateTime.parse(transaction['created_at'])),
                  ),
                  trailing: Text(
                    formatCurrency.format(amount.abs()),
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: iconColor,
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildSpeedDial() {
    return SpeedDial(
      icon: Icons.add,
      activeIcon: Icons.close,
      backgroundColor: const Color(0xFF00C6FF),
      foregroundColor: Colors.white,
      children: [
        SpeedDialChild(
          child: const Icon(Icons.arrow_downward_rounded, color: Colors.white),
          backgroundColor: const Color(0xFF55E6C1),
          label: 'Kas Masuk',
          labelStyle: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
          onTap: () => Navigator.of(context).pushNamed('/kas-masuk'),
        ),
        SpeedDialChild(
          child: const Icon(Icons.arrow_upward_rounded, color: Colors.white),
          backgroundColor: const Color(0xFFFF6B6B),
          label: 'Kas Keluar',
          labelStyle: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
          onTap: () => Navigator.of(context).pushNamed('/kas-keluar'),
        ),
        SpeedDialChild(
          child: const Icon(
            Icons.person_add_alt_1_rounded,
            color: Colors.white,
          ),
          backgroundColor: const Color(0xFF5A5AFA),
          label: 'Pembayaran Anggota',
          labelStyle: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
          onTap: () => Navigator.of(context).pushNamed('/pembayaran-anggota'),
        ),
      ],
    );
  }
}
