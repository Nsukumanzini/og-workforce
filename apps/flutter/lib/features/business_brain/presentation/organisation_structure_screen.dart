import 'package:flutter/material.dart';

import 'commercial_core_screen.dart';

class OrganisationStructureScreen extends StatelessWidget {
  const OrganisationStructureScreen({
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
    icon: Icons.account_tree_outlined,
    fields: fields,
  );
}
