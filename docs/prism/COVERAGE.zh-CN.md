# Prism UI 接入清单（代码生成）

在根目录运行 `python3 tool/prism_coverage.py --check` 核对。所有文件路径相对于 `lib/`。

命名路由 71 个，手动建栈 51 处；返回拦截 / 本地历史 13 处；视频按压接入 42 处；共享 UI、容器和转场挂点共 1687 处，分布在 321 个文件。

统计扫描注释、字符串以外的显式调用，排除生成代码、SDK 脚本、共享层声明和第三方源码。一个挂点可能被数十个列表复用；同一页也可能有多个挂点。数量不等同于页面数或验证率。路由页列只计入口源文件，标为「继承 / 子组件」的页面依赖父类、子组件或根主题。所有命名路由均走 PiliRoute.generate；表中的手动构造目标是源码提示，以调用位置为准。静态覆盖不代表登录、网络、真实解码、横屏及硬件返回逐项通过。

## 命名路由

| 路径 | Widget | 页面文件 | 直接挂点 | 验证口径 |
|---|---|---|---:|---|
| `/` | MainApp | `pages/main/view.dart` | 4 | 源码映射 |
| `/home` | HomePage | `pages/home/view.dart` | 5 | 源码映射 |
| `/hot` | HotPage | `pages/hot/view.dart` | 2 | 源码映射 |
| `/videoV` | VideoDetailPageV | `pages/video/view.dart` | 26 | 卡片入口 + 首帧夹具；真播放待测 |
| `/webview` | WebviewPage | `pages/webview/view.dart` | 12 | 源码映射 |
| `/setting` | SettingPage | `pages/setting/view.dart` | 18 | 离线 Widget 实测 |
| `/fav` | FavPage | `pages/fav/view.dart` | 6 | 源码映射 |
| `/favDetail` | FavDetailPage | `pages/fav_detail/view.dart` | 18 | 源码映射 |
| `/later` | LaterPage | `pages/later/view.dart` | 13 | 源码映射 |
| `/history` | HistoryPage | `pages/history/view.dart` | 8 | 离线 Widget 实测 |
| `/search` | SearchPage | `pages/search/view.dart` | 12 | 离线 Widget 实测 |
| `/searchResult` | SearchResultPage | `pages/search_result/view.dart` | 3 | 源码映射 |
| `/dynamics` | DynamicsPage | `pages/dynamics/view.dart` | 3 | 源码映射 |
| `/dynamicDetail` | DynamicDetailPage | `pages/dynamics_detail/view.dart` | 5 | 源码映射 |
| `/follow` | FollowPage | `pages/follow/view.dart` | 11 | 源码映射 |
| `/fan` | FansPage | `pages/fan/view.dart` | 1 | 源码映射 |
| `/liveRoom` | LiveRoomPage | `pages/live_room/view.dart` | 14 | 源码映射 |
| `/member` | MemberPage | `pages/member/view.dart` | 26 | 源码映射 |
| `/memberSearch` | MemberSearchPage | `pages/member_search/view.dart` | 6 | 源码映射 |
| `/blackListPage` | BlackListPage | `pages/blacklist/view.dart` | 8 | 源码映射 |
| `/colorSetting` | ColorSelectPage | `pages/setting/pages/color_select.dart` | 13 | 源码映射 |
| `/fontSetting` | FontSettingPage | `pages/setting/pages/font_setting.dart` | 11 | 源码映射 |
| `/displayModeSetting` | SetDisplayMode | `pages/setting/pages/display_mode.dart` | 3 | 源码映射 |
| `/articlePage` | ArticlePage | `pages/article/view.dart` | 11 | 源码映射 |
| `/playSpeedSet` | PlaySpeedPage | `pages/setting/pages/play_speed_set.dart` | 14 | 源码映射 |
| `/favSearch` | FavSearchPage | `pages/fav_search/view.dart` | 4 | 源码映射 |
| `/historySearch` | HistorySearchPage | `pages/history_search/view.dart` | 继承 / 子组件 | 源码映射 |
| `/laterSearch` | LaterSearchPage | `pages/later_search/view.dart` | 2 | 源码映射 |
| `/followSearch` | FollowSearchPage | `pages/follow_search/view.dart` | 继承 / 子组件 | 源码映射 |
| `/whisper` | WhisperPage | `pages/whisper/view.dart` | 7 | 源码映射 |
| `/whisperDetail` | WhisperDetailPage | `pages/whisper_detail/view.dart` | 12 | 源码映射 |
| `/replyMe` | ReplyMePage | `pages/msg_feed_top/reply_me/view.dart` | 5 | 源码映射 |
| `/atMe` | AtMePage | `pages/msg_feed_top/at_me/view.dart` | 5 | 源码映射 |
| `/likeMe` | LikeMePage | `pages/msg_feed_top/like_me/view.dart` | 7 | 源码映射 |
| `/sysMsg` | SysMsgPage | `pages/msg_feed_top/sys_msg/view.dart` | 4 | 源码映射 |
| `/loginPage` | LoginPage | `pages/login/view.dart` | 29 | 离线 Widget 实测 |
| `/memberDynamics` | MemberDynamicsPage | `pages/member_dynamics/view.dart` | 2 | 源码映射 |
| `/logs` | LogsPage | `pages/setting/pages/logs.dart` | 8 | 源码映射 |
| `/subscription` | SubPage | `pages/subscription/view.dart` | 2 | 源码映射 |
| `/subDetail` | SubDetailPage | `pages/subscription_detail/view.dart` | 继承 / 子组件 | 源码映射 |
| `/danmakuBlock` | DanmakuBlockPage | `pages/danmaku_block/view.dart` | 10 | 源码映射 |
| `/sponsorBlock` | SponsorBlockPage | `pages/sponsor_block/view.dart` | 36 | 源码映射 |
| `/createFav` | CreateFavPage | `pages/fav_create/view.dart` | 12 | 源码映射 |
| `/editProfile` | EditProfilePage | `pages/member_profile/view.dart` | 13 | 源码映射 |
| `/settingsSearch` | SettingsSearchPage | `pages/settings_search/view.dart` | 4 | 源码映射 |
| `/searchTrending` | SearchTrendingPage | `pages/search_trending/view.dart` | 4 | 源码映射 |
| `/dynTopic` | DynTopicPage | `pages/dynamics_topic/view.dart` | 8 | 源码映射 |
| `/articleList` | ArticleListPage | `pages/article_list/view.dart` | 4 | 源码映射 |
| `/barSetting` | BarSetPage | `pages/setting/pages/bar_set.dart` | 5 | 源码映射 |
| `/upowerRank` | UpowerRankPage | `pages/member_upower_rank/view.dart` | 5 | 源码映射 |
| `/spaceSetting` | SpaceSettingPage | `pages/space_setting/view.dart` | 6 | 源码映射 |
| `/dynTopicRcmd` | DynTopicRcmdPage | `pages/dynamics_topic_rcmd/view.dart` | 2 | 源码映射 |
| `/matchInfo` | MatchInfoPage | `pages/match_info/view.dart` | 4 | 源码映射 |
| `/msgLikeDetail` | LikeDetailPage | `pages/msg_feed_top/like_detail/view.dart` | 6 | 源码映射 |
| `/liveDmBlockPage` | LiveDmBlockPage | `pages/live_dm_block/view.dart` | 5 | 源码映射 |
| `/createVote` | CreateVotePage | `pages/dynamics_create_vote/view.dart` | 9 | 源码映射 |
| `/musicDetail` | MusicDetailPage | `pages/music/view.dart` | 7 | 源码映射 |
| `/popularSeries` | PopularSeriesPage | `pages/popular_series/view.dart` | 5 | 源码映射 |
| `/popularPrecious` | PopularPreciousPage | `pages/popular_precious/view.dart` | 2 | 源码映射 |
| `/audio` | AudioPage | `pages/audio/view.dart` | 32 | 源码映射 |
| `/mainReply` | MainReplyPage | `pages/main_reply/view.dart` | 6 | 源码映射 |
| `/followed` | FollowedPage | `pages/follow_type/followed/view.dart` | 1 | 源码映射 |
| `/sameFollowing` | FollowSamePage | `pages/follow_type/follow_same/view.dart` | 1 | 源码映射 |
| `/download` | DownloadPage | `pages/download/download/view.dart` | 4 | 源码映射 |
| `/dlna` | DLNAPage | `pages/dlna/view.dart` | 4 | 源码映射 |
| `/myReply` | MyReply | `pages/my_reply/view.dart` | 14 | 源码映射 |
| `/videoWeb` | MemberVideoWeb | `pages/member_video_web/archive/view.dart` | 继承 / 子组件 | 源码映射 |
| `/ssWeb` | MemberSSWeb | `pages/member_video_web/season_series/view.dart` | 继承 / 子组件 | 源码映射 |
| `/memberGuard` | MemberGuard | `pages/member_guard/view.dart` | 3 | 源码映射 |
| `/bubble` | BubblePage | `pages/bubble/view.dart` | 7 | 源码映射 |
| `/fansMedal` | FansMedalPage | `pages/fans_medal/view.dart` | 6 | 源码映射 |

