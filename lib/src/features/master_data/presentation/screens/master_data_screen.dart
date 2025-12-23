import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class MasterDataScreen extends StatelessWidget {
  const MasterDataScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Master Data'),
      ),
      body: Directionality(
        textDirection: TextDirection.rtl,
        child: ListView(
          padding: const EdgeInsets.all(16.0),
          children: [
            ListTile(
              title: const Text('Projects'),
              onTap: () => context.go('/projects'),
            ),
            ListTile(
              title: const Text('Sites'),
              onTap: () => context.go('/sites'),
            ),
            ListTile(
              title: const Text('WBS Items'),
              onTap: () => context.go('/wbs-items'),
            ),
          ],
        ),
      ),
    );
  }
}
