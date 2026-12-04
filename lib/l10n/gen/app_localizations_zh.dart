// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Chinese (`zh`).
class AppLocalizationsZh extends AppLocalizations {
  AppLocalizationsZh([String locale = 'zh']) : super(locale);

  @override
  String get appTitle => 'Jogo Cell';

  @override
  String get navHome => '首页';

  @override
  String get navGames => '游戏';

  @override
  String get navRankings => '排行榜';

  @override
  String get navProfile => '个人资料';

  @override
  String homeGreeting(String name) {
    return '你好，$name';
  }

  @override
  String get homeWelcome => '欢迎';

  @override
  String get homeDailyTitle => '每日挑战';

  @override
  String get homeDailySubtitle => '今天所有人挑战同一道题';

  @override
  String get homeAllGames => '全部游戏';

  @override
  String get comingSoon => '即将推出';

  @override
  String get play => '开始';

  @override
  String get gameTramaName => '连线';

  @override
  String get gameTramaTagline => '连接相同颜色的点并填满整个棋盘';

  @override
  String get gameSaidaName => '出口';

  @override
  String get gameSaidaTagline => '沿箭头方向把方块滑出去';

  @override
  String get gamePinosName => '插销';

  @override
  String get gamePinosTagline => '拔出插销，放下木板';

  @override
  String get gamePilhaName => '叠牌';

  @override
  String get gamePilhaTagline => '逐层消除可用的成对牌';

  @override
  String get gameSomaName => '求和';

  @override
  String get gameSomaTagline => '填满网格，让每个总和都正确';

  @override
  String get modeCampaign => '闯关';

  @override
  String get modeEndless => '无尽';

  @override
  String get modeDaily => '每日';

  @override
  String get modeCampaignDesc => '一条路线共 250 关，越往后越难';

  @override
  String get modeEndlessDesc => '无尽的谜题，每解开一题就更难一些';

  @override
  String get modeDailyDesc => '每天一道，所有人相同';

  @override
  String get difficultyEasy => '简单';

  @override
  String get difficultyMedium => '中等';

  @override
  String get difficultyHard => '困难';

  @override
  String get difficultyExtreme => '极限';

  @override
  String get difficultyCompetitive => '竞技';

  @override
  String get levelSelectTitle => '关卡';

  @override
  String get levelLocked => '未解锁';

  @override
  String get gameInDevelopment => '这个游戏还在制作中，将在下一阶段推出。';

  @override
  String get rankingsTitle => '排行榜';

  @override
  String get rankingsOfflineBanner => '在线排行榜暂未开放。这里显示你在本设备上的最佳成绩。';

  @override
  String get rankingsEmpty => '还没有成绩。玩一局后，分数会显示在这里。';

  @override
  String get periodDaily => '今天';

  @override
  String get periodWeekly => '本周';

  @override
  String get periodMonthly => '本月';

  @override
  String get periodAllTime => '总榜';

  @override
  String get rankingsAllGames => '全部游戏';

