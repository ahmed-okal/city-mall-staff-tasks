import 'package:flutter/material.dart';

import '../../../../core/formatters.dart';
import '../../../../core/palette.dart';
import '../../domain/entities/completion.dart';
import 'section_card.dart';

/// The change held on the device, shown like a receipt: the time in numerals,
/// the revision it was based on, and the reference that makes a retry safe.
class PendingCard extends StatelessWidget {
  const PendingCard({super.key, required this.pending, required this.sending});

  final CompletionDraft pending;
  final bool sending;

  @override
  Widget build(BuildContext context) {
    final String reference = pending.idempotencyKey.length > 16
        ? pending.idempotencyKey.substring(0, 16)
        : pending.idempotencyKey;

    return SectionCard(
      color: Signal.waitingSurface,
      borderColor: Signal.waitingSurface,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Icon(
                sending ? Icons.sync_rounded : Icons.inventory_2_outlined,
                size: 15,
                color: Signal.waitingInk,
              ),
              const SizedBox(width: 8),
              Text(
                sending ? 'SENDING' : 'ON THIS DEVICE',
                style: Type.label.copyWith(color: Signal.waitingInk.withValues(alpha: 0.8)),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            formatClockTime(pending.completedAt),
            style: Type.display.copyWith(
              fontSize: 34,
              color: Signal.waitingInk,
              fontFeatures: const <FontFeature>[FontFeature.tabularFigures()],
            ),
          ),
          const SizedBox(height: 2),
          Text(
            'Marked done at ${formatClockTime(pending.completedAt)} on this device.',
            style: Type.body.copyWith(color: Signal.waitingInk, fontSize: 13.5),
          ),
          const SizedBox(height: 14),
          Divider(height: 1, color: Signal.waitingInk.withValues(alpha: 0.18)),
          const SizedBox(height: 12),
          Row(
            children: <Widget>[
              Text('REV ${pending.baseRevision}', style: Type.label.copyWith(color: Signal.waitingInk)),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  reference,
                  style: Type.reference.copyWith(color: Signal.waitingInk.withValues(alpha: 0.85)),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            'A retry reuses this reference, so Odoo cannot record the work twice.',
            style: Type.small.copyWith(color: Signal.waitingInk.withValues(alpha: 0.9), fontSize: 12),
          ),
        ],
      ),
    );
  }
}
