import 'package:flutter/material.dart';

import '../../../../core/errors/api_exception.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text.dart';
import '../../../auth/presentation/auth_scope.dart';
import '../../data/models/flashcard.dart';
import '../../data/repositories/flashcard_repository.dart';

class FlashcardScreen extends StatefulWidget {
  const FlashcardScreen({super.key, required this.repository});

  final FlashcardRepository repository;

  @override
  State<FlashcardScreen> createState() => _FlashcardScreenState();
}

class _FlashcardScreenState extends State<FlashcardScreen> {
  final _searchController = TextEditingController();

  String? _token;
  String _selectedSubject = 'Semua';
  int _currentIndex = 0;
  bool _showAnswer = false;

  List<Flashcard> _cards = [];

  bool _initialized = false;
  bool _isLoading = true;
  bool _isMutating = false;

  String? _errorMessage;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    if (_initialized) return;
    _initialized = true;

    _token = AuthScope.read(context).session?.token;
    _loadFlashcards();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  String get _authToken {
    final token = _token;

    if (token == null || token.isEmpty) {
      throw const ApiException(
        code: 'UNAUTHORIZED',
        message: 'Sesi login tidak ditemukan. Silakan login kembali.',
      );
    }

    return token;
  }

  List<String> get _subjectOptions {
    final subjects = _cards.map((card) => card.subject).toSet().toList()
      ..sort();

    return subjects;
  }

  List<Flashcard> get _filteredCards {
    final query = _searchController.text.trim().toLowerCase();

    return _cards.where((card) {
      final matchesSubject =
          _selectedSubject == 'Semua' || card.subject == _selectedSubject;

      final matchesSearch =
          query.isEmpty ||
          card.question.toLowerCase().contains(query) ||
          card.answer.toLowerCase().contains(query) ||
          card.subject.toLowerCase().contains(query);

      return matchesSubject && matchesSearch;
    }).toList();
  }

  Flashcard? get _currentCard {
    final cards = _filteredCards;

    if (cards.isEmpty) return null;
    if (_currentIndex >= cards.length) return cards.first;

    return cards[_currentIndex];
  }

