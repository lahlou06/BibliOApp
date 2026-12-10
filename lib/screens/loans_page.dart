import 'package:flutter/material.dart';
import '../models/user.dart';
import '../services/loan_service.dart';
import '../theme/app_theme.dart';

class LoansPage extends StatefulWidget {
  final User user;

  const LoansPage({super.key, required this.user});

  @override
  State<LoansPage> createState() => _LoansPageState();
}

class _LoansPageState extends State<LoansPage> {
  List<Map<String, dynamic>> _loans = [];
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadLoans();
  }

  Future<void> _loadLoans() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final loans = await LoanService.instance.getLoans(widget.user.id!);

      if (!mounted) return;

      setState(() {
        _loans = loans;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _error = e.toString();
        _isLoading = false;
      });
    }
  }

  Future<void> _returnBook(int loanId) async {
    try {
      await LoanService.instance.returnBook(widget.user.id!, loanId);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Livre retourné avec succès'),
          backgroundColor: Colors.green,
        ),
      );

      await _loadLoans();
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString())),
      );
    }
  }

  String _formatDate(String date) {
    final value = DateTime.parse(date);

    return '${value.day.toString().padLeft(2, '0')}/'
        '${value.month.toString().padLeft(2, '0')}/'
        '${value.year}';
  }

  Widget _buildLoanCard(Map<String, dynamic> loan) {
    final active = loan['status'] == 'active';

    final overdue = active &&
        DateTime.parse(loan['due_date'] as String)
            .isBefore(DateTime.now());

    final statusColor = overdue
        ? Colors.redAccent
        : active
            ? AppTheme.secondary
            : Colors.green;

    return Card(
      color: AppTheme.surface,
      margin: const EdgeInsets.only(bottom: 16),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Row(
          children: [
            Container(
              width: 65,
              height: 95,
              decoration: BoxDecoration(
                color: Color(loan['color'] as int),
                borderRadius: BorderRadius.circular(8),
                boxShadow: const [
                  BoxShadow(
                    color: Colors.black45,
                    blurRadius: 10,
                    offset: Offset(4, 5),
                  ),
                ],
              ),
              child: const Icon(
                Icons.menu_book,
                color: Colors.white,
                size: 30,
              ),
            ),
            const SizedBox(width: 20),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    loan['title'] as String,
                    style: const TextStyle(
                      fontSize: 19,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(loan['author'] as String),
                  const SizedBox(height: 10),
                  Text(
                    'Emprunté le : '
                    '${_formatDate(loan['borrowed_at'] as String)}',
                  ),
                  Text(
                    'Date limite : '
                    '${_formatDate(loan['due_date'] as String)}',
                  ),
                  const SizedBox(height: 10),
                  Text(
                    overdue
                        ? 'En retard'
                        : active
                            ? 'En cours'
                            : 'Retourné',
                    style: TextStyle(
                      color: statusColor,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  if (active) ...[
                    const SizedBox(height: 12),
                    ElevatedButton.icon(
                      onPressed: () => _returnBook(loan['id'] as int),
                      icon: const Icon(Icons.assignment_return),
                      label: const Text('Retourner'),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final activeCount = _loans
        .where((loan) => loan['status'] == 'active')
        .length;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Mes emprunts'),
        actions: [
          IconButton(
            onPressed: _loadLoans,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: AppTheme.backgroundGradient,
        ),
        child: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : _error != null
                ? Center(child: Text(_error!))
                : Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Ma bibliothèque personnelle',
                          style: TextStyle(
                            fontSize: 28,
                            color: AppTheme.secondary,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          '$activeCount emprunt(s) en cours',
                          style: const TextStyle(fontSize: 17),
                        ),
                        const SizedBox(height: 25),
                        Expanded(
                          child: _loans.isEmpty
                              ? const Center(
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(
                                        Icons.library_books_outlined,
                                        size: 80,
                                        color: AppTheme.secondary,
                                      ),
                                      SizedBox(height: 20),
                                      Text(
                                        'Aucun emprunt pour le moment',
                                        style: TextStyle(fontSize: 20),
                                      ),
                                    ],
                                  ),
                                )
                              : ListView.builder(
                                  itemCount: _loans.length,
                                  itemBuilder: (context, index) {
                                    return _buildLoanCard(_loans[index]);
                                  },
                                ),
                        ),
                      ],
                    ),
                  ),
      ),
    );
  }
}