// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Chinese (`zh`).
class AppLocalizationsZh extends AppLocalizations {
  AppLocalizationsZh([String locale = 'zh']) : super(locale);

  @override
  String get appTitle => 'Massive IQ';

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
  String get homeDailySubtitle => '今天所有人同一个挑战';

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
  String get gamePinosName => '拧螺丝';

  @override
  String get gamePinosTagline => '拧下螺丝，让木板掉落';

  @override
  String get gamePilhaName => '麻将叠叠';

  @override
  String get gamePilhaTagline => '配对麻将：一层层清空桌面';

  @override
  String get gameSomaName => '求和';

  @override
  String get gameSomaTagline => '填满网格，让每个总和都正确';

  @override
  String get modeCampaign => '闯关';

  @override
  String get modeEndless => 'IQ挑战';

  @override
  String get modeDaily => '每日';

  @override
  String modeCampaignDesc(int count) {
    return '一条路线共 $count 关，越往后越难';
  }

  @override
  String get modeEndlessDesc => '无尽的谜题，每解开一题就更难一些';

  @override
  String get modeDailyDesc => '每天一道超大谜题，所有人相同';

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
  String get statBestEndless => 'IQ挑战最高分';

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
  String get settingsBackupSoon => '导出和导入你的进度';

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
  String get saidaHowTo =>
      '点按方块，它会沿箭头方向滑动。只有到边缘的路通畅时才会离开。蓝色方块下面还有一个；紫色方块在每次有方块离开时旋转。';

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
      '点击螺丝把它拧下。木板下面的螺丝要等一等。没有螺丝，木板就会掉落。盒子里三颗同色螺丝会消失；盒子满了就输了。';

  @override
  String get pinosPinsLeft => '螺丝';

  @override
  String get pinosTrayFull => '盒子满了！';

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

  @override
  String get gameQuadraName => '方阵';

  @override
  String get gameQuadraTagline => '每行、每列、每宫每个符号只出现一次';

  @override
  String get gameFundeName => '融合';

  @override
  String get gameFundeTagline => '滑动合并数字，四种不同规则';

  @override
  String get gameEncaixeName => '拼嵌';

  @override
  String get gameEncaixeTagline => '放置方块，填满行与列';

  @override
  String get fundeRuleDobro => '翻倍';

  @override
  String get fundeRuleTrio => '三合';

  @override
  String get fundeRuleFibo => '斐波';

  @override
  String get fundeRuleMuralha => '城墙';

  @override
  String get fundeRuleDobroDesc => '两个相同的数合成两倍：1+1=2，2+2=4…';

  @override
  String get fundeRuleTrioDesc => '三个相同的数连成一线才合并：1,1,1 → 3；3,3,3 → 9';

  @override
  String get fundeRuleFiboDesc => '数列 1, 1, 2, 3, 5, 8… 中相邻的两数相加';

  @override
  String get fundeRuleMuralhaDesc => '与翻倍相同，但有固定的石块挡路';

  @override
  String get fundeHowTo => '滑动移动所有数字块。符合所选规则的块会合并并得分。每步都会出现新块，无法移动时游戏结束。';

  @override
  String get fundeBestTile => '最大块';

  @override
  String get encaixeHowTo =>
      '把方块拖到格子里。填满的行和列会消除并得分，一次消多条得分更高。点按方块可旋转（消耗一次旋转；一次消两条可再得一次）。没有方块能放下时结束。';

  @override
  String get encaixeLines => '消行';

  @override
  String get encaixeTurns => '旋转';

  @override
  String get quadraHowTo =>
      '点按空格并选择符号。每行、每列、每宫中每个符号只能出现一次。连续答对会提高连击；答错会扣分并重置连击。可用笔记标记候选。';

  @override
  String get quadraNotes => '笔记';

  @override
  String get quadraErase => '清除笔记';

  @override
  String get sizeMassive => '超大';

  @override
  String get boardSizeLabel => '棋盘大小';

  @override
  String get ruleLabel => '规则';

  @override
  String get bestLabel => '最佳';

  @override
  String get newRecord => '新纪录！';

  @override
  String get gameOverTitle => '游戏结束';

