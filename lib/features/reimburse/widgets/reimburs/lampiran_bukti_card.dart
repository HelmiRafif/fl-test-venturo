import 'package:flutter/material.dart';
import 'selected_file_card.dart';

class LampiranBuktiCard extends StatelessWidget {
  final List<String> buktiFileNames;
  final String nominalText;
  final VoidCallback onAddItem;
  final Function(int) onRemoveFile;

  const LampiranBuktiCard({super.key, required this.buktiFileNames, required this.nominalText, required this.onAddItem, required this.onRemoveFile});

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
            const Text('Lampiran Bukti', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
            const SizedBox(height: 16),

            // List lampiran yang sudah ditambah
            ...buktiFileNames.asMap().entries.map(
              (entry) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: SelectedFileCard(fileName: entry.value, nominal: nominalText, onRemove: () => onRemoveFile(entry.key)),
              ),
            ),

            // Tombol tambah lampiran
            _buildAddItemButton(),

            const SizedBox(height: 8),

            // Info text
            Text(
              'Nominal dan keterangan akan diisi melalui modal "Tambah Item"',
              style: TextStyle(fontSize: 12, color: Colors.grey[600], fontStyle: FontStyle.italic),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAddItemButton() {
    return GestureDetector(
      onTap: onAddItem,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          border: Border.all(color: Colors.grey[300]!, style: BorderStyle.solid),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.add, color: Colors.grey[600]),
            const SizedBox(width: 8),
            Text('Tambah Item', style: TextStyle(color: Colors.grey[600], fontSize: 14)),
          ],
        ),
      ),
    );
  }
}
