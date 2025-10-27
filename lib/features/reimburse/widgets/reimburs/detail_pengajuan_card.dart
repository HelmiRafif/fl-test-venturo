import 'package:flutter/material.dart';

class DetailPengajuanCard extends StatelessWidget {
  final GlobalKey<FormState> formKey;
  final TextEditingController tanggalController;
  final TextEditingController detailController;
  final String? selectedJenisKlaim;
  final DateTime? selectedDate;
  final List<String> jenisKlaimOptions;
  final VoidCallback onSelectDate;
  final ValueChanged<String?> onJenisKlaimChanged;

  const DetailPengajuanCard({
    super.key,
    required this.formKey,
    required this.tanggalController,
    required this.detailController,
    required this.selectedJenisKlaim,
    required this.selectedDate,
    required this.jenisKlaimOptions,
    required this.onSelectDate,
    required this.onJenisKlaimChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      color: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Detail Pengajuan', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
            const SizedBox(height: 16),

            // Tanggal
            _buildFieldLabel('Tanggal'),
            const SizedBox(height: 8),
            TextFormField(
              controller: tanggalController,
              readOnly: true,
              decoration: _buildInputDecoration(hintText: 'Pilih tanggal', suffixIcon: const Icon(Icons.calendar_today)),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Tanggal harus diisi';
                }
                return null;
              },
              onTap: onSelectDate,
            ),
            const SizedBox(height: 16),

            // Jenis Klaim
            _buildFieldLabel('Jenis Klaim'),
            const SizedBox(height: 8),
            DropdownButtonFormField<String>(
              value: selectedJenisKlaim,
              hint: const Text('Pilih jenis klaim'),
              decoration: _buildInputDecoration(),
              items: jenisKlaimOptions.map((String value) {
                return DropdownMenuItem<String>(value: value, child: Text(value));
              }).toList(),
              onChanged: onJenisKlaimChanged,
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Jenis klaim harus dipilih';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),

            // Detail
            _buildFieldLabel('Detail'),
            const SizedBox(height: 8),
            TextFormField(
              controller: detailController,
              maxLines: 3,
              decoration: _buildInputDecoration(hintText: 'Masukkan detail pengajuan'),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Detail harus diisi';
                }
                return null;
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFieldLabel(String label) {
    return Text(label, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500));
  }

  InputDecoration _buildInputDecoration({String? hintText, Widget? suffixIcon}) {
    return InputDecoration(
      hintText: hintText,
      suffixIcon: suffixIcon,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: BorderSide(color: Colors.grey[300]!),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: BorderSide(color: Colors.grey[300]!),
      ),
    );
  }
}