  @override
  String get boardCleared => '格子完成！';

  @override
  String get newGame => '新游戏';

  @override
  String get newGameConfirm => '开始新游戏？本局不会保存。';

  @override
  String get generatingBoard => '正在生成棋盘…';

  @override
  String get howToPlay => '玩法';

  @override
  String get scoreModeTitle => '自由模式';

  @override
  String get scoreModeDesc => '没有关卡：玩到无路可走，刷新纪录。每种大小单独记录。';

  @override
  String get adTestTitle => '测试广告';

  @override
  String get adTestBody => '应用发布后这里会显示真实广告。';

  @override
  String get adCollect => '领取';

  @override
  String get storeTestTitle => '测试购买';

  @override
  String storeTestBody(int count) {
    return '商店尚未接入。不会扣费：你将获得 $count 颗测试钻石。';
  }

  @override
  String get storeTestConfirm => '领取';

  @override
  String get storeTestBanner => '商店和广告处于测试模式：不会扣费。正式支付将在上架后开放。';

  @override
  String get itemNoEffect => '此道具现在无效';

  @override
  String get gameSettings => '游戏设置';

  @override
  String get itemReveal => '揭示';

  @override
  String get itemRevealDesc => '用正确答案填入所选格子。';

  @override
  String get itemUndo => '撤销';

  @override
  String get itemUndoDesc => '撤回上一步。';

  @override
  String get itemHammer => '锤子';

  @override
  String get itemHammerDesc => '选择一个要击碎的块。';

  @override
  String get itemShuffle => '换一手';

  @override
  String get itemShuffleDesc => '更换手中的三个方块。';

  @override
  String get itemBomb => '炸弹';

  @override
  String get itemBombDesc => '选择爆炸位置：清除周围区域。';

  @override
  String get shopTitle => '商店';

  @override
  String get shopDiamonds => '钻石';

  @override
  String get shopItems => '特殊道具';

  @override
  String shopWatchAd(int count) {
    return '看广告：+$count 钻石';
  }

  @override
  String diamondsCount(int count) {
    return '$count 颗钻石';
  }

  @override
  String get getWithAd => '看广告获得';

  @override
  String buyForDiamonds(int cost, int have) {
    return '使用 $cost 颗钻石（拥有 $have）';
  }

  @override
  String get reviveQuestion => '要从这里继续吗？';

  @override
  String get reviveWithAd => '看广告继续';

  @override
  String get reviveNo => '结束';

  @override
  String get sessionResumed => '已从上次离开的地方继续';

  @override
  String get gotIt => '明白了，开始玩！';

  @override
  String dailyReward(int n) {
    return '今日奖励：+$n 💎';
  }

  @override
  String dailyStreak(int days) {
    return '连续 $days 天！明天奖励更多。';
  }

  @override
  String dailyRewardHint(int n) {
    return '完成可得 $n 💎';
  }

  @override
  String get dailyRewardDone => '今日奖励已领取 ✓';

  @override
  String get gameDesmontaName => '拆拆乐';

  @override
  String get gameDesmontaTagline => '按箭头方向抽出小方块，直到整块消失';

  @override
  String get desmontaHowTo => '用手指拖动来转动方块。点按小方块：前面没有东西时，它会沿箭头方向离开。注意：步数和时间有限。';

  @override
  String get desmontaLeft => '方块';

  @override
  String get movesLeftLabel => '步数';

  @override
  String get outOfTime => '时间到';

  @override
  String get outOfMoves => '步数用完';

  @override
  String get invertRotation => '反转旋转';

  @override
  String get resetView => '回到初始视角';

  @override
  String get itemPick => '镊子';

  @override
  String get itemPickDesc => '点按一个方块将其取出，即使被挡住。';

  @override
  String get itemMix => '打乱';

  @override
  String get itemMixDesc => '更换剩余方块的箭头，保证有解。';

  @override
  String get pickPrompt => '点按要取出的方块';

  @override
  String get appSubtitle => '思维挑战';

  @override
  String get hintButton => '提示';

  @override
  String get hintFree => '免费';

  @override
  String get hintAdShort => '广告';

  @override
  String get hintTitle => '使用提示？';

