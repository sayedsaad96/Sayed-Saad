/// Motion system for the Nile Noir design.
///
/// Every animation in the app shares one vocabulary:
/// * durations and curves live in `MotionTokens`;
/// * entrances are one-shot reveals that shed their wrappers when done;
/// * ambient loops are gated by `AmbientMotionScope`, pause off screen and
///   never run under reduced motion;
/// * only transforms and opacity are animated, and no reveal uses a `Timer`.
library;

export 'package:sayed_saad_portfolio/core/design/motion/backdrops.dart';
export 'package:sayed_saad_portfolio/core/design/motion/micro.dart';
export 'package:sayed_saad_portfolio/core/design/motion/motion_scope.dart';
export 'package:sayed_saad_portfolio/core/design/motion/reveals.dart';
export 'package:sayed_saad_portfolio/core/design/motion/scroll.dart';
export 'package:sayed_saad_portfolio/core/design/motion/surfaces.dart';
export 'package:sayed_saad_portfolio/core/design/motion/viewport.dart';
