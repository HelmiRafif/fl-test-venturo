import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';

class BuktiModal extends StatefulWidget {
  final List<String> initialFileNames;
  final List<String> initialFilePaths;
  final List<String> initialFileTypes;
  final String initialNominal;
  final String initialKeterangan;
  final Function(List<String>, List<String>, List<String>, String, String) onSave;

  const BuktiModal({
    super.key,
    required this.initialFileNames,
    required this.initialFilePaths,
    required this.initialFileTypes,
    required this.initialNominal,
    required this.initialKeterangan,
    required this.onSave,
  });

  @override
  State<BuktiModal> createState() => _BuktiModalState();
}

class _BuktiModalState extends State<BuktiModal> {
  late List<String> _tempBuktiFileNames;
  late List<String> _tempBuktiFilePaths;
  late List<String> _tempBuktiFileTypes;
  late TextEditingController _modalNominalController;
  late TextEditingController _modalKeteranganController;

  @override
  void initState() {
    super.initState();
    _tempBuktiFileNames = List.from(widget.initialFileNames);
    _tempBuktiFilePaths = List.from(widget.initialFilePaths);
    _tempBuktiFileTypes = List.from(widget.initialFileTypes);
    _modalNominalController = TextEditingController(text: widget.initialNominal);
    _modalKeteranganController = TextEditingController(text: widget.initialKeterangan);
  }

  @override
  void dispose() {
    _modalNominalController.dispose();
    _modalKeteranganController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.8,
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.only(topLeft: Radius.circular(20), topRight: Radius.circular(20)),
      ),
      child: Column(
        children: [
          _buildHeader(),
          Expanded(child: _buildContent()),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: const BoxDecoration(
        color: Color(0xFF1E88E5),
        borderRadius: BorderRadius.only(topLeft: Radius.circular(20), topRight: Radius.circular(20)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const Text(
            'Bukti dan Nominal',
            style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w600),
          ),
          IconButton(
            icon: const Icon(Icons.close, color: Colors.white),
            onPressed: () => Navigator.pop(context),
          ),
        ],
      ),
    );
  }

  Widget _buildContent() {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildBuktiFotoSection(),
          const SizedBox(height: 20),
          _buildNominalSection(),
          const SizedBox(height: 20),
          _buildKeteranganSection(),
          const Spacer(),
          _buildSaveButton(),
        ],
      ),
    );
  }

  Widget _buildBuktiFotoSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Bukti Foto', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500)),
        const SizedBox(height: 8),

        // Selected files list
        ..._tempBuktiFileNames.asMap().entries.map((entry) => _buildSelectedFileItem(entry.key, entry.value)),

        // File upload area
        _buildFileUploadArea(),
      ],
    );
  }

  Widget _buildSelectedFileItem(int index, String fileName) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.blue[50],
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: Colors.blue[200]!),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(color: Colors.grey[800], borderRadius: BorderRadius.circular(6)),
              child: const Icon(Icons.description, color: Colors.white, size: 20),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                fileName,
                style: const TextStyle(fontWeight: FontWeight.w500, fontSize: 14),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            IconButton(
              icon: const Icon(Icons.close, size: 18),
              onPressed: () {
                setState(() {
                  _tempBuktiFilePaths.removeAt(index);
                  _tempBuktiFileNames.removeAt(index);
                  _tempBuktiFileTypes.removeAt(index);
                });
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFileUploadArea() {
    return GestureDetector(
      onTap: _pickFiles,
      child: _tempBuktiFileNames.isEmpty
          ? Container(
              width: double.infinity,
              height: 120,
              decoration: BoxDecoration(
                color: Colors.grey[50],
                border: Border.all(color: Colors.grey[300]!),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.add_a_photo, size: 40, color: Colors.grey[600]),
                  const SizedBox(height: 8),
                  Text(
                    'Klik untuk upload file dan isi nominal',
                    style: TextStyle(color: Colors.grey[600], fontSize: 12),
                    textAlign: TextAlign.center,
                  ),
                  Text('PNG, JPG hingga 5MB', style: TextStyle(color: Colors.grey[400], fontSize: 10)),
                ],
              ),
            )
          : Center(
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(border: Border.all(width: 1), borderRadius: BorderRadius.circular(8)),
                    child: const Icon(Icons.add),
                  ),
                  const SizedBox(width: 12),
                  const Text('Tambah Lampiran Lain', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500)),
                ],
              ),
            ),
    );
  }

  Widget _buildNominalSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Nominal', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500)),
        const SizedBox(height: 8),
        TextField(
          controller: _modalNominalController,
          keyboardType: TextInputType.number,
          decoration: InputDecoration(
            hintText: 'Masukkan nominal disini',
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(color: Colors.grey[300]!),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(color: Colors.grey[300]!),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildKeteranganSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Keterangan', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500)),
        const SizedBox(height: 8),
        TextFormField(
          controller: _modalKeteranganController,
          maxLines: 3,
          decoration: InputDecoration(
            hintText: 'Masukkan keterangan pengajuan',
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(color: Colors.grey[300]!),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(color: Colors.grey[300]!),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSaveButton() {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: _handleSave,
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF1E88E5),
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
        child: const Text('Simpan', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
      ),
    );
  }

  Future<void> _pickFiles() async {
    FilePickerResult? result = await FilePicker.platform.pickFiles(allowMultiple: true, type: FileType.custom, allowedExtensions: ['png', 'jpg', 'jpeg', 'pdf']);

    if (result != null) {
      setState(() {
        for (var file in result.files) {
          if (file.path != null) {
            _tempBuktiFilePaths.add(file.path!);
            _tempBuktiFileNames.add(file.name);
            _tempBuktiFileTypes.add(file.extension ?? '');
          }
        }
      });
    }
  }

  void _handleSave() {
    // Validation
    if (_modalNominalController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Nominal harus diisi'), backgroundColor: Colors.red));
      return;
    }

    if (_modalKeteranganController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Keterangan harus diisi'), backgroundColor: Colors.red));
      return;
    }

    // Save data
    widget.onSave(_tempBuktiFilePaths, _tempBuktiFileNames, _tempBuktiFileTypes, _modalNominalController.text, _modalKeteranganController.text);

    Navigator.pop(context);
  }
}
