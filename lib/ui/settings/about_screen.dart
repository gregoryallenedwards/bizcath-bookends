// Copyright the BizCath contributors.
import '../../l10n/strings.dart';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../app/routes.dart';
import '../common/open_link.dart';
import 'about_view_model.dart';
import '../common/screen_bar.dart';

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
    onTap: () => reportLink(context, _viewModel.open(address)),
  );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: screenBar(context, strings.about),
      body: ListView(
        children: [
          ListTile(title: Text(strings.appName)),
          ListTile(
            title: Text(strings.version(appVersion, appBuildNumber)),
            subtitle: Text(_viewModel.buildType),
            onLongPress: _viewModel.debugBuild
                ? () => context.push(Routes.debug)
                : null,
          ),
          _link(strings.madeBy, AboutViewModel.maker),
          ListTile(title: Text(strings.freeForLife)),
          const Divider(),
          _link(strings.watchChannel, AboutViewModel.channel),
          _link(strings.moreApps, AboutViewModel.moreApps),
          ListTile(
            title: Text(strings.tipTheMaker),
            trailing: Text(strings.later),
            enabled: false,
          ),
          ListTile(
            title: Text(strings.licences),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => showLicensePage(
              context: context,
              applicationName: strings.appName,
              applicationVersion: strings.versionShort(
                appVersion,
                appBuildNumber,
              ),
            ),
          ),
          const Divider(),
          ListTile(title: Text(strings.nothingLeaves)),
          ListTile(title: Text(strings.notMedical)),
        ],
      ),
    );
  }
}