  @override
  String movesCount(num count) {
    final intl.NumberFormat countNumberFormat = intl.NumberFormat.compact(
      locale: localeName,
    );
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString 步',
    );
    return '$_temp0';
  }

  @override
  String pointsCount(int points) {
    return '$points 分';
  }

  @override
  String get profileTitle => '个人资料';

  @override
  String get profilePlayerId => '玩家 ID';

  @override
  String get profileNicknameLocalNote => '已在本设备上保留。在线功能上线后将进行全球确认。';

  @override
  String get statGamesPlayed => '已玩局数';

  @override
  String get statLevelsCompleted => '已完成关卡';

  @override
  String get statPlayTime => '游戏时长';

  @override
  String get statBestEndless => '无尽模式最高分';

  @override
  String get statDailyStreak => '每日连续天数';

  @override
  String get achievementsTitle => '成就';

  @override
  String get achievementsEmpty => '成就将随第一个游戏推出。';

  @override
  String get settingsTitle => '设置';

  @override
  String get settingsLanguage => '语言';

  @override
  String get settingsLanguageSystem => '设备语言';

  @override
  String get settingsTheme => '主题';

  @override
  String get themeSystem => '自动';

  @override
  String get themeLight => '浅色';

  @override
  String get themeDark => '深色';

  @override
  String get settingsSound => '声音';

  @override
  String get settingsHaptics => '振动';

  @override
  String get settingsBackup => '备份与转移';

  @override
  String get settingsBackupSoon => '导出和导入将在后续阶段推出。';

  @override
  String get settingsPrivacy => '隐私';

  @override
  String get settingsPrivacyText => '我们不收集邮箱、电话号码或姓名。你的进度保存在本设备上。';

  @override
  String get settingsAbout => '关于';

  @override
  String settingsVersion(String version) {
    return '版本 $version';
  }

  @override
  String get nicknameTitle => '选择你的昵称';

  @override
  String get nicknameSubtitle => '其他玩家会看到这个名字。无需邮箱或密码。';

  @override
  String get nicknameHint => '昵称';

  @override
  String get nicknameRules => '3 到 16 个字母、数字、_ 或 .';

  @override
  String get nicknameConfirm => '开始游戏';

  @override
  String get nicknameAvailable => '可用';

  @override
  String get nicknameErrorTooShort => '太短';

  @override
  String get nicknameErrorTooLong => '太长';

  @override
  String get nicknameErrorInvalidChars => '只能使用字母、数字、_ 和 .';

  @override
  String get nicknameErrorMixedScripts => '同一个名字中不要混用不同文字';

  @override
  String get nicknameErrorReserved => '该名称已被保留';

  @override
  String get nicknameErrorOffensive => '不允许使用该名称';

  @override
  String get nicknameErrorTaken => '已被使用';

  @override
  String get nicknameChange => '更改昵称';

  @override
  String get cancel => '取消';

  @override
  String get save => '保存';

  @override
  String durationMinutes(int minutes) {
    return '$minutes 分钟';
  }

  @override
  String get tramaMoves => '步数';

  @override
  String get tramaFilled => '已填充';

  @override
  String get tramaPairs => '配对';

  @override
  String get tramaTime => '时间';

  @override
  String get undo => '撤销';

  @override
  String get restart => '重新开始';

  @override
  String get levelComplete => '过关！';

  @override
  String get nextLevel => '下一关';

  @override
  String get back => '返回';

  @override
  String get scoreLabel => '得分';

  @override
  String levelTitle(int level) {
    return '第 $level 关';
  }

  @override
  String get endlessRunOver => '时间到！';

  @override
  String endlessSolved(num count) {
    final intl.NumberFormat countNumberFormat = intl.NumberFormat.compact(
      locale: localeName,
    );
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '已解出 $countString 题',
    );
    return '$_temp0';
  }

  @override
  String get comboLabel => '连击';

  @override
  String get dailyPracticeNote => '你今天已经玩过每日挑战。本局为练习，不会改变成绩。';

  @override
  String get copyResult => '复制成绩';

  @override
  String get copied => '已复制';

  @override
  String dailyShareText(
    String game,
    String difficulty,
    int score,
    int moves,
    String time,
  ) {
    return '$game 每日 · $difficulty：$score 分，$moves 步，$time';
  }

  @override
  String get playAgain => '再玩一次';

  @override
  String seedLabel(String seed) {
    return '种子 $seed';
  }

  @override
  String get tramaHowTo => '把每对相同颜色的点连起来。路径不能交叉，所有格子都必须填满。';

  @override
  String starsLabel(int count) {
    return '3 颗星中的 $count 颗';
  }

  @override
  String get outOfLives => '生命值用完了';

  @override
  String get tryAgain => '再试一次';

  @override
  String get livesLabel => '生命';

  @override
  String get saidaHowTo => '点击方块，它会沿箭头方向滑动。只有通往边缘的路是空的才能出去。紫色方块会在每次有方块离开时旋转。';

  @override
  String get saidaBlocksLeft => '方块';

  @override
  String get mistakesLabel => '失误';

  @override
  String continueStage(int stage) {
    return '继续 · 第 $stage 关';
  }

  @override
  String trailProgress(int done, int total) {
    return '已完成 $done/$total 关';
  }

  @override
  String get allLevels => '全部关卡';

  @override
  String get pinosHowTo =>
      '点击插销把它拔出。木板下面的插销要等一等。插销拔完，木板就会掉落。托盘里同色的三个插销会消失；托盘满了就输了。';

  @override
  String get pinosPinsLeft => '插销';

  @override
  String get pinosTrayFull => '托盘满了！';

  @override
  String get pilhaHowTo => '点击两张符号相同的可用牌即可消除。牌上面没有东西，且左边或右边空着，就是可用牌。变淡的牌还不能选。';

  @override
  String get pilhaTilesLeft => '牌';

  @override
  String get pilhaStuck => '没有可用的成对牌了！';

  @override
  String get somaHowTo =>
      '点击格子把它涂色。每一行和每一列中，涂色数字之和要等于末端的总数。只要所有总数都对上，任何组合都算过关。';

  @override
  String get somaLines => '总数';
}
