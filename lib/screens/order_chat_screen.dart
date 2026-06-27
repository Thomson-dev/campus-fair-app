import 'dart:async';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../controllers/auth_controller.dart';
import '../core/colors.dart';
import '../services/api_service.dart';

class ChatMessage {
  final String id;
  final String senderRole;
  final String text;
  final DateTime createdAt;
  const ChatMessage({required this.id, required this.senderRole, required this.text, required this.createdAt});

  factory ChatMessage.fromJson(Map<String, dynamic> j) => ChatMessage(
    id:         (j['_id'] ?? '').toString(),
    senderRole: j['senderRole'] as String? ?? '',
    text:       j['text'] as String? ?? '',
    createdAt:  DateTime.tryParse(j['createdAt'] as String? ?? '')?.toLocal() ?? DateTime.now(),
  );
}

class OrderChatScreen extends StatefulWidget {
  final String orderId;
  final String otherPartyName;
  const OrderChatScreen({super.key, required this.orderId, required this.otherPartyName});

  @override
  State<OrderChatScreen> createState() => _OrderChatScreenState();
}

class _OrderChatScreenState extends State<OrderChatScreen> {
  final _api = Get.find<ApiService>();
  late final String _myRole = Get.find<AuthController>().role.value;
  final _scrollCtrl = ScrollController();
  final _inputCtrl  = TextEditingController();

  List<ChatMessage> _messages = [];
  bool _loading = true;
  bool _sending = false;
  Timer? _poll;

  List<String> get _quickReplies => _myRole == 'vendor'
      ? const ['On it!', 'Running late', 'Ready for pickup', "Can't fulfil this"]
      : const ['Still coming', 'Running late', 'On my way', 'Thanks!'];

  @override
  void initState() {
    super.initState();
    _fetch(scrollToEnd: true);
    _poll = Timer.periodic(const Duration(seconds: 6), (_) => _fetch());
  }

  @override
  void dispose() {
    _poll?.cancel();
    _scrollCtrl.dispose();
    _inputCtrl.dispose();
    super.dispose();
  }

  Future<void> _fetch({bool scrollToEnd = false}) async {
    try {
      final res = await _api.get('/orders/${widget.orderId}/messages');
      final list = (res['messages'] as List<dynamic>? ?? [])
          .whereType<Map<String, dynamic>>()
          .map(ChatMessage.fromJson)
          .toList();
      if (!mounted) return;
      setState(() { _messages = list; _loading = false; });
      if (scrollToEnd || list.isNotEmpty) {
        WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToBottom());
      }
    } catch (_) {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _scrollToBottom() {
    if (!_scrollCtrl.hasClients) return;
    _scrollCtrl.animateTo(_scrollCtrl.position.maxScrollExtent, duration: const Duration(milliseconds: 250), curve: Curves.easeOut);
  }

  Future<void> _send(String text) async {
    final trimmed = text.trim();
    if (trimmed.isEmpty || _sending) return;
    setState(() => _sending = true);
    _inputCtrl.clear();
    try {
      await _api.post('/orders/${widget.orderId}/messages', {'text': trimmed});
      await _fetch(scrollToEnd: true);
    } catch (e) {
      Get.snackbar('Could not send', e.toString(),
        snackPosition: SnackPosition.TOP, backgroundColor: AppColors.surface,
        colorText: AppColors.textPrimary, margin: const EdgeInsets.all(16), borderRadius: 12,
        icon: const Icon(Icons.error_outline_rounded, color: AppColors.red),
      );
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        leading: IconButton(icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20), onPressed: Get.back),
        title: Text(widget.otherPartyName, style: GoogleFonts.plusJakartaSans(fontSize: 15, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
      ),
      body: Column(
        children: [
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator(strokeWidth: 2))
                : _messages.isEmpty
                    ? Center(
                        child: Text('Say hello — coordinate pickup, delivery, or timing here.',
                          style: GoogleFonts.plusJakartaSans(fontSize: 12, color: AppColors.textMuted), textAlign: TextAlign.center),
                      )
                    : ListView.builder(
                        controller: _scrollCtrl,
                        padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                        itemCount: _messages.length,
                        itemBuilder: (_, i) => _Bubble(message: _messages[i], isMine: _messages[i].senderRole == _myRole),
                      ),
          ),

          // ── Quick replies ────────────────────────────────────────────
          SizedBox(
            height: 36,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: _quickReplies.length,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (_, i) => GestureDetector(
                onTap: () => _send(_quickReplies[i]),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(18), border: Border.all(color: AppColors.border)),
                  child: Text(_quickReplies[i], style: GoogleFonts.plusJakartaSans(fontSize: 12, fontWeight: FontWeight.w500, color: AppColors.textSecondary)),
                ),
              ),
            ),
          ),
          const SizedBox(height: 10),

          // ── Input bar ─────────────────────────────────────────────────
          Padding(
            padding: EdgeInsets.fromLTRB(16, 0, 16, 12 + MediaQuery.of(context).padding.bottom),
            child: Row(
              children: [
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(24)),
                    child: TextField(
                      controller: _inputCtrl,
                      style: GoogleFonts.plusJakartaSans(fontSize: 13, color: AppColors.textPrimary),
                      decoration: InputDecoration(
                        hintText: 'Type a message…',
                        hintStyle: GoogleFonts.plusJakartaSans(fontSize: 13, color: AppColors.textMuted),
                        border: InputBorder.none,
                        isDense: true,
                        contentPadding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                      onSubmitted: _send,
                      textInputAction: TextInputAction.send,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                GestureDetector(
                  onTap: _sending ? null : () => _send(_inputCtrl.text),
                  child: Container(
                    width: 44, height: 44,
                    decoration: BoxDecoration(color: AppColors.orange, shape: BoxShape.circle),
                    child: _sending
                        ? const Padding(padding: EdgeInsets.all(12), child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                        : const Icon(Icons.send_rounded, color: Colors.white, size: 18),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Bubble extends StatelessWidget {
  final ChatMessage message;
  final bool isMine;
  const _Bubble({required this.message, required this.isMine});

  String get _time {
    final h = message.createdAt.hour == 0 ? 12 : (message.createdAt.hour > 12 ? message.createdAt.hour - 12 : message.createdAt.hour);
    final m = message.createdAt.minute.toString().padLeft(2, '0');
    final ampm = message.createdAt.hour < 12 ? 'AM' : 'PM';
    return '$h:$m $ampm';
  }

  @override
  Widget build(BuildContext context) => Align(
    alignment: isMine ? Alignment.centerRight : Alignment.centerLeft,
    child: Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.72),
      decoration: BoxDecoration(
        color: isMine ? AppColors.orange : AppColors.surface,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(message.text, style: GoogleFonts.plusJakartaSans(fontSize: 13, color: isMine ? Colors.white : AppColors.textPrimary, height: 1.4)),
          const SizedBox(height: 4),
          Text(_time, style: GoogleFonts.plusJakartaSans(fontSize: 10, color: isMine ? Colors.white.withValues(alpha: 0.7) : AppColors.textMuted)),
        ],
      ),
    ),
  );
}
