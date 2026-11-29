// Copyright the BizCath contributors.
import 'package:flutter/services.dart';

class HapticService {
  Future<void> gentle() => HapticFeedback.lightImpact();
}
