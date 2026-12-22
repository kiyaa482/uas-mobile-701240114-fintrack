import 'package:flutter/material.dart';

import '../constants/app_colors.dart';
import '../models/transaction_item.dart';

class AddTransactionScreen extends StatefulWidget {
  final TransactionItem? initialItem;

  const AddTransactionScreen({
    super.key,
    this.initialItem,
  });

  @override
  State<AddTransactionScreen> createState() => _AddTransactionScreenState();
}

class _AddTransactionScreenState extends State<AddTransactionScreen> {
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
      amountController.text.replaceAll('.', '').replaceAll(',', ''),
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

  Widget label(String text) {
    return Text(
      text,
      style: const TextStyle(
        fontWeight: FontWeight.w600,
        color: ink,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.initialItem == null ? 'Tambah Transaksi' : 'Edit Transaksi',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: Form(
        key: formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            label('Jenis Transaksi'),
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
            label('Nama transaksi'),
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
            label('Nominal (Rp)'),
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
                  (value ?? '').replaceAll('.', '').replaceAll(',', ''),
                );

                if (parsed == null || parsed <= 0) {
                  return 'Masukkan nominal lebih dari 0.';
                }

                return null;
              },
            ),
            const SizedBox(height: 18),
            label('Kategori'),
            const SizedBox(height: 8),
            DropdownButtonFormField<String>(
              key: ValueKey(isIncome),
              initialValue:
                  categories.contains(category) ? category : categories.first,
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
            label('Tanggal'),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              onPressed: chooseDate,
              icon: const Icon(Icons.calendar_today_outlined),
              label: Text('${date.day}/${date.month}/${date.year}'),
              style: OutlinedButton.styleFrom(
                foregroundColor: ink,
                padding: const EdgeInsets.symmetric(vertical: 15),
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
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              style: FilledButton.styleFrom(
                backgroundColor: purple,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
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