  @override
  String get hintDesc => '提示会显示一步正确走法或标出错误。每次提示扣一颗星。';

  @override
  String get hintDailyNote => '每日挑战：第1次提示免费，第2次看广告。';

  @override
  String get hintWatchAd => '看广告并使用提示';

  @override
  String get hintFreeUsed => '每日挑战免费提示';

  @override
  String hintWrongMarked(int count) {
    return '红色的$count格是错的';
  }

  @override
  String get hintAllRight => '目前没有错误。小手会提示下一步。';

  @override
  String hintsUsedNote(int count) {
    return '已用提示：$count（−$count ⭐）';
  }

  @override
  String get zoomReset => '恢复大小';

  @override
  String get gameSobeName => '上升';

  @override
  String get gameSobeTagline => '把方块往上发射，合并相同数字';

  @override
  String get sobeHowTo =>
      '点击一列发射下一个方块：它会上升到碰到该列最后一个方块。上方或旁边相同的方块会合并翻倍，还能连锁。下一个方块放不进任何一列时游戏结束。';

  @override
  String get modeDailyHardDesc => '每天一个难题，所有人相同';

  @override
  String get rankingsTabDemo => '演示';

  @override
  String get rankingsTabMine => '我的成绩';

  @override
  String get rankingsDemoBanner =>
      '演示排行榜：用于练习竞争的虚构玩家。你的真实成绩单独保存；真正的排行榜将随在线模式推出。';

  @override
  String get rankingsDailyBoard => '今日挑战';

  @override
  String get rankingsRecordsBoard => '纪录';

  @override
  String get rankingsByTime => '最佳时间';

  @override
  String get rankingsByScore => '最高分';

  @override
  String get rankingsEndlessNote => 'IQ挑战最佳';

  @override
  String get rankingsYou => '你';

  @override
  String rankingsPosition(int rank, int total) {
    return '你的名次：$total 人中第 $rank';
  }

  @override
  String get rankingsNotPlayed => '你还没有上榜。来玩一局吧！';

  @override
  String goalNext(String name, String value) {
    return '下一个目标：超过 $name（$value）';
  }

  @override
  String get goalTop => '你是演示排行榜第一名！';

  @override
  String goalEnter(String value) {
    return '目标：进入榜单（$value）';
  }

  @override
  String yourRecord(String value) {
    return '你的纪录：$value';
  }

  @override
  String yourBestTime(String value) {
    return '你的最佳时间：$value';
  }

  @override
  String demoRankShort(int rank) {
    return '演示排行榜第 $rank 名';
  }

  @override
  String get competeTitle => '竞争';

  @override
  String bonusRecord(int n) {
    return '个人新纪录：+$n 💎';
  }

  @override
  String bonusMilestone(int n, int stage) {
    return '到达第 $stage 关：+$n 💎';
  }

  @override
  String achUnlocked(String name) {
    return '成就：$name';
  }

  @override
  String get achClaimInProfile => '前往 个人资料 › 成就 领取奖励';

  @override
  String get achClaim => '领取';

  @override
  String achClaimAll(int n) {
    return '全部领取（$n）';
  }

  @override
  String achSummary(int done, int total) {
    return '已解锁 $done/$total';
  }

  @override
  String achToClaim(int n) {
    return '$n 个待领取';
  }

  @override
  String get achGeneral => '综合';

  @override
  String get achSecretName => '隐藏成就';

  @override
  String get achSecretHint => '继续游戏来发现它';

  @override
  String get achFirst => '完成第一局';

  @override
  String achPlays(int n) {
    return '完成 $n 局';
  }

  @override
  String achScore(String points) {
    return '一局得到 $points 分';
  }

  @override
  String achScoreEndless(String points) {
    return 'IQ挑战一局得到 $points 分';
  }

  @override
  String achDailyTime(String time) {
    return '在 $time 内完成每日挑战';
  }

  @override
  String achStreak(int n) {
    return '连续通过 $n 关不失败';
  }

  @override
  String achDaily(int n) {
    return '完成 $n 次每日挑战';
  }

  @override
  String achStages(int n) {
    return '通过 $n 关';
  }

