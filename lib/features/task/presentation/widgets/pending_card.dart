import 'package:flutter/material.dart';

import '../../../../core/formatters.dart';
import '../../domain/entities/completion.dart';
import '../../../../core/palette.dart';
import 'section_card.dart';

/// The change that is held on the device: when it was made, which revision it
/// was based on, and why a retry cannot duplicate it.
class PendingCard extends StatelessWidget {
  const PendingCard({super.key, required this.pending, required this.sending});

  final CompletionDraft pending;
  final bool sending;

  @override
  Widget build(BuildContext context) {
    final TextTheme text = Theme.of(context).textTheme;
    final String reference = pending.idempotencyKey.length > 14
        ? pending.idempotencyKey.substring(0, 14)
        : pending.idempotencyKey;

    return SectionCard(
      color: Palette.waitingSurface,
      borderColor: Palette.waitingSurface,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Icon(
                sending ? Icons.cloud_upload_outlined : Icons.schedule_outlined,
                size: 17,
                color: Palette.waitingInk,
              ),
              const SizedBox(width: 8),
              Text(
                sending ? 'Sending…' : 'Not sent yet',
                style: text.titleSmall?.copyWith(
                  color: Palette.waitingInk,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: Gaps.sm),
          Text(
            'Marked done at ${formatClockTime(pending.completedAt)} on this device.',
            style: text.bodyMedium?.copyWith(color: Palette.waitingInk, height: 1.4),
          ),
          const SizedBox(height: Gaps.xs),
          Text(
            'Revision ${pending.baseRevision} · ref $reference',
            style: text.labelSmall?.copyWith(
              color: Palette.waitingInk.withValues(alpha: 0.8),
            ),
          ),
          const SizedBox(height: Gaps.sm),
          Text(
            'If the connection drops mid-send, the app retries with the same reference, '
            'so Odoo cannot record the work twice.',
            style: text.bodySmall?.copyWith(
              color: Palette.waitingInk.withValues(alpha: 0.85),
              height: 1.45,
            ),
          ),
        ],
      ),
    );
  }
}
