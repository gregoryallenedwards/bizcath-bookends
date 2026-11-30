// Copyright the BizCath contributors.
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../app/routes.dart';
import 'about_view_model.dart';

class AboutScreen extends StatefulWidget {
  const AboutScreen({super.key, required this.createViewModel});

  final AboutViewModel Function() createViewModel;

  @override
  State<AboutScreen> createState() => _AboutScreenState();
}

class _AboutScreenState extends State<AboutScreen> {
  late final AboutViewModel _viewModel = widget.createViewModel();

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  Widget _link(String title, Uri address) => ListTile(
    title: Text(title),
    subtitle: Text('${address.host}${address.path}'),
    trailing: const Icon(Icons.open_in_new),
    onTap: () => _viewModel.open(address),
  );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('About')),
      body: ListView(
        children: [
          const ListTile(title: Text('BizCath Bookends')),
          ListTile(
            title: const Text('Version $appVersion (build $appBuildNumber)'),
            subtitle: Text(_viewModel.buildType),
            onLongPress: _viewModel.debugBuild
                ? () => context.push(Routes.debug)
                : null,
          ),
          _link('Made by Gregory Allen Edwards', AboutViewModel.maker),
          const ListTile(
            title: Text(
              'Free for life. No ads, no subscriptions. Open source.',
            ),
          ),
          const Divider(),
          _link('Watch the channel', AboutViewModel.channel),
          _link('More free apps', AboutViewModel.moreApps),
          const ListTile(
            title: Text('Tip the maker'),
            trailing: Text('later'),
            enabled: false,
          ),
          ListTile(
            title: const Text('Open-source licences'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => showLicensePage(
              context: context,
              applicationName: 'BizCath Bookends',
              applicationVersion: '$appVersion (build $appBuildNumber)',
            ),
          ),
          const Divider(),
          const ListTile(title: Text('Nothing leaves your phone.')),
          const ListTile(
            title: Text('Bookends is not a medical or crisis service.'),
          ),
        ],
      ),
    );
  }
}