## 手动路由

| 调用位置 | 首个可见构造器 | 路由实现 |
|---|---|---|
| `pages/about/view.dart:183` | PrismNoticesPage | PiliRoute |
| `pages/common/dyn/common_dyn_page.dart:291` | PiliIconButton | PiliRoute |
| `pages/contact/view.dart:54` | FollowSearchPage | PiliRoute |
| `pages/download/detail/widgets/item.dart:218` | DownloadingPage | PiliRoute |
| `pages/download/download/view.dart:190` | DownloadSearchPage | PiliRoute |
| `pages/download/download/widgets/page.dart:128` | DownloadDetailPage | PiliRoute |
| `pages/download/download/widgets/season.dart:129` | DownloadPagePage | PiliRoute |
| `pages/dynamics/widgets/up_panel.dart:35` | LiveFollowPage | PiliRoute |
| `pages/dynamics_create/view.dart:658` | CreateVotePage | PiliRoute |
| `pages/dynamics_create/view.dart:869` | CreateReservePage | PiliRoute |
| `pages/fav/view.dart:94` | FavFolderSortPage | PiliRoute |
| `pages/fav_detail/controller.dart:216` | FavSortPage | PiliRoute |
| `pages/follow/view.dart:114` | FollowTagSortPage | PiliRoute |
| `pages/hot/view.dart:82` | SimpleScaffold | PiliRoute |
| `pages/live/view.dart:181` | LiveAreaPage | PiliRoute |
| `pages/live/view.dart:310` | LiveFollowPage | PiliRoute |
| `pages/live/view.dart:342` | LiveFollowPage | PiliRoute |
| `pages/live_area/view.dart:242` | LiveAreaDetailPage | PiliRoute |
| `pages/live_area/view.dart:337` | LiveAreaDetailPage | PiliRoute |
| `pages/live_area_detail/view.dart:65` | LiveSearchPage | PiliRoute |
| `pages/main/controller.dart:283` | Material | PiliRoute |
| `pages/main_reply/view.dart:187` | SimpleScaffold | PiliRoute |
| `pages/match_info/view.dart:77` | SimpleScaffold | PiliRoute |
| `pages/member/view.dart:460` | LoginDevicesPage | PiliRoute |
| `pages/member/view.dart:471` | LogPage | PiliRoute |
| `pages/member/view.dart:485` | LogPage | PiliRoute |
| `pages/member/view.dart:499` | LogPage | PiliRoute |
| `pages/member_home/view.dart:254` | MemberCoinArcPage | PiliRoute |
| `pages/member_home/view.dart:264` | MemberLikeArcPage | PiliRoute |
| `pages/member_season_series/view.dart:77` | SimpleScaffold | PiliRoute |
| `pages/msg_feed_top/at_me/view.dart:43` | WhisperSettingsPage | PiliRoute |
| `pages/msg_feed_top/like_me/view.dart:46` | WhisperSettingsPage | PiliRoute |
| `pages/msg_feed_top/reply_me/view.dart:43` | WhisperSettingsPage | PiliRoute |
| `pages/music/view.dart:501` | MusicRecommendPage | PiliRoute |
| `pages/pgc/view.dart:216` | PgcIndexPage | PiliRoute |
| `pages/pgc/view.dart:220` | SimpleScaffold | PiliRoute |
| `pages/setting/models/play_settings.dart:303` | FullScreenSc | PiliRoute |
| `pages/setting/view.dart:161` | WebDavSettingPage | PiliRoute |
| `pages/share/view.dart:191` | ContactPage | PiliRoute |
| `pages/video/download_panel/view.dart:638` | DownloadPage | PiliRoute |
| `pages/video/reply_new/view.dart:287` | ReplySearchPage | PiliRoute |
| `pages/video/reply_reply/view.dart:65` | SimpleScaffold | PiliRoute |
| `pages/whisper/widgets/item.dart:220` | WhisperSecPage | PiliRoute |
| `pages/whisper_detail/view.dart:114` | WhisperLinkSettingPage | PiliRoute |
| `pages/whisper_settings/view.dart:75` | WhisperSettingsPage | PiliRoute |
| `pages/whisper_settings/view.dart:144` | WhisperBlockPage | PiliRoute |
| `utils/app_scheme.dart:384` | SimpleScaffold | PiliRoute |
| `utils/app_scheme.dart:392` | SimpleScaffold | PiliRoute |
| `utils/extension/three_dot_ext.dart:60` | WhisperSettingsPage | PiliRoute |
| `utils/extension/three_dot_ext.dart:89` | ContactPage | PiliRoute |
| `utils/page_utils.dart:94` | ContactPage | PiliRoute |

## 返回拦截与本地历史

| 源码 | 方式 | 提交动作 |
|---|---|---|
| `common/widgets/scaffold/mini_scaffold.dart:122` | addLocalHistoryEntry | 当前 ModalRoute 的 LocalHistoryEntry 先收起嵌入面板。 |
| `pages/common/search/common_search_page.dart:29` | popScope | 多选模式下仅提交才退出选择，已成功 pop 不再二次处理。 |
| `pages/download/detail/view.dart:104` | popScope | 多选模式下仅提交才退出选择，已成功 pop 不再二次处理。 |
| `pages/download/download/view.dart:170` | popScope | 多选模式下仅提交才退出选择，已成功 pop 不再二次处理。 |
| `pages/download/downloading/view.dart:40` | popScope | 多选模式下仅提交才退出选择，已成功 pop 不再二次处理。 |
| `pages/download/page/view.dart:148` | popScope | 多选模式下仅提交才退出选择，已成功 pop 不再二次处理。 |
| `pages/fav_detail/view.dart:62` | popScope | 多选模式下仅提交才退出选择，已成功 pop 不再二次处理。 |
| `pages/history/view.dart:91` | popScope | 多选模式下仅提交才退出选择，已成功 pop 不再二次处理。 |
| `pages/later/view.dart:72` | popScope | 多选模式下仅提交才退出选择，已成功 pop 不再二次处理。 |
| `pages/live_room/view.dart:371` | popScope | 直播锁定、小窗和全屏；正常直播页回源。 |
| `pages/main/view.dart:291` | popScope | 非首页提交时回首个 Tab；首页或直接退出交还 Android；旧平台保留原回退。 |
| `pages/video/view.dart:1105` | popScope | 播放器锁定、桌面小窗、全屏及方向限制优先；正常页回源卡。 |
| `pages/webview/view.dart:394` | PopScope | 优先网页历史；无历史才退路由。异步历史变化需设备复核。 |

另有全局导航观察器、SmartDialog 的返回策略和系统预测性手势分派，详见验收说明。

## 视频卡片、直播与关联入口

