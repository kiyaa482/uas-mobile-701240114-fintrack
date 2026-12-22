import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fintrack/models/transaction_item.dart';
import 'package:fintrack/providers/transaction_provider.dart';
import 'package:provider/provider.dart';
import 'package:fintrack/providers/transaction_provider.dart';
import 'package:fintrack/screens/transaction_detail_screen.dart';
const purple = Color(0xFF8B6BCB);
const ink = Color(0xFF35264D);
const page = Color(0xFFF7F5FA);

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(
    ChangeNotifierProvider(
      create: (_) => TransactionProvider()..load(),
      child: const FinTrackApp(),
    ),
  );
}

class FinTrackApp extends StatelessWidget {
  const FinTrackApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'FinTrack',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: purple),
        scaffoldBackgroundColor: page,
        appBarTheme: const AppBarTheme(
          backgroundColor: page,
          foregroundColor: ink,
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(13),
            borderSide: const BorderSide(color: Color(0xFFEDE8F3)),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(13),
            borderSide: const BorderSide(color: Color(0xFFEDE8F3)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(13),
            borderSide: const BorderSide(color: purple, width: 1.5),
          ),
        ),
      ),
      home: const WelcomeScreen(),
    );
  }
}

// HALAMAN WELCOME
class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'FinTrack',
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: const [
          Padding(
            padding: EdgeInsets.only(right: 16),
            child: CircleAvatar(
              backgroundColor: Color(0xFFE9DFF7),
              child: Icon(Icons.person, color: purple),
            ),
          ),
        ],
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(25),
                decoration: const BoxDecoration(
                  color: Color(0xFFEDE5F8),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.account_balance_wallet_rounded,
                  size: 82,
                  color: purple,
                ),
              ),
              const SizedBox(height: 22),
              const Text(
                'Selamat Datang di FinTrack',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 23,
                  fontWeight: FontWeight.bold,
                  color: ink,
                ),
              ),
              const SizedBox(height: 10),
              const Text(
                'Catat pemasukan dan pengeluaranmu '
                'dengan lebih mudah, teratur, dan praktis.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 30),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const DashboardScreen(),
                      ),
                    );
                  },
                  icon: const Icon(Icons.arrow_forward_rounded),
                  label: const Text('Mulai Catat Transaksi'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: purple,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// DASHBOARD
class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() =>
      _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  int selectedTab = 0;
  String searchQuery = '';

  // Data diambil dari Provider.
  // Dipakai di dalam build, jadi layar otomatis tergambar ulang saat data berubah.
  TransactionProvider get provider => context.watch<TransactionProvider>();
  List<TransactionItem> get transactions => provider.items;
  bool get loading => provider.loading;
  int get income => provider.income;
  int get expense => provider.expense;
  int get balance => provider.balance;
  int get monthlyIncome => provider.monthlyIncome;
  int get monthlyExpense => provider.monthlyExpense;

  String rupiah(int value) {
    final digits = value.abs().toString();
    final buffer = StringBuffer();

    for (int i = 0; i < digits.length; i++) {
      if (i > 0 && (digits.length - i) % 3 == 0) {
        buffer.write('.');
      }
      buffer.write(digits[i]);
    }

    return '${value < 0 ? '- ' : ''}Rp$buffer';
  }

  Future<void> addTransaction() async {
    final prov = context.read<TransactionProvider>();
    final messenger = ScaffoldMessenger.of(context);

    final result = await Navigator.push<TransactionItem>(
      context,
      MaterialPageRoute(
        builder: (_) => const AddTransactionScreen(),
      ),
    );

    if (result == null) return;

    final ok = await prov.add(result);
    messenger.showSnackBar(
      SnackBar(
        content: Text(
          ok ? 'Transaksi berhasil disimpan' : 'Gagal menyimpan transaksi',
        ),
      ),
    );
  }

  Future<void> editTransaction(TransactionItem oldItem) async {
    final prov = context.read<TransactionProvider>();
    final messenger = ScaffoldMessenger.of(context);

    final result = await Navigator.push<TransactionItem>(
      context,
      MaterialPageRoute(
        builder: (_) => AddTransactionScreen(initialItem: oldItem),
      ),
    );

    if (result == null) return;

    final ok = await prov.edit(result);
    messenger.showSnackBar(
      SnackBar(
        content: Text(
          ok ? 'Transaksi berhasil diubah' : 'Gagal mengubah transaksi',
        ),
      ),
    );
  }

    Future<void> deleteTransaction(TransactionItem item) async {
    final prov = context.read<TransactionProvider>();
    final messenger = ScaffoldMessenger.of(context);

    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus transaksi?'),
        content: Text('Transaksi "${item.title}" akan dihapus permanen.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: FilledButton.styleFrom(backgroundColor: Colors.redAccent),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    final ok = await prov.remove(item.id);
    messenger.showSnackBar(
      SnackBar(
        content: Text(
          ok ? 'Transaksi berhasil dihapus' : 'Gagal menghapus transaksi',
        ),
      ),
    );
  }
    Future<void> openDetail(TransactionItem item) async {
    final action = await Navigator.push<String>(
      context,
      MaterialPageRoute(
        builder: (_) => TransactionDetailScreen(item: item),
      ),
    );

    if (!mounted) return;

    if (action == 'edit') {
      await editTransaction(item);
    } else if (action == 'delete') {
      await deleteTransaction(item);
    }
  }

  Widget errorView() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(25),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline, size: 58, color: Colors.redAccent),
            const SizedBox(height: 14),
            Text(
              provider.error ?? 'Terjadi kesalahan.',
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: ink,
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
            const SizedBox(height: 14),
            FilledButton.icon(
              onPressed: () => context.read<TransactionProvider>().load(),
              icon: const Icon(Icons.refresh),
              label: const Text('Coba Lagi'),
              style: FilledButton.styleFrom(backgroundColor: purple),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          selectedTab == 0 ? 'Dashboard' : 'Riwayat Transaksi',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: const [
          Padding(
            padding: EdgeInsets.only(right: 16),
            child: CircleAvatar(
              backgroundColor: Color(0xFFE9DFF7),
              child: Icon(Icons.person, color: purple),
            ),
          ),
        ],
      ),
            body: loading
          ? const Center(
              child: CircularProgressIndicator(color: purple),
            )
          : provider.error != null
              ? errorView()
              : selectedTab == 0
                  ? dashboardContent()
                  : historyContent(),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: addTransaction,
        backgroundColor: purple,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('Tambah Transaksi'),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: selectedTab,
        onDestinationSelected: (value) {
          setState(() => selectedTab = value);
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Beranda',
          ),
          NavigationDestination(
            icon: Icon(Icons.receipt_long_outlined),
            selectedIcon: Icon(Icons.receipt_long),
            label: 'Riwayat',
          ),
        ],
      ),
    );
  }

  Widget dashboardContent() {
    final now = DateTime.now();

    const monthNames = [
      'Januari',
      'Februari',
      'Maret',
      'April',
      'Mei',
      'Juni',
      'Juli',
      'Agustus',
      'September',
      'Oktober',
      'November',
      'Desember',
    ];

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 15, 20, 100),
      children: [
        Container(
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [
                Color(0xFF9B7BD6),
                Color(0xFF7655B8),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(22),
            boxShadow: [
              BoxShadow(
                color: purple.withOpacity(0.20),
                blurRadius: 16,
                offset: const Offset(0, 7),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Total Saldo',
                style: TextStyle(color: Colors.white70),
              ),
              const SizedBox(height: 8),
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(
                  rupiah(balance),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 29,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: amountInfo(
                      'Total Pemasukan',
                      income,
                      Icons.south_west,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: amountInfo(
                      'Total Pengeluaran',
                      expense,
                      Icons.north_east,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 22),
        Text(
          'Ringkasan ${monthNames[now.month - 1]} ${now.year}',
          style: const TextStyle(
            color: ink,
            fontSize: 17,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: monthlyCard(
                'Pemasukan',
                monthlyIncome,
                Colors.green,
                Icons.trending_up,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: monthlyCard(
                'Pengeluaran',
                monthlyExpense,
                Colors.redAccent,
                Icons.trending_down,
              ),
            ),
          ],
        ),
        const SizedBox(height: 24),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Transaksi Terbaru',
              style: TextStyle(
                color: ink,
                fontSize: 17,
                fontWeight: FontWeight.bold,
              ),
            ),
            TextButton(
              onPressed: () {
                setState(() => selectedTab = 1);
              },
              child: const Text('Lihat semua'),
            ),
          ],
        ),
        if (transactions.isEmpty)
          emptyState(
            'Belum ada transaksi',
            'Tekan tombol Tambah Transaksi untuk mulai mencatat.',
          )
        else
          ...transactions.take(5).map(transactionTile),
      ],
    );
  }

  Widget amountInfo(
    String label,
    int amount,
    IconData icon,
  ) {
    return Row(
      children: [
        CircleAvatar(
          radius: 16,
          backgroundColor: Colors.white24,
          child: Icon(
            icon,
            color: Colors.white,
            size: 17,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(
                  color: Colors.white70,
                  fontSize: 11,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                rupiah(amount),
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 13,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget monthlyCard(
    String label,
    int amount,
    Color color,
    IconData icon,
  ) {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(17),
        border: Border.all(
          color: const Color(0xFFEDE8F3),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: color, size: 19),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  label,
                  style: const TextStyle(
                    color: Colors.grey,
                    fontSize: 12,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 9),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              rupiah(amount),
              style: TextStyle(
                color: color,
                fontWeight: FontWeight.bold,
                fontSize: 17,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget historyContent() {
    final filtered = transactions.where((item) {
      final query = searchQuery.toLowerCase();

      return item.title.toLowerCase().contains(query) ||
          item.category.toLowerCase().contains(query);
    }).toList();

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
          child: TextField(
            onChanged: (value) {
              setState(() => searchQuery = value.trim());
            },
            decoration: InputDecoration(
              hintText: 'Cari nama atau kategori transaksi...',
              prefixIcon: const Icon(
                Icons.search,
                color: purple,
              ),
              suffixIcon: searchQuery.isNotEmpty
                  ? IconButton(
                      onPressed: () {
                        setState(() => searchQuery = '');
                      },
                      icon: const Icon(Icons.close),
                    )
                  : null,
            ),
          ),
        ),
        Expanded(
          child: filtered.isEmpty
              ? emptyState(
                  searchQuery.isEmpty
                      ? 'Belum ada transaksi'
                      : 'Tidak ditemukan',
                  searchQuery.isEmpty
                      ? 'Transaksi yang kamu tambahkan akan muncul di sini.'
                      : 'Coba gunakan kata kunci yang berbeda.',
                )
              : ListView(
                  padding: const EdgeInsets.fromLTRB(
                    16, 8, 16, 100,
                  ),
                  children: filtered.map(transactionTile).toList(),
                ),
        ),
      ],
    );
  }

  Widget transactionTile(TransactionItem item) {
    return Card(
      color: Colors.white,
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 10),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(15),
        side: const BorderSide(
          color: Color(0xFFEDE8F3),
        ),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.only(
          left: 13,
          right: 4,
        ),
        leading: CircleAvatar(
          backgroundColor: item.isIncome
              ? const Color(0xFFE4F5EA)
              : const Color(0xFFFFE9E9),
          child: Icon(
            item.isIncome
                ? Icons.south_west
                : Icons.north_east,
            color: item.isIncome
                ? Colors.green
                : Colors.redAccent,
          ),
        ),
        title: Text(
          item.title,
          style: const TextStyle(
            fontWeight: FontWeight.w600,
            color: ink,
          ),
        ),
        subtitle: Text(
          '${item.category} • '
          '${item.date.day}/${item.date.month}/${item.date.year}',
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              '${item.isIncome ? '+' : '-'}${rupiah(item.amount)}',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 12,
                color: item.isIncome
                    ? Colors.green
                    : Colors.redAccent,
              ),
            ),
            PopupMenuButton<String>(
              onSelected: (value) {
                if (value == 'edit') {
                  editTransaction(item);
                }

                if (value == 'delete') {
                  deleteTransaction(item);
                }
              },
              itemBuilder: (_) => const [
                PopupMenuItem(
                  value: 'edit',
                  child: Row(
                    children: [
                      Icon(Icons.edit_outlined, size: 18),
                      SizedBox(width: 8),
                      Text('Edit'),
                    ],
                  ),
                ),
                PopupMenuItem(
                  value: 'delete',
                  child: Row(
                    children: [
                      Icon(
                        Icons.delete_outline,
                        size: 18,
                        color: Colors.red,
                      ),
                      SizedBox(width: 8),
                      Text(
                        'Hapus',
                        style: TextStyle(color: Colors.red),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget emptyState(
    String title,
    String subtitle,
  ) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          25, 55, 25, 55,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.receipt_long_outlined,
              size: 58,
              color: purple,
            ),
            const SizedBox(height: 14),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: ink,
                fontWeight: FontWeight.bold,
                fontSize: 17,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.grey),
            ),
          ],
        ),
      ),
    );
  }
}

// FORM TAMBAH DAN EDIT TRANSAKSI
class AddTransactionScreen extends StatefulWidget {
  final TransactionItem? initialItem;

  const AddTransactionScreen({
    super.key,
    this.initialItem,
  });

  @override
  State<AddTransactionScreen> createState() =>
      _AddTransactionScreenState();
}

class _AddTransactionScreenState
    extends State<AddTransactionScreen> {
  final formKey = GlobalKey<FormState>();
  final titleController = TextEditingController();
  final amountController = TextEditingController();

  bool isIncome = true;
  String category = 'Gaji';
  DateTime date = DateTime.now();

  @override
  void initState() {
    super.initState();

    final item = widget.initialItem;

    if (item != null) {
      titleController.text = item.title;
      amountController.text = item.amount.toString();
      isIncome = item.isIncome;
      category = item.category;
      date = item.date;
    }
  }

  List<String> get categories => isIncome
      ? [
          'Gaji',
          'Uang Saku',
          'Bonus',
          'Usaha',
          'Lainnya',
        ]
      : [
          'Makanan',
          'Transportasi',
          'Belanja',
          'Pendidikan',
          'Tagihan',
          'Kesehatan',
          'Hiburan',
          'Lainnya',
        ];

  @override
  void dispose() {
    titleController.dispose();
    amountController.dispose();
    super.dispose();
  }

  Future<void> chooseDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: date,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.fromSeed(
              seedColor: purple,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      setState(() => date = picked);
    }
  }

  void submit() {
    if (!formKey.currentState!.validate()) return;

    final amount = int.parse(
      amountController.text
          .replaceAll('.', '')
          .replaceAll(',', ''),
    );

    final transaction = TransactionItem(
      id: widget.initialItem?.id ??
          DateTime.now().microsecondsSinceEpoch.toString(),
      title: titleController.text.trim(),
      category: category,
      amount: amount,
      date: date,
      isIncome: isIncome,
    );

    Navigator.pop(context, transaction);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.initialItem == null
              ? 'Tambah Transaksi'
              : 'Edit Transaksi',
          style: const TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: Form(
        key: formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            const Text(
              'Jenis Transaksi',
              style: TextStyle(
                fontWeight: FontWeight.w600,
                color: ink,
              ),
            ),
            const SizedBox(height: 10),
            SegmentedButton<bool>(
              segments: const [
                ButtonSegment(
                  value: true,
                  label: Text('Pemasukan'),
                  icon: Icon(Icons.add_circle_outline),
                ),
                ButtonSegment(
                  value: false,
                  label: Text('Pengeluaran'),
                  icon: Icon(Icons.remove_circle_outline),
                ),
              ],
              selected: {isIncome},
              onSelectionChanged: (value) {
                setState(() {
                  isIncome = value.first;
                  category = categories.first;
                });
              },
            ),
            const SizedBox(height: 22),
            const Text(
              'Nama transaksi',
              style: TextStyle(
                fontWeight: FontWeight.w600,
                color: ink,
              ),
            ),
            const SizedBox(height: 8),
            TextFormField(
              controller: titleController,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                hintText: 'Contoh: Makan siang',
                prefixIcon: Icon(Icons.edit_note),
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Nama transaksi wajib diisi.';
                }
                return null;
              },
            ),
            const SizedBox(height: 18),
            const Text(
              'Nominal (Rp)',
              style: TextStyle(
                fontWeight: FontWeight.w600,
                color: ink,
              ),
            ),
            const SizedBox(height: 8),
            TextFormField(
              controller: amountController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                hintText: 'Contoh: 25000',
                prefixText: 'Rp ',
                prefixIcon: Icon(Icons.payments_outlined),
              ),
              validator: (value) {
                final parsed = int.tryParse(
                  (value ?? '')
                      .replaceAll('.', '')
                      .replaceAll(',', ''),
                );

                if (parsed == null || parsed <= 0) {
                  return 'Masukkan nominal lebih dari 0.';
                }

                return null;
              },
            ),
            const SizedBox(height: 18),
            const Text(
              'Kategori',
              style: TextStyle(
                fontWeight: FontWeight.w600,
                color: ink,
              ),
            ),
            const SizedBox(height: 8),
            DropdownButtonFormField<String>(
              value: categories.contains(category)
                  ? category
                  : categories.first,
              decoration: const InputDecoration(
                prefixIcon: Icon(Icons.category_outlined),
              ),
              items: categories.map((item) {
                return DropdownMenuItem(
                  value: item,
                  child: Text(item),
                );
              }).toList(),
              onChanged: (value) {
                setState(() {
                  category = value ?? categories.first;
                });
              },
            ),
            const SizedBox(height: 18),
            const Text(
              'Tanggal',
              style: TextStyle(
                fontWeight: FontWeight.w600,
                color: ink,
              ),
            ),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              onPressed: chooseDate,
              icon: const Icon(Icons.calendar_today_outlined),
              label: Text(
                '${date.day}/${date.month}/${date.year}',
              ),
              style: OutlinedButton.styleFrom(
                foregroundColor: ink,
                padding: const EdgeInsets.symmetric(
                  vertical: 15,
                ),
                alignment: Alignment.centerLeft,
              ),
            ),
            const SizedBox(height: 28),
            FilledButton.icon(
              onPressed: submit,
              icon: const Icon(Icons.save_outlined),
              label: Text(
                widget.initialItem == null
                    ? 'Simpan Transaksi'
                    : 'Simpan Perubahan',
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                ),
              ),
              style: FilledButton.styleFrom(
                backgroundColor: purple,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  vertical: 16,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(13),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
