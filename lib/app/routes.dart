// Copyright the BizCath contributors.

abstract final class Routes {
  static const today = '/today';
  static const lookBack = '/look-back';
  static const lines = '/lines';
  static const settings = '/settings';
  static const about = '/about';
  static const debug = '/debug';
  static const morning = '/morning';
  static const evening = '/evening';
  static const firstRun = '/welcome';
  static const steady = '/steady';
  static const breath = '/breath';
  static const focus = '/steady/focus';

  static String breathe(int minutes) => '/steady/breathe?minutes=$minutes';
  static String ground(int minutes) => '/steady/ground?minutes=$minutes';
  static String refocus(int minutes) => '/steady/refocus?minutes=$minutes';
  static String day(DateTime date) =>
      '/day?date=${date.toIso8601String().substring(0, 10)}';
}
