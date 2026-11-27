import 'package:material_ui/material_ui.dart';

import '../config/ad_config.dart';

/// Placeholder for a future banner. Collapses to nothing while ads are off,
/// so enabling ads later is a config change, not a layout change.
class AdSlot extends StatelessWidget {
  const AdSlot({super.key});

  @override
  Widget build(BuildContext context) {
    if (!AdConfig.adsEnabled) return const SizedBox.shrink();
    return const SizedBox(height: 50);
  }
}
