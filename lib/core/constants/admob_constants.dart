import 'dart:io';

class AdMobConstants {
  AdMobConstants._();

  /// Replace with your production AdMob unit IDs.
  static const String androidBannerId = 'ca-app-pub-3940256099942544/6300978111';
  static const String iosBannerId = 'ca-app-pub-3940256099942544/2934735716';
  static const String androidRewardedId = 'ca-app-pub-3940256099942544/5224354917';
  static const String iosRewardedId = 'ca-app-pub-3940256099942544/1712485313';

  static String get bannerAdUnitId =>
      Platform.isAndroid ? androidBannerId : iosBannerId;

  static String get rewardedAdUnitId =>
      Platform.isAndroid ? androidRewardedId : iosRewardedId;
}
