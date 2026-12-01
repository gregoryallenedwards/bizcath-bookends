// Copyright the BizCath contributors.
import '../../l10n/strings.dart';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

import '../../app/routes.dart';
import 'kitchen_view_model.dart';

class KitchenScreen extends StatefulWidget {
  const KitchenScreen({super.key, required this.viewModel});

  final KitchenViewModel viewModel;

  @override
  State<KitchenScreen> createState() => _KitchenScreenState();
}

class _KitchenScreenState extends State<KitchenScreen> {
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(onResume: widget.viewModel.refresh);
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  Widget _heading(BuildContext context, String text) => Padding(
    padding: const EdgeInsets.only(top: 24, bottom: 8),
    child: Semantics(
      header: true,
      child: Text(text, style: Theme.of(context).textTheme.titleMedium),
    ),
  );

  Widget _text(String text) =>
      Padding(padding: const EdgeInsets.only(bottom: 4), child: Text(text));

  @override
  Widget build(BuildContext context) {
    final viewModel = widget.viewModel;
    final theme = Theme.of(context).textTheme;
    return ListenableBuilder(
      listenable: viewModel,
      builder: (context, _) => AnnotatedRegion<SystemUiOverlayStyle>(
        // With no app bar, the status bar icons have to be set here.
        value: viewModel.isDark
            ? SystemUiOverlayStyle.light
            : SystemUiOverlayStyle.dark,
        child: Scaffold(
          body: SafeArea(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
              children: [
                if (viewModel.hasFocusSession) ...[
                  OutlinedButton(
                    onPressed: () => context.push(Routes.focus),
                    child: Text(strings.backToSession),
                  ),
                  const SizedBox(height: 16),
                ],
                Semantics(
                  header: true,
                  child: Text(viewModel.greeting, style: theme.headlineMedium),
                ),
                const SizedBox(height: 16),
                if (viewModel.welcomeBack) ...[
                  Text(strings.welcomeBack),
                  const SizedBox(height: 12),
                ],
                if (viewModel.makeToastOffered) ...[
                  Text(
                    strings.characterLine(
                      strings.toastBadge,
                      viewModel.toastExpression,
                    ),
                  ),
                  const SizedBox(height: 8),
                  FilledButton(
                    onPressed: () {
                      viewModel.welcomed();
                      context.push(Routes.morning);
                    },
                    child: Text(strings.makeToast),
                  ),
                ] else if (viewModel.makeCocoaOffered) ...[
                  Text(
                    strings.characterLine(
                      strings.cocoaBadge,
                      viewModel.cocoaExpression,
                    ),
                  ),
                  const SizedBox(height: 8),
                  FilledButton(
                    onPressed: () {
                      viewModel.welcomed();
                      context.push(Routes.evening);
                    },
                    child: Text(strings.makeCocoa),
                  ),
                ] else
                  Text(
                    viewModel.inEveningWindow
                        ? strings.cocoaDoneToday
                        : strings.toastDoneToday,
                  ),
                const SizedBox(height: 12),
                OutlinedButton(
                  onPressed: () {
                    viewModel.welcomed();
                    context.push(Routes.steady);
                  },
                  child: Text(strings.breatheAndFocus),
                ),
                _heading(context, strings.sectionKitchen),
                _text(viewModel.kitchenLine),
                _text(viewModel.kitchenDescriptionLine),
                _text(viewModel.shelvesLine),
                _text(viewModel.broughtLine),
                _heading(context, strings.sectionWindowsill),
                _text(viewModel.growingLine),
                _text(viewModel.windowsillLine),
                _heading(context, strings.sectionSky),
                _text(viewModel.skyLine),
                _text(viewModel.finishedLine),
                _heading(context, strings.sectionWeek),
                _text(viewModel.daysLine),
                _text(viewModel.nextLine),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
