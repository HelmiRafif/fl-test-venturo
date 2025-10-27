import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/reimburs_model.dart';
import '../services/reimburs_service.dart';
import '../widgets/reimburs/detail_pengajuan_card.dart';
import '../widgets/reimburs/lampiran_bukti_card.dart';
import '../widgets/reimburs/bukti_modal.dart';
import 'reimburs_list_page.dart';

class ReimbursFormPage extends StatefulWidget {
  final ReimbursModel? reimburs;

  const ReimbursFormPage({super.key, this.reimburs});

  @override
  State<ReimbursFormPage> createState() => _ReimbursFormPageState();
}

class _ReimbursFormPageState extends State<ReimbursFormPage> {
  final _formKey = GlobalKey<FormState>();
  final _tanggalController = TextEditingController();
  final _detailController = TextEditingController();
  final _nominalController = TextEditingController();
  final _keteranganController = TextEditingController();

  String? _selectedJenisKlaim;
  List<String> _buktiFilePaths = [];
  List<String> _buktiFileNames = [];
  List<String> _buktiFileTypes = [];
  DateTime? _selectedDate;
  bool _isLoading = false;

  final List<String> _jenisKlaimOptions = ['Alat Kantor', 'Transport', 'Makan', 'Hotel', 'Lainnya'];

  @override
  void initState() {
    super.initState();
    if (widget.reimburs != null) {
      _populateFormWithExistingData();
    }
  }

  void _populateFormWithExistingData() {
    final reimburs = widget.reimburs!;
    _selectedDate = reimburs.tanggal;
    _tanggalController.text = DateFormat('dd MMM yyyy').format(reimburs.tanggal);
    _selectedJenisKlaim = reimburs.jenisKlaim;
    _detailController.text = reimburs.detail;
    _buktiFilePaths = reimburs.buktiFilePaths ?? [];
    _buktiFileNames = reimburs.buktiFileNames ?? [];
    _buktiFileTypes = reimburs.buktiFileTypes ?? [];
    _nominalController.text = reimburs.nominal.toString();
    _keteranganController.text = reimburs.keterangan;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        backgroundColor: const Color(0xFF1E88E5),
        foregroundColor: Colors.white,
        title: const Text('Pengajuan Reimburs', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
        centerTitle: true,
        elevation: 0,
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              DetailPengajuanCard(
                formKey: _formKey,
                tanggalController: _tanggalController,
                detailController: _detailController,
                selectedJenisKlaim: _selectedJenisKlaim,
                selectedDate: _selectedDate,
                jenisKlaimOptions: _jenisKlaimOptions,
                onSelectDate: _selectDate,
                onJenisKlaimChanged: (String? value) {
                  setState(() {
                    _selectedJenisKlaim = value;
                  });
                },
              ),
              const SizedBox(height: 16),
              LampiranBuktiCard(
                buktiFileNames: _buktiFileNames,
                nominalText: _nominalController.text,
                onAddItem: _showBuktiModal,
                onRemoveFile: (int index) {
                  setState(() {
                    _buktiFilePaths.removeAt(index);
                    _buktiFileNames.removeAt(index);
                    _buktiFileTypes.removeAt(index);
                  });
                },
              ),
              const SizedBox(height: 24),
              _buildSubmitButton(),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  void _showBuktiModal() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => BuktiModal(
        initialFileNames: _buktiFileNames,
        initialFilePaths: _buktiFilePaths,
        initialFileTypes: _buktiFileTypes,
        initialNominal: _nominalController.text,
        initialKeterangan: _keteranganController.text,
        onSave: (filePaths, fileNames, fileTypes, nominal, keterangan) {
          setState(() {
            _buktiFilePaths = filePaths;
            _buktiFileNames = fileNames;
            _buktiFileTypes = fileTypes;
            _nominalController.text = nominal;
            _keteranganController.text = keterangan;
          });
        },
      ),
    );
  }

  Widget _buildSubmitButton() {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: _isLoading ? null : _submitForm,
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF1E88E5),
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
        child: _isLoading
            ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2, valueColor: AlwaysStoppedAnimation<Color>(Colors.white)))
            : Text(widget.reimburs != null ? 'Update Request' : 'Submit Request', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
      ),
    );
  }

  Future<void> _selectDate() async {
    final DateTime? picked = await showDatePicker(context: context, initialDate: _selectedDate ?? DateTime.now(), firstDate: DateTime(2020), lastDate: DateTime(2030));
    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
        _tanggalController.text = DateFormat('dd MMM yyyy').format(picked);
      });
    }
  }

  Future<void> _submitForm() async {
    // Validasi khusus untuk nominal dan keterangan
    if (_nominalController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Nominal harus diisi melalui modal Bukti dan Nominal'), backgroundColor: Colors.red));
      return;
    }

    if (_keteranganController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Keterangan harus diisi melalui modal Bukti dan Nominal'), backgroundColor: Colors.red));
      return;
    }

    if (_formKey.currentState!.validate()) {
      setState(() {
        _isLoading = true;
      });

      try {
        final now = DateTime.now();
        final reimburs = ReimbursModel(
          id: widget.reimburs?.id ?? DateTime.now().millisecondsSinceEpoch.toString(),
          tanggal: _selectedDate!,
          jenisKlaim: _selectedJenisKlaim!,
          detail: _detailController.text,
          buktiFilePaths: _buktiFilePaths.isNotEmpty ? _buktiFilePaths : null,
          buktiFileNames: _buktiFileNames.isNotEmpty ? _buktiFileNames : null,
          buktiFileTypes: _buktiFileTypes.isNotEmpty ? _buktiFileTypes : null,
          nominal: double.parse(_nominalController.text),
          keterangan: _keteranganController.text,
          createdAt: widget.reimburs?.createdAt ?? now,
          updatedAt: now,
        );

        await ReimbursService.saveReimburs(reimburs);

        if (mounted) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text(widget.reimburs != null ? 'Reimburs berhasil diupdate!' : 'Reimburs berhasil disimpan!'), backgroundColor: Colors.green));

          // Navigate back or to list page
          if (widget.reimburs != null) {
            // If editing, go back to previous page
            Navigator.of(context).pop();
          } else {
            // If creating new, go to list page
            Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (context) => const ReimbursListPage()));
          }
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red));
        }
      } finally {
        if (mounted) {
          setState(() {
            _isLoading = false;
          });
        }
      }
    }
  }

  @override
  void dispose() {
    _tanggalController.dispose();
    _detailController.dispose();
    _nominalController.dispose();
    _keteranganController.dispose();
    super.dispose();
  }
}
