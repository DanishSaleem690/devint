import 'dart:async';

import 'package:devinterview_ai/core/constants/admob_constants.dart';
import 'package:flutter/foundation.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

class RewardedAdService {
  RewardedAd? _rewardedAd;
  bool _isLoading = false;

  Future<bool> showRewardedAd() async {
    if (_rewardedAd != null) {
      return _showAd();
    }

    await _loadAd();
    if (_rewardedAd == null) return false;
    return _showAd();
  }

  Future<void> _loadAd() async {
    if (_isLoading) return;
    _isLoading = true;

    final completer = Completer<void>();

    RewardedAd.load(
      adUnitId: AdMobConstants.rewardedAdUnitId,
      request: const AdRequest(),
      rewardedAdLoadCallback: RewardedAdLoadCallback(
        onAdLoaded: (ad) {
          _rewardedAd = ad;
          _isLoading = false;
          if (!completer.isCompleted) completer.complete();
        },
        onAdFailedToLoad: (error) {
          debugPrint('Rewarded ad failed to load: $error');
          _isLoading = false;
          if (!completer.isCompleted) completer.complete();
        },
      ),
    );

    return completer.future;
  }

  Future<bool> _showAd() async {
    final rewardCompleter = Completer<bool>();

    _rewardedAd!.fullScreenContentCallback = FullScreenContentCallback(
      onAdDismissedFullScreenContent: (ad) {
        ad.dispose();
        _rewardedAd = null;
        _loadAd();
        if (!rewardCompleter.isCompleted) rewardCompleter.complete(false);
      },
      onAdFailedToShowFullScreenContent: (ad, error) {
        ad.dispose();
        _rewardedAd = null;
        if (!rewardCompleter.isCompleted) rewardCompleter.complete(false);
      },
    );

    _rewardedAd!.show(
      onUserEarnedReward: (_, __) {
        if (!rewardCompleter.isCompleted) rewardCompleter.complete(true);
      },
    );

    return rewardCompleter.future;
  }

  void preload() => _loadAd();

  void dispose() {
    _rewardedAd?.dispose();
    _rewardedAd = null;
  }
}
