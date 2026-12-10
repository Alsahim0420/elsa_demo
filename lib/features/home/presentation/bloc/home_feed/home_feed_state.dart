part of 'home_feed_bloc.dart';

enum HomeFeedStatus { loading, ready, failure }

final class HomeFeedState {
  const HomeFeedState({
    this.tab = HomeFeedTab.social,
    this.socialStatus = HomeFeedStatus.loading,
    this.posts = const [],
    this.mineStatus = HomeFeedStatus.loading,
    this.myFeed,
  });

  final HomeFeedTab tab;
  final HomeFeedStatus socialStatus;
  final List<SocialPost> posts;
  final HomeFeedStatus mineStatus;
  final MyFeed? myFeed;

  bool get socialLoaded => socialStatus == HomeFeedStatus.ready;

  /// Estado de la pestaña abierta.
  HomeFeedStatus get current =>
      tab == HomeFeedTab.social ? socialStatus : mineStatus;

  HomeFeedState copyWith({
    HomeFeedTab? tab,
    HomeFeedStatus? socialStatus,
    List<SocialPost>? posts,
    HomeFeedStatus? mineStatus,
    MyFeed? Function()? myFeed,
  }) => HomeFeedState(
    tab: tab ?? this.tab,
    socialStatus: socialStatus ?? this.socialStatus,
    posts: posts ?? this.posts,
    mineStatus: mineStatus ?? this.mineStatus,
    myFeed: myFeed != null ? myFeed() : this.myFeed,
  );
}
