import 'package:flutter/material.dart';

import '../../../../core/palette.dart';

/// One labelled fact: a small-caps label over a value. Used for place and due
/// time, where the label does the structural work and the value does the rest.
class DetailRow extends StatelessWidget {
  const DetailRow({super.key, required this.icon, required this.label, required this.value});

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.only(top: 2),
          child: Icon(icon, size: 15, color: InkRamp.muted),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(label.toUpperCase(), style: Type.label),
              const SizedBox(height: 2),
              Text(value, style: Type.body.copyWith(color: InkRamp.base)),
            ],
          ),
        ),
      ],
    );
  }
}