  @override
  String achStagesAll(int n) {
    return '通过全部 $n 关';
  }

  @override
  String achPerfect(int n) {
    return '不用提示在 $n 关获得 3 星';
  }

  @override
  String achTotalPlays(int n) {
    return '总共完成 $n 局';
  }

  @override
  String achExplorer(int n) {
    return '玩遍全部 $n 款游戏';
  }

  @override
  String achDailyDays(int n) {
    return '在 $n 个不同的日子完成每日挑战';
  }

  @override
  String get achDailyFull => '同一天完成所有每日挑战';

  @override
  String achAvatars(int n) {
    return '收集 $n 个头像';
  }

  @override
  String achClaimed(int n) {
    return '领取 $n 个成就';
  }

  @override
  String get achSecretOwl => '夜猫子：在午夜到凌晨 5 点之间游戏';

  @override
  String get achSecretFlash => '闪电：在 5 秒内通过第 10 关及以后的关卡';

  @override
  String get achSecretLucky => '幸运儿：以尾数 777 的分数结束';

  @override
  String get achSecretPure => '纯粹头脑：不用提示、道具或复活完成每日挑战';

  @override
  String get achSecretComeback => '逆转：复活后完成一局';

  @override
  String get achSecretBirthday => '周年：开始游戏一年后再玩';

  @override
  String get tierBronze => '铜';

  @override
  String get tierSilver => '银';

  @override
  String get tierGold => '金';

  @override
  String get tierDiamond => '钻石';

  @override
  String get rewardAvatar => '专属头像';

  @override
  String rewardTitle(String title) {
    return '称号：$title';
  }

  @override
  String rewardItems(int n, String item) {
    return '$item ×$n';
  }

  @override
  String get rewardGot => '已领取奖励！';

  @override
  String titleMaster(String game) {
    return '$game大师';
  }

  @override
  String get titleExplorer => '探索者';

  @override
  String get titleMarathon => '马拉松选手';

  @override
  String get titleDailyHero => '每日英雄';

  @override
  String get titleSpeedster => '速度之星';

  @override
  String get titlePerfectionist => '完美主义者';

  @override
  String get titleUnstoppable => '势不可挡';

  @override
  String get titleCollector => '收藏家';

  @override
  String get titleLegend => '传奇';

  @override
  String get titleNightOwl => '夜猫子';

  @override
  String get titleLightning => '闪电';

  @override
  String get titleChoose => '称号';

  @override
  String get titleNone => '无称号';

  @override
  String get titlesEmpty => '通过成就解锁称号。';

  @override
  String get avatarChoose => '头像';

  @override
  String avatarOwnedCount(int n, int total) {
    return '$n/$total 个头像';
  }

  @override
  String get avatarByAchievement => '通过成就解锁';

  @override
  String get avatarUse => '使用';

  @override
  String get avatarInUse => '使用中';

  @override
  String get avatarFilterAll => '全部';

  @override
  String get avatarGroupAnimals => '动物';

  @override
  String get avatarGroupCharacters => '角色';

  @override
  String get avatarGroupObjects => '物品';

  @override
  String get avatarGroupFood => '食物';

  @override
  String get avatarGroupNature => '自然';

  @override
  String get avatarGroupSports => '运动';

  @override
  String get avatarGroupSymbols => '符号';

  @override
  String get avatarGroupDrawings => '图案';

  @override
  String get shopAvatars => '头像';

  @override
  String shopAvatarsDesc(int n) {
    return '$n 个头像：动物、角色、图案等';
  }

  @override
  String shopAdLimit(int n) {
    return '奖励广告：今天还剩 $n 次';
  }

  @override
  String get shopAdLimitReached => '今天的奖励广告已看完，明天再来！';

  @override
  String get backupIntro =>
      '你的进度保存在本设备上，如已开启，也会保存在 Google 自动备份中。为安全重装或换手机，请导出文件并保存到云端硬盘、邮箱或你喜欢的地方。';

  @override
  String get backupExport => '导出进度';

  @override
  String get backupExportSub => '包含成就、钻石、图标、纪录、关卡和设置的文件';

  @override
  String get backupImport => '导入进度';

