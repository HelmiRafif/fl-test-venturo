import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:photo_view/photo_view.dart';
import 'package:open_file/open_file.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:flutter_pdfview/flutter_pdfview.dart';
import 'dart:io';
import '../models/reimburs_model.dart';
import '../services/reimburs_service.dart';
import 'reimburs_form_page.dart';

class ReimbursDetailPage extends StatefulWidget {
  final ReimbursModel reimburs;

  const ReimbursDetailPage({super.key, required this.reimburs});

  @override
  State<ReimbursDetailPage> createState() => _ReimbursDetailPageState();
}

class _ReimbursDetailPageState extends State<ReimbursDetailPage> {
  late ReimbursModel _currentReimburs;
  bool _isDeleting = false;

  @override
  void initState() {
    super.initState();
    _currentReimburs = widget.reimburs;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        backgroundColor: const Color(0xFF1E88E5),
        foregroundColor: Colors.white,
        title: const Text('Detail Reimburs', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
        centerTitle: true,
        elevation: 0,
        actions: [
          PopupMenuButton<String>(
            icon: const Icon(Icons.more_vert),
            onSelected: (value) {
              if (value == 'edit') {
                _editReimburs();
              } else if (value == 'delete') {
                _showDeleteConfirmation();
              }
            },
            itemBuilder: (BuildContext context) => [
              const PopupMenuItem<String>(
                value: 'edit',
                child: Row(
                  children: [
                    Icon(Icons.edit, color: Colors.blue),
                    SizedBox(width: 8),
                    Text('Edit'),
                  ],
                ),
              ),
              const PopupMenuItem<String>(
                value: 'delete',
                child: Row(
                  children: [
                    Icon(Icons.delete, color: Colors.red),
                    SizedBox(width: 8),
                    Text('Delete'),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [_buildDetailCard(), const SizedBox(height: 16), _buildLampiranCard(), const SizedBox(height: 24), _buildActionButtons()],
        ),
      ),
    );
  }

  Widget _buildDetailCard() {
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

            _buildDetailRow('Tanggal', DateFormat('dd MMM yyyy').format(_currentReimburs.tanggal)),
            _buildDetailRow('Jenis Klaim', _currentReimburs.jenisKlaim),
            _buildDetailRow('Detail', _currentReimburs.detail),
            _buildDetailRow('Nominal', 'Rp ${NumberFormat('#,###').format(_currentReimburs.nominal)}'),
            _buildDetailRow('Keterangan', _currentReimburs.keterangan),

            const SizedBox(height: 12),
            const Divider(),
            const SizedBox(height: 8),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Dibuat', style: TextStyle(fontSize: 12, color: Colors.grey[600])),
                Text(DateFormat('dd MMM yyyy, HH:mm').format(_currentReimburs.createdAt), style: TextStyle(fontSize: 12, color: Colors.grey[600])),
              ],
            ),
            const SizedBox(height: 4),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Terakhir diupdate', style: TextStyle(fontSize: 12, color: Colors.grey[600])),
                Text(DateFormat('dd MMM yyyy, HH:mm').format(_currentReimburs.updatedAt), style: TextStyle(fontSize: 12, color: Colors.grey[600])),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(label, style: TextStyle(fontSize: 14, color: Colors.grey[600])),
          ),
          const Text(': '),
          Expanded(
            child: Text(value, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500)),
          ),
        ],
      ),
    );
  }

  Widget _buildLampiranCard() {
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

            if (_currentReimburs.buktiFileNames != null && _currentReimburs.buktiFileNames!.isNotEmpty)
              ..._currentReimburs.buktiFileNames!.asMap().entries.map(
                (entry) => Padding(
                  padding: EdgeInsets.only(bottom: entry.key < _currentReimburs.buktiFileNames!.length - 1 ? 8 : 0),
                  child: InkWell(
                    onTap: () => _openFile(entry.value, entry.key),
                    borderRadius: BorderRadius.circular(8),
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
                            child: Icon(_getFileIcon(entry.key), color: Colors.white, size: 20),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(entry.value, style: const TextStyle(fontWeight: FontWeight.w500, fontSize: 14)),
                                const SizedBox(height: 4),
                                Text(
                                  'File Type: ${(_currentReimburs.buktiFileTypes != null && entry.key < _currentReimburs.buktiFileTypes!.length) ? _currentReimburs.buktiFileTypes![entry.key].toUpperCase() : 'Unknown'}',
                                  style: TextStyle(color: Colors.grey[600], fontSize: 12),
                                ),
                              ],
                            ),
                          ),
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.visibility, color: Colors.blue[600], size: 18),
                              const SizedBox(width: 4),
                              Text(
                                'Lihat',
                                style: TextStyle(color: Colors.blue[600], fontSize: 12, fontWeight: FontWeight.w500),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              )
            else
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.grey[100],
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.grey[300]!),
                ),
                child: Column(
                  children: [
                    Icon(Icons.file_present, size: 32, color: Colors.grey[400]),
                    const SizedBox(height: 8),
                    Text('Tidak ada lampiran', style: TextStyle(color: Colors.grey[600], fontSize: 14)),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionButtons() {
    return Row(
      children: [
        Expanded(
          child: OutlinedButton.icon(
            onPressed: _editReimburs,
            icon: const Icon(Icons.edit),
            label: const Text('Edit'),
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 12),
              side: const BorderSide(color: Color(0xFF1E88E5)),
              foregroundColor: const Color(0xFF1E88E5),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: ElevatedButton.icon(
            onPressed: _isDeleting ? null : _showDeleteConfirmation,
            icon: _isDeleting
                ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2, valueColor: AlwaysStoppedAnimation<Color>(Colors.white)))
                : const Icon(Icons.delete),
            label: Text(_isDeleting ? 'Deleting...' : 'Delete'),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red, foregroundColor: Colors.white, padding: const EdgeInsets.symmetric(vertical: 12)),
          ),
        ),
      ],
    );
  }

  void _editReimburs() {
    showModalBottomSheet(context: context, isScrollControlled: true, backgroundColor: Colors.transparent, builder: (context) => _buildEditModal());
  }

  Widget _buildEditModal() {
    return DraggableScrollableSheet(
      initialChildSize: 0.9,
      minChildSize: 0.5,
      maxChildSize: 0.95,
      builder: (context, scrollController) {
        return Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.only(topLeft: Radius.circular(20), topRight: Radius.circular(20)),
          ),
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: const BoxDecoration(
                  color: Color(0xFF1E88E5),
                  borderRadius: BorderRadius.only(topLeft: Radius.circular(20), topRight: Radius.circular(20)),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Edit Reimburs',
                      style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w600),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close, color: Colors.white),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ],
                ),
              ),
              Expanded(child: ReimbursFormPage(reimburs: _currentReimburs)),
            ],
          ),
        );
      },
    );
  }

  void _showDeleteConfirmation() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Hapus Reimburs'),
          content: const Text('Apakah Anda yakin ingin menghapus data reimburs ini?'),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text('Batal')),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
                _deleteReimburs();
              },
              style: ElevatedButton.styleFrom(backgroundColor: Colors.red, foregroundColor: Colors.white),
              child: const Text('Hapus'),
            ),
          ],
        );
      },
    );
  }

  Future<void> _deleteReimburs() async {
    setState(() {
      _isDeleting = true;
    });

    try {
      await ReimbursService.deleteReimburs(_currentReimburs.id);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Reimburs berhasil dihapus!'), backgroundColor: Colors.green));
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red));
      }
    } finally {
      if (mounted) {
        setState(() {
          _isDeleting = false;
        });
      }
    }
  }

  IconData _getFileIcon(int index) {
    if (_currentReimburs.buktiFileTypes != null && index < _currentReimburs.buktiFileTypes!.length) {
      String fileType = _currentReimburs.buktiFileTypes![index].toLowerCase();

      if (['jpg', 'jpeg', 'png', 'gif', 'bmp', 'webp'].contains(fileType)) {
        return Icons.image;
      } else if (['pdf'].contains(fileType)) {
        return Icons.picture_as_pdf;
      } else if (['doc', 'docx'].contains(fileType)) {
        return Icons.description;
      } else if (['xls', 'xlsx'].contains(fileType)) {
        return Icons.table_chart;
      } else if (['txt'].contains(fileType)) {
        return Icons.text_snippet;
      }
    }
    return Icons.insert_drive_file;
  }

  void _openFile(String fileName, int index) {
    if (_currentReimburs.buktiFilePaths != null && index < _currentReimburs.buktiFilePaths!.length) {
      String filePath = _currentReimburs.buktiFilePaths![index];

      // Check if file exists
      File file = File(filePath);
      if (!file.existsSync()) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('File tidak ditemukan'), backgroundColor: Colors.red));
        return;
      }

      // Determine if it's an image or document
      String? fileType = _currentReimburs.buktiFileTypes != null && index < _currentReimburs.buktiFileTypes!.length ? _currentReimburs.buktiFileTypes![index].toLowerCase() : null;

      if (fileType != null && ['jpg', 'jpeg', 'png', 'gif', 'bmp', 'webp'].contains(fileType)) {
        // Open image in photo viewer
        _showImageViewer(filePath, fileName);
      } else if (fileType == 'pdf') {
        _showPdfViewer(filePath, fileName);
      } else {
        // Open document with default app
        _openDocument(filePath);
      }
    } else {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Path file tidak tersedia'), backgroundColor: Colors.red));
    }
  }

  void _showImageViewer(String imagePath, String fileName) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => Scaffold(
          backgroundColor: Colors.black,
          appBar: AppBar(
            backgroundColor: Colors.black,
            foregroundColor: Colors.white,
            title: Text(fileName, style: const TextStyle(fontSize: 16)),
            centerTitle: true,
          ),
          body: PhotoView(
            imageProvider: FileImage(File(imagePath)),
            minScale: PhotoViewComputedScale.contained,
            maxScale: PhotoViewComputedScale.covered * 3.0,
            initialScale: PhotoViewComputedScale.contained,
            heroAttributes: PhotoViewHeroAttributes(tag: fileName),
            loadingBuilder: (context, event) => const Center(child: CircularProgressIndicator(color: Colors.white)),
            errorBuilder: (context, error, stackTrace) => const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.error, color: Colors.white, size: 48),
                  SizedBox(height: 16),
                  Text('Gagal memuat gambar', style: TextStyle(color: Colors.white)),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _openDocument(String filePath) async {
    try {
      // First try using OpenFile
      final result = await OpenFile.open(filePath);

      if (result.type != ResultType.done) {
        // If OpenFile fails, try using url_launcher as fallback
        await _openWithUrlLauncher(filePath);
      }
    } catch (e) {
      // If OpenFile throws an exception (like MissingPluginException), try url_launcher
      if (e.toString().contains('MissingPluginException')) {
        await _openWithUrlLauncher(filePath);
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error membuka file: $e'), backgroundColor: Colors.red));
        }
      }
    }
  }

  void _showPdfViewer(String filePath, String fileName) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => _PdfViewerPage(filePath: filePath, fileName: fileName),
      ),
    );
  }

  Future<void> _openWithUrlLauncher(String filePath) async {
    try {
      final uri = Uri.file(filePath);
      final canLaunch = await canLaunchUrl(uri);

      if (canLaunch) {
        await launchUrl(uri);
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Tidak ada aplikasi yang bisa membuka file ini'), backgroundColor: Colors.orange));
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Gagal membuka file: $e'), backgroundColor: Colors.red));
      }
    }
  }
}

