import 'package:flutter/material.dart';

import '../../../app/theme/glass.dart';

class CommercialCoreScreen extends StatelessWidget {
  const CommercialCoreScreen({
    super.key,
    required this.table,
    required this.title,
    required this.fields,
  });

  final String table;
  final String title;
  final List<String> fields;

  @override
  Widget build(BuildContext context) => BusinessFieldsPage(
    title: title,
    icon: Icons.sell_outlined,
    fields: fields,
  );
}

class BusinessFieldsPage extends StatelessWidget {
  const BusinessFieldsPage({
    super.key,
    required this.title,
    required this.icon,
    required this.fields,
  });

  final String title;
  final IconData icon;
  final List<String> fields;

  @override
  Widget build(BuildContext context) => GlassPage(
    appBar: AppBar(title: Text(title)),
    body: ListView(
      padding: const EdgeInsets.all(16),
      children: [
        GlassPanel(
          accent: true,
          child: Row(
            children: [
              GlassMark(icon: icon),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  'Record fields',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        for (final field in fields)
          Card(
            child: ListTile(
              leading: const Icon(Icons.short_text_rounded),
              title: Text(
                '${field[0].toUpperCase()}${field.substring(1).replaceAll('_', ' ')}',
              ),
            ),
          ),
      ],
    ),
  );
}