  @override
  String get backupImportSub => '用文件中的进度替换本设备的进度';

  @override
  String get backupImportConfirmTitle => '导入进度？';

  @override
  String get backupImportConfirm => '本设备当前的进度将被文件中的进度替换。如果改变主意，可以在此页面撤销。';

  @override
  String get backupImportAction => '导入';

  @override
  String get backupUndo => '撤销上次导入';

  @override
  String get backupUndoSub => '恢复到导入前的进度';

  @override
  String get backupExported => '文件已保存';

  @override
  String get backupImported => '进度已恢复';

  @override
  String get backupUndone => '已撤销导入';

  @override
  String get backupInvalid => '文件无效或已损坏';

  @override
  String get backupNewer => '此文件来自更新版本的应用。请更新应用后重试。';

  @override
  String get backupError => '无法访问文件';

  @override
  String get backupCopyTitle => '你的进度代码';

  @override
  String get backupCopyText => '复制此代码并保存在安全的地方（邮箱、备忘录、云端硬盘）。';

  @override
  String get backupCopy => '复制';

  @override
  String get backupCopied => '已复制';

  @override
  String get backupPasteTitle => '粘贴进度代码';

  @override
  String get backupOnlineNote => '会停用旧设备的手机间转移将随在线账号推出。在此之前，文件可用于恢复你自己的进度。';

  @override
  String get itemUpgrade => '升级';

  @override
  String get itemUpgradeDesc => '选择一个块：它升一级。';

  @override
  String get itemLine => '闪电';

  @override
  String get itemLineDesc => '选择一个格子：清除它所在的行和列。';

  @override
  String get itemReshuffle => '洗牌';

  @override
  String get itemReshuffleDesc => '随机打乱棋盘上的块。';

  @override
  String aimPrompt(String item) {
    return '点击使用位置：$item';
  }

  @override
  String get aimConfirm => '使用';

  @override
  String get aimNothingHere => '这里没有可击中的。请点别处。';

  @override
  String dailyGoalTile(String target, int moves) {
    return '目标：$moves步内合成$target';
  }

  @override
  String dailyGoalLines(int target, int moves) {
    return '目标：$moves块内消除$target行';
  }

  @override
  String dailyGoalStatus(String now, String target, int left) {
    return '$now / $target · 剩余$left步';
  }

  @override
  String get dailyGoalDone => '目标达成！';

  @override
  String get dailyGoalMissed => '未达成目标';

  @override
  String dailyGoalScoreDone(int left) {
    return '目标1000分＋剩余$left步奖励';
  }

  @override
  String dailyGoalScoreMissed(int percent) {
    return '完成了目标的$percent%';
  }

  @override
  String get dailyGoalNoItems => '每日挑战不能用道具或复活：人人条件相同。';

  @override
  String get dailyGiveUpConfirm => '重新开始会结束本次尝试，并作为今天的成绩。之后的都是练习。';

  @override
  String get somaHintOver => '有总和超过目标（红色）。请先改正再使用提示。';

  @override
  String get somaHintRevealed => '提示修正了一个格子（蓝框），它会被锁定。';

  @override
  String get sobeRuleIma => '磁铁';

  @override
  String get sobeRuleDobroDesc => '两个相邻的相同方块合并并翻倍：2+2=4';

  @override
  String get sobeRuleTrioDesc => '只有三个或更多相连的相同方块才会合并：3,3,3 → 9';

  @override
  String get sobeRuleImaDesc => '和翻倍一样，但有时会出现磁铁：它变成所碰到方块的数字，并吸来同一行和同一列的相同方块';

  @override
  String get calendarTooltip => '日历与挑战';

  @override
  String get calendarTitle => '日历';

  @override
  String get calendarTabPresence => '签到';

  @override
  String get calendarTabChallenges => '挑战';

  @override
  String get checkInButton => '今日签到';

  @override
  String get checkInDone => '今日已签到 ✓';

  @override
  String checkInPrize(int diamonds, int xp) {
    return '每天：$diamonds 💎 和 $xp XP';
  }

  @override
  String get claimChecking => '正在确认日期…';

