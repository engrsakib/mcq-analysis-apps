import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_html/flutter_html.dart';
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/theme/SColor.dart';
import '../controllers/announcement_controller.dart';
import '../models/announcement_model.dart';

class AnnouncementModal extends StatefulWidget {
  final AnnouncementModel announcement;

  const AnnouncementModal({super.key, required this.announcement});

  @override
  State<AnnouncementModal> createState() => _AnnouncementModalState();
}

class _AnnouncementModalState extends State<AnnouncementModal> {
  static const int _closeDelaySeconds = 10;

  Timer? _countdownTimer;
  int _secondsRemaining = _closeDelaySeconds;
  bool _showCloseButton = false;
  bool _dismissing = false;

  @override
  void initState() {
    super.initState();
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }

      if (_secondsRemaining <= 1) {
        timer.cancel();
        setState(() {
          _secondsRemaining = 0;
          _showCloseButton = true;
        });
        return;
      }

      setState(() => _secondsRemaining -= 1);
    });
  }

  @override
  void dispose() {
    _countdownTimer?.cancel();
    super.dispose();
  }

  Future<void> _onDismiss() async {
    if (_dismissing) return;
    setState(() => _dismissing = true);

    await AnnouncementController.to.dismissAnnouncement(widget.announcement.id);

    if (mounted) {
      Get.back();
    }
  }

  Future<void> _openLink() async {
    final link = widget.announcement.link;
    if (link == null || link.isEmpty) return;

    final uri = Uri.tryParse(link);
    if (uri == null) return;

    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  @override
  Widget build(BuildContext context) {
    final hasLink =
        widget.announcement.link != null && widget.announcement.link!.isNotEmpty;

    return Dialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Stack(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  widget.announcement.title,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    color: SColor.textPrimary,
                  ),
                ),
                const SizedBox(height: 16),
                Flexible(
                  child: SingleChildScrollView(
                    child: Html(
                      data: widget.announcement.body,
                      style: {
                        'body': Style(
                          margin: Margins.zero,
                          padding: HtmlPaddings.zero,
                          fontSize: FontSize(15),
                          lineHeight: const LineHeight(1.5),
                          color: SColor.textPrimary,
                        ),
                      },
                    ),
                  ),
                ),
                if (hasLink) ...[
                  const SizedBox(height: 16),
                  TextButton.icon(
                    onPressed: _openLink,
                    icon: const Icon(Icons.open_in_new_rounded),
                    label: const Text('Open link'),
                  ),
                ],
                if (!_showCloseButton) ...[
                  const SizedBox(height: 12),
                  Text(
                    'Close available in $_secondsRemaining second${_secondsRemaining == 1 ? '' : 's'}',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey.shade600,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ],
            ),
          ),
          Positioned(
            top: 8,
            right: 8,
            child: _showCloseButton
                ? IconButton(
                    onPressed: _dismissing ? null : _onDismiss,
                    icon: _dismissing
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.close, color: Colors.red, size: 28),
                  )
                : Container(
                    width: 36,
                    height: 36,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: Colors.red.shade50,
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.red.shade200),
                    ),
                    child: Text(
                      '$_secondsRemaining',
                      style: TextStyle(
                        color: Colors.red.shade700,
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}