  Future<void> _loadFlashcards() async {
    if (!mounted) return;

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final cards = await widget.repository.list(_authToken);

      if (!mounted) return;

      setState(() {
        _cards = cards;
        _currentIndex = 0;
        _showAnswer = false;

        if (_selectedSubject != 'Semua' &&
            !_subjectOptions.contains(_selectedSubject)) {
          _selectedSubject = 'Semua';
        }
      });
    } catch (error) {
      if (!mounted) return;

      setState(() {
        _errorMessage = _errorText(error);
      });
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  String _errorText(Object error) {
    if (error is ApiException) {
      return error.message;
    }

    return 'Terjadi kesalahan. Periksa koneksi dan coba lagi.';
  }

  void _showMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text(message), behavior: SnackBarBehavior.floating),
      );
  }

  void _resetStudyPosition() {
    setState(() {
      _currentIndex = 0;
      _showAnswer = false;
    });
  }

  void _nextCard() {
    final total = _filteredCards.length;

    if (total == 0) return;

    setState(() {
      _currentIndex = (_currentIndex + 1) % total;
      _showAnswer = false;
    });
  }

  void _previousCard() {
    final total = _filteredCards.length;

    if (total == 0) return;

    setState(() {
      _currentIndex = (_currentIndex - 1 + total) % total;
      _showAnswer = false;
    });
  }

  Future<void> _showFlashcardDialog({Flashcard? card}) async {
    if (_isLoading || _isMutating) return;

    final result = await showDialog<Map<String, String>>(
      context: context,
      builder: (_) => _FlashcardDialog(card: card),
    );

    if (result == null || !mounted) return;

    setState(() => _isMutating = true);

    try {
      final Flashcard savedCard;

      if (card == null) {
        savedCard = await widget.repository.create(
          _authToken,
          question: result['question']!,
          answer: result['answer']!,
          subject: result['subject']!,
        );

        if (!mounted) return;

        setState(() {
          _cards = [savedCard, ..._cards];
          _selectedSubject = 'Semua';
          _searchController.clear();
          _currentIndex = 0;
          _showAnswer = false;
        });

        _showMessage('Flashcard berhasil dibuat.');
      } else {
        savedCard = await widget.repository.update(
          _authToken,
          card.id,
          question: result['question'],
          answer: result['answer'],
          subject: result['subject'],
        );

        if (!mounted) return;

        setState(() {
          _cards = _cards.map((item) {
            return item.id == savedCard.id ? savedCard : item;
          }).toList();

          _selectedSubject = 'Semua';
          _currentIndex = 0;
          _showAnswer = false;
        });

        _showMessage('Flashcard berhasil diperbarui.');
      }
    } catch (error) {
      if (mounted) {
        _showMessage(_errorText(error));
      }
    } finally {
      if (mounted) {
        setState(() => _isMutating = false);
      }
    }
  }

  Future<void> _deleteFlashcard(Flashcard card) async {
    if (_isMutating) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Hapus Flashcard?'),
          content: const Text('Flashcard ini akan dihapus secara permanen.'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Batal'),
            ),
            FilledButton(
              style: FilledButton.styleFrom(backgroundColor: AppColors.error),
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('Hapus'),
            ),
          ],
        );
      },
    );

    if (confirmed != true || !mounted) return;

    setState(() => _isMutating = true);

    try {
      await widget.repository.delete(_authToken, card.id);

      if (!mounted) return;

      setState(() {
        _cards.removeWhere((item) => item.id == card.id);

        if (_selectedSubject != 'Semua' &&
            !_subjectOptions.contains(_selectedSubject)) {
          _selectedSubject = 'Semua';
        }

        _currentIndex = 0;
        _showAnswer = false;
      });

      _showMessage('Flashcard berhasil dihapus.');
    } catch (error) {
      if (mounted) {
        _showMessage(_errorText(error));
      }
    } finally {
      if (mounted) {
        setState(() => _isMutating = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final cards = _filteredCards;
    final card = _currentCard;

    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        backgroundColor: AppColors.bg,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        foregroundColor: AppColors.textPrimary,
        title: Text('Flashcard', style: heading(20)),
        actions: [
          if (_isMutating)
            const Padding(
              padding: EdgeInsets.only(right: 20),
              child: Center(
                child: SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: AppColors.primary,
                  ),
                ),
              ),
            ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _isLoading || _isMutating
            ? null
            : () => _showFlashcardDialog(),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add_rounded),
        label: Text(
          'Buat Kartu',
          style: body(14.5, color: Colors.white, weight: FontWeight.w800),
        ),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 110),
              children: [
                if (_isLoading)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 70),
                    child: Center(
                      child: CircularProgressIndicator(
                        color: AppColors.primary,
                      ),
                    ),
                  )
                else if (_errorMessage != null)
                  _FlashcardError(
                    message: _errorMessage!,
                    onRetry: _loadFlashcards,
                  )
                else ...[
                  TextField(
                    controller: _searchController,
                    onChanged: (_) => _resetStudyPosition(),
                    decoration: InputDecoration(
                      hintText: 'Cari pertanyaan, jawaban, atau mapel...',
                      prefixIcon: const Icon(Icons.search_rounded),
                      suffixIcon: _searchController.text.isEmpty
                          ? null
                          : IconButton(
                              onPressed: () {
                                _searchController.clear();
                                _resetStudyPosition();
                              },
                              icon: const Icon(Icons.close_rounded),
                            ),
                      filled: true,
                      fillColor: Colors.white,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: const BorderSide(color: AppColors.border),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: const BorderSide(color: AppColors.border),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: const BorderSide(
                          color: AppColors.primary,
                          width: 1.4,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  DropdownButtonFormField<String>(
                    initialValue: _selectedSubject,
                    decoration: InputDecoration(
                      labelText: 'Filter mata pelajaran',
                      prefixIcon: const Icon(Icons.menu_book_rounded),
                      filled: true,
                      fillColor: Colors.white,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: const BorderSide(color: AppColors.border),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: const BorderSide(color: AppColors.border),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: const BorderSide(
                          color: AppColors.primary,
                          width: 1.4,
                        ),
                      ),
                    ),
                    items: ['Semua', ..._subjectOptions].map((subject) {
                      return DropdownMenuItem(
                        value: subject,
                        child: Text(subject),
                      );
                    }).toList(),
                    onChanged: _isMutating
                        ? null
                        : (value) {
                            if (value == null) return;

                            setState(() {
                              _selectedSubject = value;
                              _currentIndex = 0;
                              _showAnswer = false;
                            });
                          },
                  ),
                  const SizedBox(height: 24),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Kartu Belajarmu', style: heading(18)),
                      Text(
                        '${cards.isEmpty ? 0 : _currentIndex + 1} / ${cards.length}',
                        style: body(
                          13,
                          color: AppColors.textSecondary,
                          weight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  if (card == null)
                    _EmptyFlashcards(
                      hasCards: _cards.isNotEmpty,
                      onCreate: () => _showFlashcardDialog(),
                    )
                  else ...[
                    Row(
                      children: [
                        Expanded(
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 9,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.primarySoft,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              card.subject,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: body(
                                13,
                                color: AppColors.primary,
                                weight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        PopupMenuButton<String>(
                          enabled: !_isMutating,
                          tooltip: 'Kelola flashcard',
                          onSelected: (value) {
                            if (value == 'edit') {
                              _showFlashcardDialog(card: card);
                            } else if (value == 'delete') {
                              _deleteFlashcard(card);
                            }
                          },
                          itemBuilder: (_) => const [
                            PopupMenuItem(
                              value: 'edit',
                              child: ListTile(
                                contentPadding: EdgeInsets.zero,
                                leading: Icon(Icons.edit_outlined),
                                title: Text('Edit'),
                              ),
                            ),
                            PopupMenuItem(
                              value: 'delete',
                              child: ListTile(
                                contentPadding: EdgeInsets.zero,
                                leading: Icon(Icons.delete_outline_rounded),
                                title: Text('Hapus'),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    GestureDetector(
                      onTap: () {
                        setState(() => _showAnswer = !_showAnswer);
                      },
                      child: AnimatedSwitcher(
                        duration: const Duration(milliseconds: 250),
                        child: Container(
                          key: ValueKey(_showAnswer),
                          width: double.infinity,
                          constraints: const BoxConstraints(minHeight: 270),
                          padding: const EdgeInsets.all(28),
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: _showAnswer
                                  ? [
                                      const Color(0xFF22A699),
                                      const Color(0xFF168A80),
                                    ]
                                  : [
                                      AppColors.primary,
                                      const Color(0xFF8175E8),
                                    ],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                            borderRadius: BorderRadius.circular(24),
                            boxShadow: [
                              BoxShadow(
                                color: AppColors.primary.withValues(
                                  alpha: 0.16,
                                ),
                                blurRadius: 20,
                                offset: const Offset(0, 8),
                              ),
                            ],
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                _showAnswer ? 'JAWABAN' : 'PERTANYAAN',
                                style: const TextStyle(
                                  color: Colors.white70,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: 2,
                                ),
                              ),
                              const SizedBox(height: 24),
                              Text(
                                _showAnswer ? card.answer : card.question,
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 20,
                                  height: 1.5,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: 28),
                              const Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.touch_app_rounded,
                                    color: Colors.white70,
                                    size: 17,
                                  ),
                                  SizedBox(width: 7),
                                  Text(
                                    'Ketuk kartu untuk membalik',
                                    style: TextStyle(
                                      color: Colors.white70,
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 18),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: _isMutating ? null : _previousCard,
                            icon: const Icon(Icons.arrow_back_rounded),
                            label: const Text('Sebelumnya'),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: FilledButton.icon(
                            onPressed: _isMutating ? null : _nextCard,
                            icon: const Icon(Icons.arrow_forward_rounded),
                            label: const Text('Berikutnya'),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    const Center(
                      child: Text(
                        'Flashcard pribadi',
                        style: TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ],
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _FlashcardDialog extends StatefulWidget {
  const _FlashcardDialog({this.card});

  final Flashcard? card;

  @override
  State<_FlashcardDialog> createState() => _FlashcardDialogState();
}

class _FlashcardDialogState extends State<_FlashcardDialog> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _questionController;
  late final TextEditingController _answerController;
  late final TextEditingController _subjectController;

  @override
  void initState() {
    super.initState();

    _questionController = TextEditingController(
      text: widget.card?.question ?? '',
    );
    _answerController = TextEditingController(text: widget.card?.answer ?? '');
    _subjectController = TextEditingController(
      text: widget.card?.subject ?? '',
    );
  }

  @override
  void dispose() {
    _questionController.dispose();
    _answerController.dispose();
    _subjectController.dispose();
    super.dispose();
  }

  String? _validateRequired(String? value, String label) {
    if (value == null || value.trim().isEmpty) {
      return '$label wajib diisi.';
    }

    return null;
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;

    Navigator.pop(context, {
      'question': _questionController.text.trim(),
      'answer': _answerController.text.trim(),
      'subject': _subjectController.text.trim(),
    });
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.card != null;

    InputDecoration fieldDecoration({
      required String label,
      required String hint,
      bool alignLabelWithHint = false,
    }) {
      const radius = BorderRadius.all(Radius.circular(12));

      return InputDecoration(
        labelText: label,
        hintText: hint,
        alignLabelWithHint: alignLabelWithHint,
        labelStyle: body(13, color: AppColors.textSecondary),
        hintStyle: body(13, color: AppColors.textSecondary),
        counterStyle: body(11, color: AppColors.textSecondary),
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 14,
        ),
        border: const OutlineInputBorder(
          borderRadius: radius,
          borderSide: BorderSide(color: AppColors.border),
        ),
        enabledBorder: const OutlineInputBorder(
          borderRadius: radius,
          borderSide: BorderSide(color: AppColors.border),
        ),
        focusedBorder: const OutlineInputBorder(
          borderRadius: radius,
          borderSide: BorderSide(color: AppColors.primary, width: 1.5),
        ),
        errorBorder: const OutlineInputBorder(
          borderRadius: radius,
          borderSide: BorderSide(color: AppColors.error),
        ),
        focusedErrorBorder: const OutlineInputBorder(
          borderRadius: radius,
          borderSide: BorderSide(color: AppColors.error, width: 1.5),
        ),
      );
    }

    return AlertDialog(
      backgroundColor: Colors.white,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: const BorderSide(color: AppColors.border),
      ),
      titlePadding: const EdgeInsets.fromLTRB(24, 24, 24, 8),
      contentPadding: const EdgeInsets.fromLTRB(24, 12, 24, 8),
      actionsPadding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
      title: Text(
        isEditing ? 'Edit Flashcard' : 'Buat Flashcard',
        style: heading(19),
      ),
      content: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: _questionController,
                maxLength: 500,
                minLines: 2,
                maxLines: 4,
                style: body(13),
                decoration: fieldDecoration(
                  label: 'Pertanyaan',
                  hint: 'Tuliskan pertanyaan...',
                  alignLabelWithHint: true,
                ),
                validator: (value) {
                  final required = _validateRequired(value, 'Pertanyaan');
                  if (required != null) return required;

                  final length = value!.trim().length;
                  if (length < 2) return 'Minimal 2 karakter.';

                  return null;
                },
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _answerController,
                maxLength: 10000,
                minLines: 3,
                maxLines: 7,
                style: body(13),
                decoration: fieldDecoration(
                  label: 'Jawaban',
                  hint: 'Tuliskan jawaban...',
                  alignLabelWithHint: true,
                ),
                validator: (value) => _validateRequired(value, 'Jawaban'),
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _subjectController,
                maxLength: 60,
                style: body(13),
                decoration: fieldDecoration(
                  label: 'Mata Pelajaran',
                  hint: 'Contoh: Basis Data',
                ),
                validator: (value) {
                  final required = _validateRequired(value, 'Mata pelajaran');

                  if (required != null) return required;

                  if (value!.trim().length > 60) {
                    return 'Maksimal 60 karakter.';
                  }

                  return null;
                },
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          style: TextButton.styleFrom(
            foregroundColor: AppColors.textSecondary,
            textStyle: body(13, weight: FontWeight.w700),
          ),
          onPressed: () => Navigator.pop(context),
          child: const Text('Batal'),
        ),
        FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: AppColors.primary,
            foregroundColor: Colors.white,
            textStyle: body(13, color: Colors.white, weight: FontWeight.w800),
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          onPressed: _submit,
          child: Text(isEditing ? 'Simpan Perubahan' : 'Simpan'),
        ),
      ],
    );
  }
}

class _EmptyFlashcards extends StatelessWidget {
  const _EmptyFlashcards({required this.hasCards, required this.onCreate});

  final bool hasCards;
  final VoidCallback onCreate;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          const Icon(Icons.style_outlined, size: 48, color: AppColors.primary),
          const SizedBox(height: 12),
          Text(
            hasCards ? 'Flashcard tidak ditemukan' : 'Belum ada flashcard',
            style: heading(17),
          ),
          const SizedBox(height: 6),
          Text(
            hasCards
                ? 'Coba ubah kata pencarian atau filter mata pelajaran.'
                : 'Buat flashcard pribadi untuk mulai belajar.',
            textAlign: TextAlign.center,
            style: body(13, color: AppColors.textSecondary),
          ),
          if (!hasCards) ...[
            const SizedBox(height: 16),
            OutlinedButton.icon(
              onPressed: onCreate,
              icon: const Icon(Icons.add_rounded),
              label: const Text('Buat Flashcard'),
            ),
          ],
        ],
      ),
    );
  }
}

class _FlashcardError extends StatelessWidget {
  const _FlashcardError({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          const Icon(
            Icons.cloud_off_outlined,
            size: 42,
            color: AppColors.error,
          ),
          const SizedBox(height: 12),
          const Text(
            'Flashcard gagal dimuat',
            style: TextStyle(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 8),
          Text(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(color: AppColors.textSecondary),
          ),
          const SizedBox(height: 16),
          OutlinedButton.icon(
            onPressed: onRetry,
            icon: const Icon(Icons.refresh_rounded),
            label: const Text('Coba Lagi'),
          ),
        ],
      ),
    );
  }
}