| 源码 | 绑定身份 | 证据 |
|---|---|---|
| `common/widgets/video_card/video_card_h.dart:47` | `videoItem` | 真实卡片 Widget 双向验证 |
| `common/widgets/video_card/video_card_v.dart:90` | `videoItem` | 真实卡片 Widget 双向验证 |
| `pages/download/detail/widgets/item.dart:214` | `entry` | 共享实现；静态挂点 |
| `pages/download/download/widgets/page.dart:121` | `pageInfo` | 共享实现；静态挂点 |
| `pages/download/download/widgets/season.dart:122` | `seasonInfo` | 共享实现；静态挂点 |
| `pages/dynamics/widgets/additional_panel.dart:34` | `ugc` | 共享实现；静态挂点 |
| `pages/dynamics/widgets/dynamic_panel.dart:68` | `item` | 共享实现；静态挂点 |
| `pages/dynamics/widgets/forward_panel.dart:98` | `orig` | 共享实现；静态挂点 |
| `pages/dynamics/widgets/module_panel.dart:112` | `common` | 共享实现；静态挂点 |
| `pages/fav/pgc/widget/item.dart:43` | `item` | 共享实现；静态挂点 |
| `pages/fav_detail/widget/fav_video_card.dart:89` | `item` | 共享实现；静态挂点 |
| `pages/history/widgets/item.dart:48` | `item` | 真实卡片 Widget 双向验证 |
| `pages/later/widgets/video_card_h_later.dart:43` | `videoItem` | 共享实现；静态挂点 |
| `pages/live/view.dart:363` | `item` | 共享实现；静态挂点 |
| `pages/live/widgets/live_item_app.dart:39` | `item` | 共享实现；静态挂点 |
| `pages/live_follow/widgets/live_item_follow.dart:26` | `liveItem` | 共享实现；静态挂点 |
| `pages/live_search/widgets/live_search_room.dart:26` | `item` | 共享实现；静态挂点 |
| `pages/live_search/widgets/live_search_user.dart:28` | `item` | 共享实现；静态挂点 |
| `pages/member_cheese/widgets/item.dart:99` | `item` | 共享实现；静态挂点 |
| `pages/member_coin_arc/widgets/item.dart:34` | `item` | 共享实现；静态挂点 |
| `pages/member_home/view.dart:148` | `live` | 共享实现；静态挂点 |
| `pages/member_home/widgets/video_card_v_member_home.dart:82` | `videoItem` | 共享实现；静态挂点 |
| `pages/member_pgc/widgets/pgc_card_v_member_pgc.dart:23` | `item` | 共享实现；静态挂点 |
| `pages/member_search/child/widgets/search_archive_grpc.dart:49` | `item` | 共享实现；静态挂点 |
| `pages/member_season_series/widget/season_series_card.dart:28` | `item` | 共享实现；静态挂点 |
| `pages/member_video/widgets/video_card_h_member_video.dart:46` | `videoItem` | 共享实现；静态挂点 |
| `pages/mine/widgets/history_item.dart:20` | `item` | 共享实现；静态挂点 |
| `pages/mine/widgets/later_item.dart:20` | `item` | 共享实现；静态挂点 |
| `pages/music/view.dart:425` | `item` | 共享实现；静态挂点 |
| `pages/music/widget/music_video_card_h.dart:35` | `videoItem` | 共享实现；静态挂点 |
| `pages/pgc/widgets/pgc_card_v.dart:28` | `item` | 共享实现；静态挂点 |
| `pages/pgc/widgets/pgc_card_v_timeline.dart:28` | `item` | 共享实现；静态挂点 |
| `pages/pgc_index/widgets/pgc_card_v_pgc_index.dart:28` | `item` | 共享实现；静态挂点 |
| `pages/rank/zone/widget/pgc_rank_item.dart:23` | `item` | 共享实现；静态挂点 |
| `pages/search_panel/all/widgets/user.dart:159` | `video` | 共享实现；静态挂点 |
| `pages/search_panel/live/widgets/item.dart:24` | `liveItem` | 共享实现；静态挂点 |
| `pages/search_panel/pgc/widgets/item.dart:31` | `item` | 共享实现；静态挂点 |
| `pages/subscription_detail/widget/sub_video_card.dart:37` | `videoItem` | 共享实现；静态挂点 |
| `pages/whisper_detail/widget/chat_item.dart:204` | `item` | 共享实现；静态挂点 |
| `pages/whisper_detail/widget/chat_item.dart:317` | `item` | 共享实现；静态挂点 |
| `pages/whisper_detail/widget/chat_item.dart:414` | `item` | 共享实现；静态挂点 |
| `pages/whisper_detail/widget/chat_item.dart:559` | `item` | 共享实现；静态挂点 |

## 直接调用旧控件的复核清单

检查业务侧常规 AppBar、对话框、表单、按钮、行项、TabBar、旧返回 API 及页面路由。不把 WebView、原生播放器、Scaffold 键盘 / 抽屉托管、手势识别器、定制富文本编辑器、Material 透明承载层和仅在适配器内部使用的 Flutter 机制计为旧控件。

| 调用位置 | 构造器 |
|---|---|
| 无直接匹配 | — |

## 组件按文件分布

PiliActivity、PiliAlert、PiliAppBar、PiliBackOverlay、PiliButton、PiliCard、PiliCheckbox、PiliCheckboxListTile、PiliChoices、PiliDialog、PiliDivider、PiliExpansion、PiliFab、PiliHint、PiliIconButton、PiliLinearProgress、PiliListTile、PiliLocalTheme、PiliMenuButton、PiliMenuItem、PiliNavigation、PiliPageSurface、PiliPress、PiliPrismHost、PiliRadioTile、PiliSidebar、PiliSlider、PiliSwitch、PiliSwitchListTile、PiliTabs、PiliTextField、PlayerPoster、SimpleScaffold、VideoArtwork、VideoPress、piliTextFormField、prism、showPiliDialog、showPiliMenu、showPiliSheet

