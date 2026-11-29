// Copyright the BizCath contributors.
import 'package:url_launcher/url_launcher.dart';

/// Opens a page in the browser. The app itself never goes online.
class LinkService {
  Future<bool> open(Uri address) =>
      launchUrl(address, mode: LaunchMode.externalApplication);
}