  @override
  String get claimOffline => '没有网络。请联网以确认日期并领取奖励。';

  @override
  String get claimWrongDate => '设备日期与网络日期不一致。请开启自动日期和时间。';

  @override
  String presenceStreak(int n) {
    return '连续：$n天';
  }

  @override
  String newDayAt(String time) {
    return '新的一天从 $time 开始（所有人相同）';
  }

  @override
  String get weekTitle => '本周';

  @override
  String get weekChestHint => '7天（周一至周日）都签到即可打开本周宝箱。';

  @override
  String get monthChestHint => '当月每天都签到即可打开大宝箱。';

  @override
  String get chestReady => '宝箱已就绪！点击打开';

  @override
  String get chestOpened => '宝箱已打开 ✓';

  @override
  String get chestMissed => '漏签了一天：这次的宝箱无法打开。';

  @override
  String get prizeTitle => '你获得了';

  @override
  String prizeDiamonds(int n) {
    return '+$n 💎';
  }

  @override
  String prizeItem(int n, String item) {
    return '$item ×$n';
  }

  @override
  String xpGained(int n) {
    return '+$n XP';
  }

  @override
  String get challengesDaily => '今日挑战';

  @override
  String get challengesMonthly => '本月挑战';

  @override
  String get challengesDailyNote => '所有人相同，每个都奖励道具。';

  @override
  String dailyTrioBonus(int diamonds) {
    return '完成全部 3 个：+$diamonds 💎';
  }

  @override
  String monthlyAllBonus(int diamonds) {
    return '完成全部 4 个：+$diamonds 💎 和道具';
  }

  @override
  String get claimButton => '领取';

  @override
  String chStages(int n) {
    return '通关 $n 个路线关卡';
  }

  @override
  String chStagesIn(int n, String game) {
    return '在$game中通关 $n 关';
  }

  @override
  String chStars3(int n) {
    return '以 3 星通关 $n 关';
  }

  @override
  String chPure(int n) {
    return '不用提示和道具通关 $n 关';
  }

  @override
  String chDailies(int n) {
    return '完成 $n 个游戏的每日挑战';
  }

  @override
  String chEndless(int n, String mode) {
    return '完成 $n 局$mode模式';
  }

  @override
  String chScore(int n) {
    return '玩 $n 局计分游戏';
  }

  @override
  String chGames(int n) {
    return '玩 $n 个不同的游戏';
  }

  @override
  String chXp(int n) {
    return '通过游戏获得 $n XP';
  }

  @override
  String chTrios(int n) {
    return '在 $n 天内完成全部 3 个今日挑战';
  }

  @override
  String chAchievements(int n) {
    return '领取 $n 个成就';
  }

  @override
  String chLogins(int n) {
    return '签到 $n 天';
  }

  @override
  String levelLabel(int n) {
    return '等级 $n';
  }

  @override
  String xpProgress(String a, String b) {
    return '$a / $b XP';
  }

  @override
  String get levelMax => '最高等级';

  @override
  String levelUp(int n) {
    return '升到 $n 级！';
  }

  @override
  String rankUp(String name, int diamonds) {
    return '新军衔：$name（+$diamonds 💎）';
  }

  @override
  String get ranksTitle => '军衔';

  @override
  String nextRankAt(String name, int n) {
    return '下一个：$n 级 $name';
  }

  @override
  String rankPrize(int n) {
    return '奖励：$n 💎';
  }

  @override
  String get xpHowTitle => '如何获得 XP';

  @override
  String get xpHowStages => '新关卡：10 至 40 XP（越难越多，每多一星 +15%）';

  @override
  String get xpHowDaily => '每个游戏的每日挑战：40 XP（不用帮助 +10）';

  @override
  String get xpHowPlays => 'IQ挑战和计分游戏：按分数 5 至 50 XP';

  @override
  String get xpHowAchievements => '成就：40 至 600 XP';

  @override
  String get xpHowCalendar => '签到、宝箱和挑战：10 至 500 XP';

  @override
  String dailyDoubleAd(int n) {
    return '看广告翻倍（+$n 💎）';
  }

  @override
  String get dailyDoubled => '奖励已翻倍 ✓';
}