class _PdfViewerPage extends StatefulWidget {
  final String filePath;
  final String fileName;
  const _PdfViewerPage({required this.filePath, required this.fileName});

  @override
  State<_PdfViewerPage> createState() => _PdfViewerPageState();
}

class _PdfViewerPageState extends State<_PdfViewerPage> {
  bool _isLoading = true;
  int _totalPages = 0;
  int _currentPage = 0;
  String? _error;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        title: Text(widget.fileName, style: const TextStyle(fontSize: 16)),
        centerTitle: true,
      ),
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          PDFView(
            filePath: widget.filePath,
            enableSwipe: true,
            swipeHorizontal: false,
            autoSpacing: true,
            pageFling: true,
            onRender: (pages) {
              setState(() {
                _totalPages = pages ?? 0;
                _isLoading = false;
              });
            },
            onViewCreated: (controller) {},
            onPageChanged: (page, total) {
              setState(() {
                _currentPage = (page ?? 0) + 1;
                _totalPages = total ?? _totalPages;
              });
            },
            onError: (error) {
              setState(() {
                _error = error.toString();
                _isLoading = false;
              });
              ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Gagal memuat PDF: $error'), backgroundColor: Colors.red));
            },
            onPageError: (page, error) {
              setState(() {
                _error = 'Halaman $page: $error';
                _isLoading = false;
              });
              ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Gagal memuat halaman $page: $error'), backgroundColor: Colors.red));
            },
          ),
          if (_isLoading) const Center(child: CircularProgressIndicator(color: Colors.white)),
          if (_error != null)
            Center(
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.error, color: Colors.red, size: 48),
                    const SizedBox(height: 16),
                    Text(
                      'Gagal memuat PDF',
                      style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      _error!,
                      style: const TextStyle(color: Colors.white),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            ),
          if (!_isLoading && _error == null)
            Positioned(
              bottom: 16,
              left: 0,
              right: 0,
              child: Center(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  decoration: BoxDecoration(color: Colors.black.withOpacity(0.7), borderRadius: BorderRadius.circular(20)),
                  child: Text('Halaman $_currentPage / $_totalPages', style: const TextStyle(color: Colors.white, fontSize: 14)),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