| 文件 | 挂点 | 调用 |
|---|---:|---|
| `common/skeleton/dynamic_card.dart` | 1 | PiliButton.textIcon × 1 |
| `common/skeleton/msg_feed_top.dart` | 1 | PiliListTile × 1 |
| `common/skeleton/space_opus.dart` | 1 | PiliCard × 1 |
| `common/skeleton/whisper_item.dart` | 1 | PiliListTile × 1 |
| `common/widgets/appbar/appbar.dart` | 4 | PiliAppBar × 1、PiliButton.text × 2、PiliIconButton × 1 |
| `common/widgets/badge.dart` | 1 | prism.Surface × 1 |
| `common/widgets/button/icon_button.dart` | 1 | PiliIconButton × 1 |
| `common/widgets/button/toolbar_icon_button.dart` | 1 | PiliIconButton × 1 |
| `common/widgets/context_menu/dyn_menu_helper.dart` | 4 | PiliDialog × 2、showPiliDialog × 2 |
| `common/widgets/context_menu/reply_menu_helper.dart` | 2 | PiliDialog × 1、showPiliDialog × 1 |
| `common/widgets/custom_toast.dart` | 1 | PiliActivity × 1 |
| `common/widgets/dialog/dialog.dart` | 8 | PiliAlert × 1、PiliButton.text × 2、PiliChoices × 1、PiliListTile × 2、showPiliDialog × 2 |
| `common/widgets/dialog/export_import.dart` | 20 | PiliAlert × 4、PiliButton.text × 6、PiliChoices × 2、PiliDivider × 1、piliTextFormField × 1、showPiliDialog × 6 |
| `common/widgets/dialog/report.dart` | 7 | PiliAlert × 1、PiliButton.text × 3、PiliPress × 1、piliTextFormField × 1、showPiliDialog × 1 |
| `common/widgets/dialog/report_member.dart` | 6 | PiliAlert × 1、PiliButton.text × 2、PiliListTile × 2、showPiliDialog × 1 |
| `common/widgets/dialog/simple_dialog_option.dart` | 1 | PiliPress × 1 |
| `common/widgets/dynamic_sliver_app_bar/dynamic_sliver_app_bar.dart` | 1 | PiliAppBar × 1 |
| `common/widgets/floating_navigation_bar.dart` | 1 | PiliHint × 1 |
| `common/widgets/image/network_img_layer.dart` | 1 | VideoArtwork.wrap × 1 |
| `common/widgets/image_grid/image_grid_view.dart` | 6 | PiliMenuItem × 5、showPiliMenu × 1 |
| `common/widgets/image_viewer/gallery_viewer.dart` | 8 | PiliChoices × 1、PiliMenuItem × 5、showPiliDialog × 1、showPiliMenu × 1 |
| `common/widgets/loading_widget/http_error.dart` | 1 | PiliButton.tonal × 1 |
| `common/widgets/loading_widget/loading_widget.dart` | 1 | PiliLinearProgress × 1 |
| `common/widgets/radio_widget.dart` | 1 | PiliPress × 1 |
| `common/widgets/refresh_indicator.dart` | 1 | PiliActivity × 1 |
| `common/widgets/scaffold/simple_scaffold.dart` | 2 | PiliPageSurface × 1、SimpleScaffold × 1 |
| `common/widgets/video_card/video_card_h.dart` | 1 | VideoPress × 1 |
| `common/widgets/video_card/video_card_v.dart` | 2 | PiliCard × 1、VideoPress × 1 |
| `common/widgets/video_popup_menu.dart` | 17 | PiliAlert × 1、PiliButton.text × 3、PiliButton.tonal × 3、PiliChoices × 2、PiliDialog × 1、PiliDivider × 1、PiliMenuButton × 1、PiliMenuItem × 1、showPiliDialog × 4 |
| `main.dart` | 4 | PiliBackOverlay × 2、PiliPrismHost × 2 |
| `models_new/download/bili_download_entry_info.dart` | 5 | PiliMenuButton × 1、PiliMenuItem × 4 |
| `pages/about/view.dart` | 21 | PiliAlert × 1、PiliAppBar × 1、PiliChoices × 1、PiliDivider × 1、PiliListTile × 13、PiliTextField × 1、SimpleScaffold × 1、showPiliDialog × 2 |
| `pages/article/view.dart` | 11 | PiliAppBar × 1、PiliButton.textIcon × 1、PiliDivider × 1、PiliIconButton × 1、PiliMenuButton × 1、PiliMenuItem × 3、PiliPress × 1、SimpleScaffold × 1、showPiliSheet × 1 |
| `pages/article/widgets/opus_content.dart` | 4 | PiliButton.tonal × 1、PiliDivider × 1、PiliPress × 2 |
| `pages/article_list/view.dart` | 4 | PiliIconButton × 1、PiliMenuButton × 1、PiliMenuItem × 2 |
| `pages/article_list/widgets/item.dart` | 1 | PiliPress × 1 |
| `pages/audio/online_controller.dart` | 3 | PiliChoices × 1、showPiliDialog × 1、showPiliSheet × 1 |
| `pages/audio/view.dart` | 32 | PiliAppBar × 1、PiliDivider × 2、PiliExpansion × 1、PiliIconButton × 8、PiliListTile × 6、PiliMenuButton × 1、PiliMenuItem × 1、PiliPress × 6、PiliSlider × 1、SimpleScaffold × 1、showPiliSheet × 4 |
| `pages/audio/volume_button.dart` | 1 | PiliPress × 1 |
| `pages/blacklist/view.dart` | 8 | PiliAppBar × 1、PiliButton.text × 1、PiliFab × 2、PiliListTile × 1、PiliTabs × 1、PiliTextField × 1、SimpleScaffold × 1 |
| `pages/bubble/view.dart` | 7 | PiliAppBar × 1、PiliChoices × 1、PiliListTile × 2、PiliTabs × 1、SimpleScaffold × 1、showPiliDialog × 1 |
| `pages/common/dyn/common_dyn_page.dart` | 7 | PiliAppBar × 1、PiliButton.textIcon × 1、PiliFab × 1、PiliIconButton × 1、PiliSlider × 1、SimpleScaffold × 1、showPiliDialog × 1 |
| `pages/common/dyn/like_list/widgets/item.dart` | 2 | PiliDivider × 1、PiliPress × 1 |
| `pages/common/dyn/repost_list/widgets/item.dart` | 2 | PiliDivider × 1、PiliPress × 1 |
| `pages/common/page_order/page_order_btn_mixin.dart` | 3 | PiliMenuButton × 1、PiliMenuItem × 2 |
| `pages/common/reply/reply_footer_mixin.dart` | 1 | PiliPress × 1 |
| `pages/common/reply/vote/reply_vote_item.dart` | 1 | PiliPress × 1 |
| `pages/common/search/common_search_page.dart` | 5 | PiliAppBar × 1、PiliIconButton × 2、PiliTextField × 1、SimpleScaffold × 1 |
| `pages/contact/view.dart` | 4 | PiliAppBar × 1、PiliIconButton × 1、PiliTabs × 1、SimpleScaffold × 1 |
| `pages/danmaku_block/view.dart` | 10 | PiliAlert × 1、PiliAppBar × 1、PiliButton.text × 2、PiliFab × 1、PiliListTile × 1、PiliTabs × 1、SimpleScaffold × 1、piliTextFormField × 1、showPiliDialog × 1 |
| `pages/dlna/view.dart` | 4 | PiliAppBar × 1、PiliIconButton × 1、PiliListTile × 1、SimpleScaffold × 1 |
| `pages/download/detail/view.dart` | 3 | PiliAppBar × 1、PiliIconButton × 1、SimpleScaffold × 1 |
| `pages/download/detail/widgets/item.dart` | 8 | PiliChoices × 2、PiliLinearProgress × 1、PiliListTile × 1、VideoArtwork × 1、VideoPress × 1、showPiliDialog × 2 |
| `pages/download/download/view.dart` | 4 | PiliAppBar × 1、PiliIconButton × 2、SimpleScaffold × 1 |
| `pages/download/download/widgets/page.dart` | 3 | PiliChoices × 1、VideoPress × 1、showPiliDialog × 1 |
| `pages/download/download/widgets/season.dart` | 3 | PiliChoices × 1、VideoPress × 1、showPiliDialog × 1 |
| `pages/download/download_action_mixin.dart` | 7 | PiliButton.text × 1、PiliMenuItem × 5、showPiliMenu × 1 |
| `pages/download/downloading/view.dart` | 3 | PiliAppBar × 1、PiliIconButton × 1、SimpleScaffold × 1 |
| `pages/download/page/view.dart` | 3 | PiliAppBar × 1、PiliIconButton × 1、SimpleScaffold × 1 |
| `pages/download/search/view.dart` | 1 | PiliIconButton × 1 |
| `pages/dynamics/view.dart` | 3 | PiliIconButton × 2、PiliTabs × 1 |
| `pages/dynamics/widgets/action_panel.dart` | 4 | PiliButton.textIcon × 3、showPiliSheet × 1 |
| `pages/dynamics/widgets/additional_panel.dart` | 13 | PiliButton.tonal × 6、PiliPress × 6、VideoPress × 1 |
| `pages/dynamics/widgets/author_panel.dart` | 30 | PiliAlert × 1、PiliButton.text × 2、PiliChoices × 2、PiliDivider × 1、PiliIconButton × 1、PiliListTile × 18、PiliPress × 1、showPiliDialog × 3、showPiliSheet × 1 |
| `pages/dynamics/widgets/dynamic_panel.dart` | 3 | PiliDivider × 1、PiliPress × 1、VideoPress × 1 |
| `pages/dynamics/widgets/forward_panel.dart` | 1 | VideoPress × 1 |
| `pages/dynamics/widgets/module_panel.dart` | 3 | PiliPress × 1、VideoArtwork × 1、VideoPress × 1 |
| `pages/dynamics/widgets/up_panel.dart` | 2 | PiliPress × 2 |
| `pages/dynamics/widgets/vote.dart` | 11 | PiliButton.outlined × 1、PiliCard × 1、PiliChoices × 1、PiliDialog × 1、PiliHint × 1、PiliLinearProgress × 1、PiliListTile × 1、PiliPress × 2、showPiliDialog × 2 |
| `pages/dynamics_create/view.dart` | 12 | PiliButton.outlinedIcon × 1、PiliButton.text × 1、PiliButton.tonal × 2、PiliIconButton × 1、PiliMenuButton × 2、PiliMenuItem × 2、PiliPress × 1、PiliTextField × 1、showPiliSheet × 1 |
| `pages/dynamics_create_reserve/view.dart` | 8 | PiliAppBar × 1、PiliButton.tonal × 1、PiliDivider × 1、PiliMenuButton × 1、PiliMenuItem × 2、SimpleScaffold × 1、piliTextFormField × 1 |
| `pages/dynamics_create_vote/view.dart` | 9 | PiliAppBar × 1、PiliButton.filled × 1、PiliButton.text × 1、PiliButton.tonal × 1、PiliDivider × 1、PiliMenuButton × 1、PiliMenuItem × 1、SimpleScaffold × 1、piliTextFormField × 1 |
| `pages/dynamics_detail/view.dart` | 5 | PiliAppBar × 1、PiliButton.textIcon × 2、SimpleScaffold × 1、showPiliSheet × 1 |
| `pages/dynamics_mention/view.dart` | 3 | PiliFab × 1、PiliTextField × 1、showPiliSheet × 1 |
| `pages/dynamics_mention/widgets/item.dart` | 2 | PiliCheckbox × 1、PiliListTile × 1 |
| `pages/dynamics_repost/view.dart` | 6 | PiliButton.text × 1、PiliButton.tonal × 1、PiliCard × 1、PiliDivider × 1、PiliIconButton × 1、PiliListTile × 1 |
| `pages/dynamics_select_topic/view.dart` | 2 | PiliTextField × 1、showPiliSheet × 1 |
| `pages/dynamics_select_topic/widgets/item.dart` | 1 | PiliListTile × 1 |
| `pages/dynamics_topic/view.dart` | 8 | PiliButton.outlinedIcon × 2、PiliIconButton × 1、PiliMenuButton × 1、PiliMenuItem × 2、PiliPress × 1、SimpleScaffold × 1 |
| `pages/dynamics_topic_rcmd/view.dart` | 2 | PiliAppBar × 1、SimpleScaffold × 1 |
| `pages/emote/view.dart` | 4 | PiliButton.textIcon × 1、PiliDivider × 1、PiliPress × 1、PiliTabs × 1 |
| `pages/episode_panel/view.dart` | 2 | PiliPress × 1、PiliTabs × 1 |
| `pages/fan/view.dart` | 1 | PiliAppBar × 1 |
| `pages/fans_medal/medal_setting_mixin.dart` | 5 | PiliChoices × 1、PiliLocalTheme × 1、PiliSwitchListTile × 2、showPiliDialog × 1 |
| `pages/fans_medal/view.dart` | 6 | PiliAlert × 1、PiliAppBar × 1、PiliButton.text × 2、PiliIconButton × 1、showPiliDialog × 1 |
| `pages/fav/article/widget/item.dart` | 1 | PiliPress × 1 |
| `pages/fav/note/child_view.dart` | 2 | PiliButton.tonal × 1、PiliCheckbox × 1 |
| `pages/fav/note/view.dart` | 1 | PiliTabs × 1 |
| `pages/fav/note/widget/item.dart` | 1 | PiliPress × 1 |
| `pages/fav/pgc/child_view.dart` | 1 | PiliCheckbox × 1 |
| `pages/fav/pgc/view.dart` | 1 | PiliTabs × 1 |
| `pages/fav/pgc/widget/item.dart` | 1 | VideoPress × 1 |
| `pages/fav/topic/view.dart` | 1 | PiliPress × 1 |
| `pages/fav/video/widgets/item.dart` | 1 | PiliPress × 1 |
| `pages/fav/view.dart` | 6 | PiliAppBar × 1、PiliIconButton × 3、PiliTabs × 1、SimpleScaffold × 1 |
| `pages/fav_create/view.dart` | 12 | PiliAppBar × 1、PiliButton.text × 1、PiliChoices × 1、PiliListTile × 4、PiliSwitch × 1、PiliTextField × 2、SimpleScaffold × 1、showPiliDialog × 1 |
| `pages/fav_detail/view.dart` | 18 | PiliButton.text × 4、PiliIconButton × 3、PiliMenuButton × 2、PiliMenuItem × 7、SimpleScaffold × 1、showPiliSheet × 1 |
| `pages/fav_detail/widget/fav_video_card.dart` | 5 | PiliAlert × 1、PiliButton.text × 2、VideoPress × 1、showPiliDialog × 1 |
| `pages/fav_folder_sort/view.dart` | 3 | PiliAppBar × 1、PiliButton.text × 1、SimpleScaffold × 1 |
| `pages/fav_panel/view.dart` | 8 | PiliAppBar × 1、PiliButton.textIcon × 1、PiliButton.tonal × 2、PiliCheckbox × 1、PiliDivider × 1、PiliIconButton × 1、PiliListTile × 1 |
| `pages/fav_search/view.dart` | 4 | PiliButton.text × 2、PiliMenuButton × 1、PiliMenuItem × 1 |
| `pages/fav_sort/view.dart` | 3 | PiliAppBar × 1、PiliButton.text × 1、SimpleScaffold × 1 |
| `pages/follow/view.dart` | 11 | PiliAppBar × 1、PiliChoices × 1、PiliIconButton × 3、PiliMenuButton × 1、PiliMenuItem × 1、PiliTabs × 1、SimpleScaffold × 1、piliTextFormField × 1、showPiliDialog × 1 |
| `pages/follow/widgets/follow_item.dart` | 2 | PiliButton.tonal × 1、PiliPress × 1 |
| `pages/follow_tag_sort/view.dart` | 4 | PiliAppBar × 1、PiliButton.text × 1、PiliListTile × 1、SimpleScaffold × 1 |
| `pages/follow_type/follow_same/view.dart` | 1 | PiliAppBar × 1 |
| `pages/follow_type/followed/view.dart` | 1 | PiliAppBar × 1 |
| `pages/follow_type/view.dart` | 1 | SimpleScaffold × 1 |
| `pages/follow_type/widgets/item.dart` | 1 | PiliPress × 1 |
| `pages/group_panel/view.dart` | 7 | PiliAppBar × 1、PiliButton.textIcon × 1、PiliButton.tonal × 1、PiliCheckbox × 1、PiliDivider × 1、PiliIconButton × 1、PiliListTile × 1 |
| `pages/history/base_controller.dart` | 8 | PiliAlert × 2、PiliButton.text × 4、showPiliDialog × 2 |
| `pages/history/view.dart` | 8 | PiliAppBar × 1、PiliIconButton × 1、PiliMenuButton × 1、PiliMenuItem × 3、PiliTabs × 1、SimpleScaffold × 1 |
| `pages/history/widgets/item.dart` | 5 | PiliMenuButton × 1、PiliMenuItem × 3、VideoPress × 1 |
| `pages/home/view.dart` | 5 | PiliIconButton × 2、PiliPress × 2、PiliTabs × 1 |
| `pages/hot/view.dart` | 2 | PiliAppBar × 1、SimpleScaffold × 1 |
| `pages/later/controller.dart` | 4 | PiliAlert × 1、PiliButton.text × 2、showPiliDialog × 1 |
| `pages/later/view.dart` | 13 | PiliAppBar × 1、PiliButton.text × 2、PiliIconButton × 1、PiliMenuButton × 2、PiliMenuItem × 5、PiliTabs × 1、SimpleScaffold × 1 |
| `pages/later/widgets/video_card_h_later.dart` | 1 | VideoPress × 1 |
| `pages/later_search/view.dart` | 2 | PiliButton.text × 2 |
| `pages/live/view.dart` | 1 | VideoPress × 1 |
| `pages/live/widgets/live_item_app.dart` | 7 | PiliButton.tonal × 1、PiliCard × 1、PiliChoices × 1、PiliDivider × 1、PiliIconButton × 1、VideoPress × 1、showPiliDialog × 1 |
| `pages/live_area/view.dart` | 4 | PiliAppBar × 1、PiliButton.text × 1、PiliTabs × 1、SimpleScaffold × 1 |
| `pages/live_area_detail/view.dart` | 8 | PiliAppBar × 2、PiliDivider × 1、PiliIconButton × 2、PiliTabs × 1、SimpleScaffold × 1、showPiliSheet × 1 |
| `pages/live_dm_block/view.dart` | 5 | PiliAppBar × 1、PiliFab × 1、PiliTabs × 1、SimpleScaffold × 1、piliTextFormField × 1 |
| `pages/live_emote/view.dart` | 4 | PiliButton.textIcon × 1、PiliDivider × 1、PiliPress × 1、PiliTabs × 1 |
| `pages/live_follow/view.dart` | 2 | PiliAppBar × 1、SimpleScaffold × 1 |
| `pages/live_follow/widgets/live_item_follow.dart` | 2 | PiliCard × 1、VideoPress × 1 |
| `pages/live_room/contribution_rank/view.dart` | 2 | PiliPress × 1、PiliTabs × 1 |
| `pages/live_room/controller.dart` | 5 | PiliAlert × 1、PiliButton.text × 2、PiliLocalTheme × 1、showPiliDialog × 1 |
| `pages/live_room/medal/medal_mixin.dart` | 4 | PiliAlert × 1、PiliListTile × 1、PiliLocalTheme × 1、showPiliDialog × 1 |
| `pages/live_room/superchat/superchat_card.dart` | 6 | PiliMenuItem × 5、showPiliMenu × 1 |
| `pages/live_room/view.dart` | 14 | PiliAppBar × 1、PiliButton.text × 2、PiliIconButton × 2、PiliLocalTheme × 1、PiliMenuButton × 1、PiliMenuItem × 4、PiliPress × 1、PlayerPoster × 1、showPiliSheet × 1 |
| `pages/live_room/widgets/bottom_control.dart` | 4 | PiliMenuButton × 2、PiliMenuItem × 2 |
| `pages/live_room/widgets/chat_panel.dart` | 10 | PiliButton.elevatedIcon × 1、PiliButton.text × 2、PiliMenuItem × 6、showPiliMenu × 1 |
| `pages/live_room/widgets/header_control.dart` | 7 | PiliListTile × 1、PiliMenuButton × 1、PiliMenuItem × 3、PiliPress × 1、showPiliSheet × 1 |
| `pages/live_search/view.dart` | 6 | PiliAppBar × 1、PiliIconButton × 2、PiliTabs × 1、PiliTextField × 1、SimpleScaffold × 1 |
| `pages/live_search/widgets/live_search_room.dart` | 2 | PiliCard × 1、VideoPress × 1 |
| `pages/live_search/widgets/live_search_user.dart` | 1 | VideoPress × 1 |
| `pages/log_table/view.dart` | 3 | PiliAppBar × 1、PiliDivider × 1、SimpleScaffold × 1 |
| `pages/login/controller.dart` | 12 | PiliAlert × 2、PiliButton.text × 6、PiliIconButton × 1、PiliTextField × 1、showPiliDialog × 2 |
| `pages/login/geetest/geetest_webview_dialog.dart` | 3 | PiliAlert × 1、PiliIconButton × 1、showPiliDialog × 1 |
| `pages/login/view.dart` | 29 | PiliAppBar × 1、PiliButton.outlinedIcon × 3、PiliButton.text × 1、PiliButton.textIcon × 4、PiliCheckbox × 1、PiliChoices × 1、PiliIconButton × 5、PiliListTile × 2、PiliMenuButton × 1、PiliMenuItem × 1、PiliTabs × 2、PiliTextField × 5、SimpleScaffold × 1、showPiliDialog × 1 |
| `pages/login_devices/view.dart` | 4 | PiliAppBar × 1、PiliDivider × 1、PiliListTile × 1、SimpleScaffold × 1 |
| `pages/main/view.dart` | 4 | PiliIconButton × 1、PiliNavigation × 1、PiliPageSurface × 1、PiliSidebar × 1 |
| `pages/main_reply/view.dart` | 6 | PiliAppBar × 2、PiliButton.textIcon × 1、PiliFab × 1、SimpleScaffold × 2 |
| `pages/match_info/view.dart` | 4 | PiliAppBar × 2、SimpleScaffold × 2 |
| `pages/match_info/widgets/match_info_item.dart` | 3 | PiliButton.outlined × 2、PiliButton.tonal × 1 |
| `pages/member/controller.dart` | 5 | PiliAlert × 1、PiliButton.text × 3、showPiliDialog × 1 |
| `pages/member/view.dart` | 26 | PiliAlert × 1、PiliButton.text × 1、PiliButton.tonal × 1、PiliIconButton × 2、PiliListTile × 1、PiliMenuButton × 1、PiliMenuItem × 14、PiliPress × 1、PiliTabs × 1、showPiliDialog × 2、showPiliSheet × 1 |
| `pages/member/widget/medal_wall.dart` | 2 | PiliAlert × 1、PiliListTile × 1 |
| `pages/member/widget/user_info_card.dart` | 2 | PiliButton.tonal × 1、PiliLinearProgress × 1 |
| `pages/member_article/widget/item.dart` | 1 | PiliPress × 1 |
| `pages/member_audio/view.dart` | 1 | PiliButton.textIcon × 1 |
| `pages/member_audio/widgets/item.dart` | 1 | PiliPress × 1 |
| `pages/member_cheese/widgets/item.dart` | 1 | VideoPress × 1 |
| `pages/member_coin_arc/view.dart` | 2 | PiliAppBar × 1、SimpleScaffold × 1 |
| `pages/member_coin_arc/widgets/item.dart` | 2 | PiliCard × 1、VideoPress × 1 |
| `pages/member_comic/widgets/item.dart` | 1 | PiliPress × 1 |
| `pages/member_contribute/view.dart` | 1 | PiliTabs × 1 |
| `pages/member_dynamics/view.dart` | 2 | PiliAppBar × 1、SimpleScaffold × 1 |
| `pages/member_favorite/view.dart` | 2 | PiliPress × 2 |
| `pages/member_favorite/widget/item.dart` | 1 | PiliPress × 1 |
| `pages/member_guard/view.dart` | 3 | PiliAppBar × 1、PiliListTile × 1、SimpleScaffold × 1 |
| `pages/member_home/view.dart` | 1 | VideoPress × 1 |
| `pages/member_home/widgets/fav_item.dart` | 1 | PiliPress × 1 |
| `pages/member_home/widgets/video_card_v_member_home.dart` | 2 | PiliCard × 1、VideoPress × 1 |
| `pages/member_like_arc/view.dart` | 2 | PiliAppBar × 1、SimpleScaffold × 1 |
| `pages/member_opus/view.dart` | 3 | PiliChoices × 1、PiliListTile × 1、showPiliDialog × 1 |
| `pages/member_opus/widgets/collection_item.dart` | 3 | PiliCard × 1、PiliDivider × 1、PiliPress × 1 |
| `pages/member_opus/widgets/space_opus_item.dart` | 2 | PiliCard × 1、PiliPress × 1 |
| `pages/member_opus/widgets/space_opus_item_grpc.dart` | 2 | PiliCard × 1、PiliPress × 1 |
| `pages/member_pgc/widgets/pgc_card_v_member_pgc.dart` | 2 | PiliCard × 1、VideoPress × 1 |
| `pages/member_profile/view.dart` | 13 | PiliAlert × 1、PiliAppBar × 1、PiliButton.text × 2、PiliChoices × 1、PiliDivider × 2、PiliListTile × 2、PiliTextField × 1、SimpleScaffold × 1、showPiliDialog × 2 |
| `pages/member_search/child/widgets/search_archive_grpc.dart` | 4 | PiliMenuButton × 1、PiliMenuItem × 2、VideoPress × 1 |
| `pages/member_search/view.dart` | 6 | PiliAppBar × 1、PiliIconButton × 2、PiliTabs × 1、PiliTextField × 1、SimpleScaffold × 1 |
| `pages/member_season_series/view.dart` | 2 | PiliAppBar × 1、SimpleScaffold × 1 |
| `pages/member_season_series/widget/season_series_card.dart` | 1 | VideoPress × 1 |
| `pages/member_shop/view.dart` | 1 | PiliButton.tonal × 1 |
| `pages/member_shop/widgets/item.dart` | 2 | PiliCard × 1、PiliPress × 1 |
| `pages/member_upower_rank/view.dart` | 5 | PiliAppBar × 1、PiliButton.text × 1、PiliListTile × 1、PiliTabs × 1、SimpleScaffold × 1 |
| `pages/member_video/view.dart` | 2 | PiliButton.textIcon × 2 |
| `pages/member_video/widgets/video_card_h_member_video.dart` | 1 | VideoPress × 1 |
| `pages/member_video_web/base/view.dart` | 5 | PiliAppBar × 1、PiliMenuButton × 1、PiliMenuItem × 1、SimpleScaffold × 1、piliTextFormField × 1 |
| `pages/mine/controller.dart` | 4 | PiliBackOverlay.track × 2、PiliButton.text × 2 |
| `pages/mine/view.dart` | 12 | PiliDivider × 1、PiliIconButton × 7、PiliLinearProgress × 1、PiliListTile × 1、PiliPress × 2 |
| `pages/mine/widgets/history_item.dart` | 1 | VideoPress × 1 |
| `pages/mine/widgets/later_item.dart` | 1 | VideoPress × 1 |
| `pages/msg_feed_top/at_me/view.dart` | 5 | PiliAppBar × 1、PiliDivider × 1、PiliIconButton × 1、PiliListTile × 1、SimpleScaffold × 1 |
| `pages/msg_feed_top/like_detail/view.dart` | 6 | PiliAppBar × 1、PiliDivider × 2、PiliListTile × 2、SimpleScaffold × 1 |
| `pages/msg_feed_top/like_me/view.dart` | 7 | PiliAppBar × 1、PiliChoices × 1、PiliDivider × 1、PiliIconButton × 1、PiliListTile × 1、SimpleScaffold × 1、showPiliDialog × 1 |
| `pages/msg_feed_top/reply_me/view.dart` | 5 | PiliAppBar × 1、PiliDivider × 1、PiliIconButton × 1、PiliListTile × 1、SimpleScaffold × 1 |
| `pages/msg_feed_top/sys_msg/view.dart` | 4 | PiliAppBar × 1、PiliDivider × 1、PiliListTile × 1、SimpleScaffold × 1 |
| `pages/music/view.dart` | 7 | PiliAppBar × 1、PiliButton.textIcon × 1、PiliCard × 1、PiliDivider × 1、PiliPress × 1、SimpleScaffold × 1、VideoPress × 1 |
| `pages/music/widget/music_video_card_h.dart` | 1 | VideoPress × 1 |
| `pages/my_reply/view.dart` | 14 | PiliAppBar × 1、PiliChoices × 2、PiliIconButton × 4、PiliListTile × 4、SimpleScaffold × 1、showPiliDialog × 2 |
| `pages/pgc/view.dart` | 5 | PiliAppBar × 1、PiliIconButton × 1、PiliTabs × 2、SimpleScaffold × 1 |
| `pages/pgc/widgets/pgc_card_v.dart` | 2 | PiliCard × 1、VideoPress × 1 |
| `pages/pgc/widgets/pgc_card_v_timeline.dart` | 2 | PiliCard × 1、VideoPress × 1 |
| `pages/pgc_index/view.dart` | 2 | PiliAppBar × 1、SimpleScaffold × 1 |
| `pages/pgc_index/widgets/pgc_card_v_pgc_index.dart` | 2 | PiliCard × 1、VideoPress × 1 |
| `pages/pgc_review/child/view.dart` | 8 | PiliButton.text × 2、PiliButton.textIcon × 1、PiliChoices × 1、PiliDivider × 1、PiliPress × 1、showPiliDialog × 1、showPiliSheet × 1 |
| `pages/pgc_review/post/view.dart` | 4 | PiliAppBar × 1、PiliButton.tonal × 1、PiliIconButton × 1、PiliTextField × 1 |
| `pages/pgc_review/view.dart` | 6 | PiliChoices × 1、PiliFab × 1、PiliTabs × 1、SimpleScaffold × 1、showPiliDialog × 1、showPiliSheet × 1 |
| `pages/popular_precious/view.dart` | 2 | PiliAppBar × 1、SimpleScaffold × 1 |
| `pages/popular_series/view.dart` | 5 | PiliAppBar × 1、PiliDialog × 1、PiliListTile × 1、SimpleScaffold × 1、showPiliDialog × 1 |
| `pages/rank/zone/widget/pgc_rank_item.dart` | 1 | VideoPress × 1 |
| `pages/rcmd/view.dart` | 2 | PiliCard × 1、PiliFab × 1 |
| `pages/save_panel/view.dart` | 1 | PiliDivider × 1 |
| `pages/search/view.dart` | 12 | PiliAppBar × 1、PiliButton.text × 1、PiliButton.textIcon × 2、PiliIconButton × 5、PiliPress × 1、PiliTextField × 1、SimpleScaffold × 1 |
| `pages/search/widgets/hot_keyword.dart` | 2 | PiliHint × 1、PiliPress × 1 |
| `pages/search/widgets/search_text.dart` | 1 | PiliPress × 1 |
| `pages/search_panel/all/view.dart` | 2 | PiliDivider × 2 |
| `pages/search_panel/all/widgets/activity.dart` | 2 | PiliDivider × 1、PiliPress × 1 |
| `pages/search_panel/all/widgets/user.dart` | 3 | PiliDivider × 1、PiliPress × 1、VideoPress × 1 |
| `pages/search_panel/article/controller.dart` | 1 | showPiliSheet × 1 |
| `pages/search_panel/article/view.dart` | 1 | PiliIconButton × 1 |
| `pages/search_panel/article/widgets/item.dart` | 1 | PiliPress × 1 |
| `pages/search_panel/live/widgets/item.dart` | 2 | PiliCard × 1、VideoPress × 1 |
| `pages/search_panel/pgc/widgets/item.dart` | 1 | VideoPress × 1 |
| `pages/search_panel/user/controller.dart` | 1 | showPiliSheet × 1 |
| `pages/search_panel/user/view.dart` | 1 | PiliIconButton × 1 |
| `pages/search_panel/user/widgets/item.dart` | 1 | PiliPress × 1 |
| `pages/search_panel/video/controller.dart` | 1 | showPiliSheet × 1 |
| `pages/search_panel/video/view.dart` | 1 | PiliIconButton × 1 |
| `pages/search_result/view.dart` | 3 | PiliAppBar × 1、PiliTabs × 1、SimpleScaffold × 1 |
| `pages/search_trending/view.dart` | 4 | PiliAppBar × 1、PiliDivider × 1、PiliListTile × 1、SimpleScaffold × 1 |
| `pages/setting/common_setting.dart` | 6 | PiliAppBar × 1、PiliDivider × 1、PiliNavigation × 1、SimpleScaffold × 1、prism.Surface × 1、prism.generateSliverSection × 1 |
| `pages/setting/models/dm_settings.dart` | 5 | PiliAlert × 1、PiliButton.text × 2、piliTextFormField × 1、showPiliDialog × 1 |
| `pages/setting/models/dyn_settings.dart` | 5 | PiliAlert × 1、PiliButton.text × 2、piliTextFormField × 1、showPiliDialog × 1 |
| `pages/setting/models/extra_settings.dart` | 24 | PiliAlert × 4、PiliButton.text × 6、PiliChoices × 1、PiliRadioTile × 1、PiliTextField × 1、piliTextFormField × 3、showPiliDialog × 8 |
| `pages/setting/models/model.dart` | 11 | PiliAlert × 2、PiliButton.text × 4、PiliTextField × 1、piliTextFormField × 1、showPiliDialog × 3 |
| `pages/setting/models/play_settings.dart` | 11 | PiliAlert × 1、PiliButton.text × 2、PiliTextField × 1、showPiliDialog × 7 |
| `pages/setting/models/privacy_settings.dart` | 9 | PiliAlert × 2、PiliButton.text × 3、PiliIconButton × 1、PiliTextField × 1、showPiliDialog × 2 |
| `pages/setting/models/recommend_settings.dart` | 1 | showPiliDialog × 1 |
| `pages/setting/models/reply_settings.dart` | 12 | PiliAlert × 2、PiliButton.text × 5、piliTextFormField × 2、showPiliDialog × 3 |
| `pages/setting/models/style_settings.dart` | 23 | PiliAlert × 3、PiliButton.text × 7、PiliSlider × 1、PiliSwitch × 1、piliTextFormField × 2、showPiliDialog × 9 |
| `pages/setting/models/video_settings.dart` | 28 | PiliAlert × 3、PiliButton.text × 6、PiliSwitch × 1、piliTextFormField × 3、showPiliDialog × 15 |
| `pages/setting/pages/bar_set.dart` | 5 | PiliAppBar × 1、PiliButton.text × 2、PiliCheckboxListTile × 1、SimpleScaffold × 1 |
| `pages/setting/pages/color_select.dart` | 13 | PiliAlert × 1、PiliAppBar × 1、PiliCard × 1、PiliCheckbox × 1、PiliIconButton × 2、PiliListTile × 2、PiliMenuItem × 1、PiliTabs × 1、SimpleScaffold × 1、showPiliDialog × 2 |
| `pages/setting/pages/display_mode.dart` | 3 | PiliAppBar × 1、PiliRadioTile × 1、SimpleScaffold × 1 |
| `pages/setting/pages/font_setting.dart` | 11 | PiliAppBar × 1、PiliButton.text × 2、PiliDivider × 1、PiliListTile × 4、PiliSlider × 2、SimpleScaffold × 1 |
| `pages/setting/pages/fullscreen_sc.dart` | 6 | PiliAppBar × 1、PiliButton.text × 1、PiliSlider × 2、PiliSwitch × 1、SimpleScaffold × 1 |
| `pages/setting/pages/logs.dart` | 8 | PiliAppBar × 1、PiliCard × 1、PiliMenuButton × 1、PiliMenuItem × 5 |
| `pages/setting/pages/play_speed_set.dart` | 14 | PiliAlert × 1、PiliAppBar × 1、PiliButton.text × 4、PiliButton.tonal × 1、PiliListTile × 3、SimpleScaffold × 1、piliTextFormField × 1、showPiliDialog × 1、showPiliSheet × 1 |
| `pages/setting/slide_color_picker.dart` | 5 | PiliButton.text × 3、PiliSlider × 1、PiliTextField × 1 |
| `pages/setting/view.dart` | 18 | PiliAlert × 1、PiliAppBar × 1、PiliButton.text × 3、PiliPress × 1、SimpleScaffold × 1、prism.DecorationListItem × 3、prism.Surface × 2、prism.generateSection × 4、showPiliDialog × 2 |
| `pages/setting/widgets/checkbox_num.dart` | 1 | PiliPress × 1 |
| `pages/setting/widgets/checkbox_num_list_tile.dart` | 1 | PiliListTile × 1 |
| `pages/setting/widgets/dual_slider_dialog.dart` | 5 | PiliAlert × 1、PiliButton.text × 2、PiliSlider × 2 |
| `pages/setting/widgets/multi_select_dialog.dart` | 4 | PiliAlert × 1、PiliButton.text × 2、PiliCheckboxListTile × 1 |
| `pages/setting/widgets/normal_item.dart` | 1 | PiliListTile × 1 |
| `pages/setting/widgets/ordered_multi_select_dialog.dart` | 3 | PiliAlert × 1、PiliButton.text × 2 |
| `pages/setting/widgets/popup_item.dart` | 3 | PiliListTile × 1、PiliMenuItem × 1、showPiliMenu × 1 |
| `pages/setting/widgets/select_dialog.dart` | 2 | PiliAlert × 1、PiliRadioTile × 1 |
| `pages/setting/widgets/slider_dialog.dart` | 4 | PiliAlert × 1、PiliButton.text × 2、PiliSlider × 1 |
| `pages/setting/widgets/switch_item.dart` | 2 | PiliListTile × 1、PiliSwitch × 1 |
| `pages/settings_search/view.dart` | 4 | PiliAppBar × 1、PiliIconButton × 1、PiliTextField × 1、SimpleScaffold × 1 |
| `pages/share/view.dart` | 2 | PiliButton.tonal × 1、PiliTextField × 1 |
| `pages/space_setting/view.dart` | 6 | PiliAppBar × 1、PiliDivider × 2、PiliListTile × 1、PiliSwitch × 1、SimpleScaffold × 1 |
| `pages/sponsor_block/block_mixin.dart` | 9 | PiliChoices × 3、PiliIconButton × 1、PiliListTile × 2、showPiliDialog × 3 |
| `pages/sponsor_block/view.dart` | 36 | PiliAlert × 4、PiliAppBar × 1、PiliButton.text × 8、PiliDivider × 2、PiliListTile × 9、PiliMenuButton × 1、PiliMenuItem × 1、PiliSwitch × 2、SimpleScaffold × 1、piliTextFormField × 3、showPiliDialog × 4 |
| `pages/subscription/controller.dart` | 4 | PiliAlert × 1、PiliButton.text × 2、showPiliDialog × 1 |
| `pages/subscription/view.dart` | 2 | PiliAppBar × 1、SimpleScaffold × 1 |
| `pages/subscription/widgets/item.dart` | 2 | PiliIconButton × 1、PiliPress × 1 |
| `pages/subscription_detail/widget/sub_video_card.dart` | 1 | VideoPress × 1 |
| `pages/video/ai_conclusion/view.dart` | 1 | PiliDivider × 1 |
| `pages/video/controller.dart` | 9 | PiliAlert × 1、PiliButton.text × 1、PiliLocalTheme × 4、piliTextFormField × 1、showPiliDialog × 1、showPiliSheet × 1 |
| `pages/video/download_panel/view.dart` | 7 | PiliDivider × 1、PiliMenuButton × 2、PiliMenuItem × 2、PiliPress × 2 |
| `pages/video/introduction/local/view.dart` | 1 | PiliPress × 1 |
| `pages/video/introduction/pgc/controller.dart` | 3 | PiliChoices × 1、showPiliDialog × 1、showPiliSheet × 1 |
| `pages/video/introduction/pgc/view.dart` | 1 | PiliButton.tonal × 1 |
| `pages/video/introduction/pgc/widgets/episode.dart` | 2 | PiliButton.text × 1、PiliPress × 1 |
| `pages/video/introduction/pgc/widgets/intro_detail.dart` | 2 | PiliIconButton × 1、PiliTabs × 1 |
| `pages/video/introduction/pgc/widgets/season.dart` | 1 | PiliPress × 1 |
| `pages/video/introduction/ugc/controller.dart` | 8 | PiliChoices × 1、PiliListTile × 5、showPiliDialog × 1、showPiliSheet × 1 |
| `pages/video/introduction/ugc/view.dart` | 3 | PiliButton.text × 1、PiliButton.textIcon × 1、PiliPress × 1 |
| `pages/video/introduction/ugc/widgets/action_item.dart` | 1 | PiliPress × 1 |
| `pages/video/introduction/ugc/widgets/menu_row.dart` | 3 | PiliHint × 1、PiliPress × 2 |
| `pages/video/introduction/ugc/widgets/page.dart` | 2 | PiliButton.text × 1、PiliPress × 1 |
| `pages/video/introduction/ugc/widgets/season.dart` | 1 | PiliPress × 1 |
| `pages/video/medialist/view.dart` | 2 | PiliPress × 2 |
| `pages/video/member/view.dart` | 3 | PiliButton.outlined × 1、PiliButton.textIcon × 1、PiliButton.tonal × 1 |
| `pages/video/note/view.dart` | 4 | PiliButton.tonal × 1、PiliDivider × 1、PiliIconButton × 1、PiliPress × 1 |
| `pages/video/post_panel/popup_menu_text.dart` | 1 | PiliMenuButton × 1 |
| `pages/video/post_panel/view.dart` | 14 | PiliAlert × 2、PiliButton.text × 4、PiliFab × 1、PiliMenuItem × 2、SimpleScaffold × 1、piliTextFormField × 1、showPiliDialog × 2、showPiliSheet × 1 |
| `pages/video/reply/view.dart` | 2 | PiliButton.textIcon × 1、PiliFab × 1 |
| `pages/video/reply/widgets/reply_item_grpc.dart` | 25 | PiliAlert × 1、PiliButton.text × 4、PiliDivider × 1、PiliListTile × 12、PiliPress × 4、showPiliDialog × 1、showPiliSheet × 2 |
| `pages/video/reply/widgets/zan_grpc.dart` | 2 | PiliButton.text × 2 |
| `pages/video/reply_new/view.dart` | 3 | PiliButton.tonal × 1、PiliDivider × 1、PiliLocalTheme × 1 |
| `pages/video/reply_reply/view.dart` | 8 | PiliAppBar × 1、PiliButton.textIcon × 1、PiliDivider × 1、PiliIconButton × 3、PiliLinearProgress × 1、SimpleScaffold × 1 |
| `pages/video/reply_search_item/child/widgets/item.dart` | 1 | PiliPress × 1 |
| `pages/video/reply_search_item/view.dart` | 6 | PiliAppBar × 1、PiliIconButton × 2、PiliTabs × 1、PiliTextField × 1、SimpleScaffold × 1 |
| `pages/video/send_danmaku/view.dart` | 3 | PiliAlert × 1、PiliTextField × 1、showPiliDialog × 1 |
| `pages/video/view.dart` | 26 | PiliButton.text × 1、PiliButton.tonal × 1、PiliDivider × 2、PiliFab × 1、PiliIconButton × 8、PiliLocalTheme × 2、PiliMenuButton × 1、PiliMenuItem × 6、PiliPress × 1、PiliTabs × 1、PlayerPoster × 1、SimpleScaffold × 1 |
| `pages/video/view_point/view.dart` | 3 | PiliPress × 1、PiliSwitch × 1、SimpleScaffold × 1 |
| `pages/video/widgets/header_control.dart` | 59 | PiliAlert × 1、PiliButton.text × 1、PiliChoices × 1、PiliIconButton × 12、PiliListTile × 32、PiliMenuButton × 1、PiliMenuItem × 1、PiliSlider × 7、showPiliDialog × 3 |
| `pages/video/widgets/header_mixin.dart` | 12 | PiliButton.text × 1、PiliLocalTheme × 1、PiliSlider × 10 |
| `pages/webdav/view.dart` | 10 | PiliAppBar × 1、PiliButton.tonal × 2、PiliFab × 1、PiliIconButton × 1、PiliTextField × 4、SimpleScaffold × 1 |
| `pages/webview/view.dart` | 12 | PiliAlert × 1、PiliAppBar × 2、PiliButton.text × 2、PiliIconButton × 1、PiliLinearProgress × 2、PiliMenuButton × 1、PiliMenuItem × 2、showPiliDialog × 1 |
| `pages/whisper/view.dart` | 7 | PiliAppBar × 1、PiliDivider × 1、PiliIconButton × 2、PiliMenuButton × 1、PiliMenuItem × 1、SimpleScaffold × 1 |
| `pages/whisper/widgets/item.dart` | 8 | PiliChoices × 1、PiliListTile × 1、PiliMenuItem × 4、showPiliDialog × 1、showPiliMenu × 1 |
| `pages/whisper_block/view.dart` | 7 | PiliAppBar × 1、PiliButton.tonal × 3、SimpleScaffold × 1、piliTextFormField × 1、showPiliSheet × 1 |
| `pages/whisper_detail/view.dart` | 12 | PiliAlert × 1、PiliAppBar × 1、PiliIconButton × 3、PiliListTile × 2、PiliMenuItem × 2、SimpleScaffold × 1、showPiliDialog × 1、showPiliMenu × 1 |
| `pages/whisper_detail/widget/chat_item.dart` | 7 | PiliDivider × 3、VideoPress × 4 |
| `pages/whisper_link_setting/view.dart` | 14 | PiliAppBar × 1、PiliDivider × 2、PiliListTile × 6、PiliSwitch × 4、SimpleScaffold × 1 |
| `pages/whisper_secondary/view.dart` | 5 | PiliAppBar × 1、PiliDivider × 1、PiliMenuButton × 1、PiliMenuItem × 1、SimpleScaffold × 1 |
| `pages/whisper_settings/view.dart` | 5 | PiliAppBar × 1、PiliChoices × 1、PiliDivider × 1、SimpleScaffold × 1、showPiliDialog × 1 |
| `pages/whisper_settings/widgets/item.dart` | 5 | PiliDivider × 1、PiliListTile × 3、PiliSwitch × 1 |
| `plugin/linux_webview.dart` | 1 | PiliActivity × 1 |
| `plugin/pl_player/controller.dart` | 1 | showPiliDialog × 1 |
| `plugin/pl_player/view/view.dart` | 24 | PiliAlert × 1、PiliBackOverlay.track × 2、PiliButton.text × 2、PiliButton.tonal × 1、PiliMenuButton × 6、PiliMenuItem × 10、PlayerPoster × 1、showPiliDialog × 1 |
| `plugin/pl_player/widgets/backward_seek.dart` | 1 | PiliPress × 1 |
| `plugin/pl_player/widgets/common_btn.dart` | 1 | PiliHint × 1 |
| `plugin/pl_player/widgets/forward_seek.dart` | 1 | PiliPress × 1 |
| `services/shutdown_timer_service.dart` | 9 | PiliAlert × 1、PiliButton.text × 2、PiliListTile × 3、PiliLocalTheme × 1、PiliSwitch × 1、showPiliDialog × 1 |
| `utils/app_scheme.dart` | 4 | PiliAppBar × 2、SimpleScaffold × 2 |
| `utils/image_utils.dart` | 3 | PiliAlert × 1、PiliBackOverlay.track × 1、PiliButton.text × 1 |
| `utils/page_utils.dart` | 2 | showPiliSheet × 2 |
| `utils/reply_utils.dart` | 4 | PiliAlert × 1、PiliButton.text × 2、showPiliDialog × 1 |
| `utils/request_utils.dart` | 16 | PiliAlert × 3、PiliButton.text × 5、PiliChoices × 1、PiliRadioTile × 1、piliTextFormField × 1、showPiliDialog × 4、showPiliSheet × 1 |
| `utils/update.dart` | 6 | PiliAlert × 1、PiliBackOverlay.track × 1、PiliButton.text × 4 |
