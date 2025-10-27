import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/reimburs_model.dart';
import '../services/reimburs_service.dart';
import 'reimburs_form_page.dart';
import 'reimburs_detail_page.dart';

class ReimbursListPage extends StatefulWidget {
  const ReimbursListPage({super.key});

  @override
  State<ReimbursListPage> createState() => _ReimbursListPageState();
}

class _ReimbursListPageState extends State<ReimbursListPage> {
  List<ReimbursModel> _reimbursList = [];
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadReimbursData();
  }

  Future<void> _loadReimbursData() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final reimbursList = await ReimbursService.getAllReimburs();
      setState(() {
        _reimbursList = reimbursList;
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error loading data: $e'), backgroundColor: Colors.red));
      }
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        backgroundColor: const Color(0xFF1E88E5),
        foregroundColor: Colors.white,
        title: const Text('Daftar Reimburs', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
        centerTitle: true,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () {
              Navigator.of(context).push(MaterialPageRoute(builder: (context) => const ReimbursFormPage())).then((_) => _loadReimbursData());
            },
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _reimbursList.isEmpty
          ? _buildEmptyState()
          : _buildReimbursList(),
      floatingActionButton: FloatingActionButton(
        backgroundColor: const Color(0xFF1E88E5),
        foregroundColor: Colors.white,
        onPressed: () {
          Navigator.of(context).push(MaterialPageRoute(builder: (context) => const ReimbursFormPage())).then((_) => _loadReimbursData());
        },
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.receipt_long, size: 80, color: Colors.grey[400]),
          const SizedBox(height: 16),
          Text(
            'Belum ada data reimburs',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w500, color: Colors.grey[600]),
          ),
          const SizedBox(height: 8),
          Text('Tap tombol + untuk membuat pengajuan baru', style: TextStyle(fontSize: 14, color: Colors.grey[500])),
        ],
      ),
    );
  }

  Widget _buildReimbursList() {
    return RefreshIndicator(
      onRefresh: _loadReimbursData,
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: _reimbursList.length,
        itemBuilder: (context, index) {
          final reimburs = _reimbursList[index];
          return _buildReimbursCard(reimburs);
        },
      ),
    );
  }

  Widget _buildReimbursCard(ReimbursModel reimburs) {
    return Card(
      elevation: 2,
      margin: const EdgeInsets.only(bottom: 12),
      color: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: InkWell(
        onTap: () => _showReimbursDetail(reimburs),
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(color: Colors.blue[100], borderRadius: BorderRadius.circular(12)),
                    child: Text(
                      reimburs.jenisKlaim,
                      style: TextStyle(color: Colors.blue[800], fontSize: 12, fontWeight: FontWeight.w500),
                    ),
                  ),
                  Text(DateFormat('dd MMM yyyy').format(reimburs.tanggal), style: TextStyle(color: Colors.grey[600], fontSize: 12)),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                reimburs.detail,
                style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Rp ${NumberFormat('#,###').format(reimburs.nominal)}',
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: Color(0xFF1E88E5)),
                  ),
                  Row(
                    children: [
                      if (reimburs.buktiFileNames != null && reimburs.buktiFileNames!.isNotEmpty)
                        Container(
                          padding: const EdgeInsets.all(4),
                          decoration: BoxDecoration(color: Colors.green[100], borderRadius: BorderRadius.circular(4)),
                          child: Icon(Icons.attach_file, size: 16, color: Colors.green[700]),
                        ),
                      const SizedBox(width: 8),
                      Icon(Icons.chevron_right, color: Colors.grey[400]),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showReimbursDetail(ReimbursModel reimburs) {
    Navigator.of(context).push(MaterialPageRoute(builder: (context) => ReimbursDetailPage(reimburs: reimburs))).then((_) => _loadReimbursData());
  }
}
