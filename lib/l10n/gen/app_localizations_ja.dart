// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Japanese (`ja`).
class AppLocalizationsJa extends AppLocalizations {
  AppLocalizationsJa([String locale = 'ja']) : super(locale);

  @override
  String get appTitle => 'Massive IQ';

  @override
  String get navHome => 'ホーム';

  @override
  String get navGames => 'ゲーム';

  @override
  String get navRankings => 'ランキング';

  @override
  String get navProfile => 'プロフィール';

  @override
  String homeGreeting(String name) {
    return 'こんにちは、$nameさん';
  }

  @override
  String get homeWelcome => 'ようこそ';

  @override
  String get homeDailyTitle => 'デイリーチャレンジ';

  @override
  String get homeDailySubtitle => '今日は全員同じチャレンジ';

  @override
  String get homeAllGames => 'すべてのゲーム';

  @override
  String get comingSoon => '近日公開';

  @override
  String get play => 'プレイ';

  @override
  String get gameTramaName => 'トラマ';

  @override
  String get gameTramaTagline => '同じ色の点をつなぎ、盤面をすべて埋めよう';

  @override
  String get gameSaidaName => 'エグジット';

  @override
  String get gameSaidaTagline => '矢印の方向にブロックを滑らせて外に出そう';

  @override
  String get gamePinosName => 'ネジはずし';

  @override
  String get gamePinosTagline => 'ネジを外して板を落とそう';

  @override
  String get gamePilhaName => '麻雀スタック';

  @override
  String get gamePilhaTagline => 'ペア麻雀：層ごとに卓を片づけよう';

  @override
  String get gameSomaName => 'サム';

  @override
  String get gameSomaTagline => '合計がすべて合うようにマスを埋めよう';

  @override
  String get modeCampaign => 'キャンペーン';

  @override
  String get modeEndless => 'IQチャレンジ';

  @override
  String get modeDaily => 'デイリー';

  @override
  String modeCampaignDesc(int count) {
    return '1本道の$countステージ。進むほど難しくなる';
  }

  @override
  String get modeEndlessDesc => '解くほど難しくなる無限のパズル';

  @override
  String get modeDailyDesc => '毎日ひとつ、全員共通の超大型パズル';

  @override
  String get difficultyEasy => 'かんたん';

  @override
  String get difficultyMedium => 'ふつう';

  @override
  String get difficultyHard => 'むずかしい';

  @override
  String get difficultyExtreme => 'エクストリーム';

  @override
  String get difficultyCompetitive => '競技';

  @override
  String get levelSelectTitle => 'ステージ';

  @override
  String get levelLocked => 'ロック中';

  @override
  String get gameInDevelopment => 'このゲームは開発中です。次のステージで登場します。';

  @override
  String get rankingsTitle => 'ランキング';

  @override
  String get rankingsOfflineBanner =>
      'オンラインランキングはまだ利用できません。この端末でのベスト記録を表示しています。';

  @override
  String get rankingsEmpty => 'まだ記録がありません。プレイするとここにスコアが表示されます。';

  @override
  String get periodDaily => '今日';

  @override
  String get periodWeekly => '今週';

  @override
  String get periodMonthly => '今月';

  @override
  String get periodAllTime => '全期間';

  @override
  String get rankingsAllGames => 'すべてのゲーム';

  @override
  String movesCount(num count) {
    final intl.NumberFormat countNumberFormat = intl.NumberFormat.compact(
      locale: localeName,
    );
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString手',
    );
    return '$_temp0';
  }

  @override
  String pointsCount(int points) {
    return '$points点';
  }

  @override
  String get profileTitle => 'プロフィール';

  @override
  String get profilePlayerId => 'プレイヤーID';

  @override
  String get profileNicknameLocalNote => 'この端末で予約済みです。オンライン機能の開始時に世界全体で確認されます。';

  @override
  String get statGamesPlayed => 'プレイ回数';

  @override
  String get statLevelsCompleted => 'クリアしたステージ';

  @override
  String get statPlayTime => 'プレイ時間';

  @override
  String get statBestEndless => 'IQチャレンジの最高スコア';

  @override
  String get statDailyStreak => '連続デイリー';

  @override
  String get achievementsTitle => '実績';

  @override
  String get achievementsEmpty => '実績は最初のゲームと一緒に登場します。';

  @override
  String get settingsTitle => '設定';

  @override
  String get settingsLanguage => '言語';

  @override
  String get settingsLanguageSystem => '端末の言語';

  @override
  String get settingsTheme => 'テーマ';

  @override
  String get themeSystem => '自動';

  @override
  String get themeLight => 'ライト';

  @override
  String get themeDark => 'ダーク';

  @override
  String get settingsSound => 'サウンド';

  @override
  String get settingsHaptics => 'バイブレーション';

  @override
  String get settingsBackup => 'バックアップと引き継ぎ';

  @override
  String get settingsBackupSoon => '進行状況のエクスポートとインポート';

  @override
  String get settingsPrivacy => 'プライバシー';

  @override
  String get settingsPrivacyText => 'メールアドレス、電話番号、氏名は収集しません。進行状況はこの端末に保存されます。';

  @override
  String get settingsAbout => 'このアプリについて';

  @override
  String settingsVersion(String version) {
    return 'バージョン $version';
  }

  @override
  String get nicknameTitle => 'ニックネームを決めよう';

  @override
  String get nicknameSubtitle => 'ほかのプレイヤーに表示される名前です。メールもパスワードも不要です。';

  @override
  String get nicknameHint => 'ニックネーム';

  @override
  String get nicknameRules => '3〜16文字の文字・数字・_・.';

  @override
  String get nicknameConfirm => 'プレイを始める';

  @override
  String get nicknameAvailable => '使用できます';

  @override
  String get nicknameErrorTooShort => '短すぎます';

  @override
  String get nicknameErrorTooLong => '長すぎます';

  @override
  String get nicknameErrorInvalidChars => '文字・数字・_・. のみ使えます';

  @override
  String get nicknameErrorMixedScripts => '1つの名前で文字体系を混ぜないでください';

  @override
  String get nicknameErrorReserved => 'この名前は予約されています';

  @override
  String get nicknameErrorOffensive => 'この名前は使用できません';

  @override
  String get nicknameErrorTaken => 'すでに使われています';

  @override
  String get nicknameChange => 'ニックネームを変更';

  @override
  String get cancel => 'キャンセル';

  @override
  String get save => '保存';

  @override
  String durationMinutes(int minutes) {
    return '$minutes分';
  }

  @override
  String get tramaMoves => '手数';

  @override
  String get tramaFilled => '埋めた割合';

  @override
  String get tramaPairs => 'ペア';

  @override
  String get tramaTime => '時間';

  @override
  String get undo => '元に戻す';

  @override
  String get restart => 'やり直す';

  @override
  String get levelComplete => 'ステージクリア！';

  @override
  String get nextLevel => '次のステージ';

  @override
  String get back => '戻る';

  @override
  String get scoreLabel => 'スコア';

  @override
  String levelTitle(int level) {
    return 'ステージ $level';
  }

  @override
  String get endlessRunOver => '時間切れ！';

  @override
  String endlessSolved(num count) {
    final intl.NumberFormat countNumberFormat = intl.NumberFormat.compact(
      locale: localeName,
    );
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString問クリア',
    );
    return '$_temp0';
  }

  @override
  String get comboLabel => 'コンボ';

  @override
  String get dailyPracticeNote => '今日のチャレンジはプレイ済みです。このラウンドは練習で、結果は変わりません。';

  @override
  String get copyResult => '結果をコピー';

  @override
  String get copied => 'コピーしました';

  @override
  String dailyShareText(
    String game,
    String difficulty,
    int score,
    int moves,
    String time,
  ) {
    return '$game デイリー・$difficulty：$score点、$moves手、$time';
  }

  @override
  String get playAgain => 'もう一度';

  @override
  String seedLabel(String seed) {
    return 'シード $seed';
  }

  @override
  String get tramaHowTo => '同じ色の点をペアでつなごう。線は交差できず、すべてのマスを埋める必要があります。';

  @override
  String starsLabel(int count) {
    return '3つ中$countつの星';
  }

  @override
  String get outOfLives => 'ライフがなくなりました';

  @override
  String get tryAgain => 'もう一度';

  @override
  String get livesLabel => 'ライフ';

  @override
  String get saidaHowTo =>
      'ブロックをタップすると矢印の方向に滑ります。端までの道が空いているときだけ出ていきます。青いブロックは下にもう1つあり、紫はブロックが出るたびに回ります。';

  @override
  String get saidaBlocksLeft => 'ブロック';

  @override
  String get mistakesLabel => 'ミス';

  @override
  String continueStage(int stage) {
    return '続ける・ステージ $stage';
  }

  @override
  String trailProgress(int done, int total) {
    return '$totalステージ中$doneクリア';
  }

  @override
  String get allLevels => 'すべてのステージ';

  @override
  String get pinosHowTo =>
      'ネジをタップして外します。板の下のネジは待つ必要があります。ネジがなくなると板が落ちます。箱に同じ色のネジが3本そろうと消えます。箱がいっぱいになると負けです。';

  @override
  String get pinosPinsLeft => 'ネジ';

  @override
  String get pinosTrayFull => '箱がいっぱい！';

  @override
  String get pilhaHowTo =>
      '同じ記号の空いている牌を2つタップすると消えます。上に何もなく、左右どちらかが空いている牌が空いている牌です。薄い牌はまだ取れません。';

  @override
  String get pilhaTilesLeft => '牌';

  @override
  String get pilhaStuck => '空いているペアがありません！';

  @override
  String get somaHowTo =>
      'マスをタップして塗ろう。各行・各列で、塗った数の合計が端の数と同じになればOK。すべての合計が合えば、どの組み合わせでもクリアです。';

  @override
  String get somaLines => '合計';

  @override
  String get gameQuadraName => 'クアドラ';

  @override
  String get gameQuadraTagline => '行・列・ブロックに各記号を1つずつ';

  @override
  String get gameFundeName => 'フューズ';

  @override
  String get gameFundeTagline => '4つのルールで数字をスライドして合体';

  @override
  String get gameEncaixeName => 'はめこみ';

  @override
  String get gameEncaixeTagline => 'ピースをはめて行と列をそろえよう';

  @override
  String get fundeRuleDobro => 'ダブル';

  @override
  String get fundeRuleTrio => 'トリオ';

  @override
  String get fundeRuleFibo => 'フィボ';

  @override
  String get fundeRuleMuralha => 'ウォール';

  @override
  String get fundeRuleDobroDesc => '同じ数字2つで2倍に：1+1=2、2+2=4…';

  @override
  String get fundeRuleTrioDesc => '同じ数字が3つ並ぶと合体：1,1,1 → 3、3,3,3 → 9';

  @override
  String get fundeRuleFiboDesc => '数列 1, 1, 2, 3, 5, 8… で隣り合う数が合体';

  @override
  String get fundeRuleMuralhaDesc => 'ダブルと同じだが、動かない石が道をふさぐ';

  @override
  String get fundeHowTo =>
      'スワイプで全タイルを動かします。選んだルールに合うタイルが合体して得点に。毎手新しいタイルが出現し、動かせなくなったら終了です。';

  @override
  String get fundeBestTile => '最大タイル';

  @override
  String get encaixeHowTo =>
      'ピースをグリッドにドラッグ。そろった行と列は消えて得点に。同時に複数消すと大きな得点。ピースをタップで回転（回転を1回使用。2列同時に消すと1回回復）。どのピースも置けなくなったら終了。';

  @override
  String get encaixeLines => 'ライン';

  @override
  String get encaixeTurns => '回転';

  @override
  String get quadraHowTo =>
      '空きマスをタップして記号を選びます。各行・列・ブロックに各記号は1つだけ。連続正解でコンボが上がり、ミスするとポイントが減りコンボがリセット。メモで候補を記録できます。';

  @override
  String get quadraNotes => 'メモ';

  @override
  String get quadraErase => 'メモ消去';

  @override
  String get sizeMassive => '超大型';

  @override
  String get boardSizeLabel => '盤面サイズ';

  @override
  String get ruleLabel => 'ルール';

  @override
  String get bestLabel => 'ベスト';

  @override
  String get newRecord => '新記録！';

  @override
  String get gameOverTitle => 'ゲーム終了';

  @override
  String get boardCleared => 'グリッド完成！';

  @override
  String get newGame => '新しいゲーム';

  @override
  String get newGameConfirm => '新しいゲームを始めますか？このゲームは保存されません。';

  @override
  String get generatingBoard => '盤面を作成中…';

  @override
  String get howToPlay => '遊び方';

  @override
  String get scoreModeTitle => 'フリープレイ';

  @override
  String get scoreModeDesc => 'ステージなし：詰むまで遊んでベストを更新。サイズごとに記録があります。';

  @override
  String get adTestTitle => 'テスト広告';

  @override
  String get adTestBody => 'アプリ公開後はここに本物の広告が表示されます。';

  @override
  String get adCollect => '受け取る';

  @override
  String get storeTestTitle => 'テスト購入';

  @override
  String storeTestBody(int count) {
    return 'ストアはまだ接続されていません。課金はされず、テスト用ダイヤを$count個受け取ります。';
  }

  @override
  String get storeTestConfirm => '受け取る';

  @override
  String get storeTestBanner => 'ストアと広告はテストモードです。課金はされません。本番の支払いはストア公開時に始まります。';

  @override
  String get itemNoEffect => 'このアイテムは今は使えません';

  @override
  String get gameSettings => 'ゲーム設定';

  @override
  String get itemReveal => 'ヒント';

  @override
  String get itemRevealDesc => '選んだマスに正解を入れます。';

  @override
  String get itemUndo => '元に戻す';

  @override
  String get itemUndoDesc => '最後の一手を戻します。';

  @override
  String get itemHammer => 'ハンマー';

  @override
  String get itemHammerDesc => '壊すタイルを1つ選びます。';

  @override
  String get itemShuffle => '手札交換';

  @override
  String get itemShuffleDesc => '手持ちの3つのピースを入れ替えます。';

  @override
  String get itemBomb => 'ボム';

  @override
  String get itemBombDesc => '爆発させる場所を選びます。周りをまとめて消します。';

  @override
  String get shopTitle => 'ショップ';

  @override
  String get shopDiamonds => 'ダイヤ';

  @override
  String get shopItems => 'スペシャルアイテム';

  @override
  String shopWatchAd(int count) {
    return '広告を見る：ダイヤ+$count';
  }

  @override
  String diamondsCount(int count) {
    return 'ダイヤ$count個';
  }

  @override
  String get getWithAd => '広告で手に入れる';

  @override
  String buyForDiamonds(int cost, int have) {
    return 'ダイヤを$cost個使う（所持$have）';
  }

  @override
  String get reviveQuestion => 'ここから続けますか？';

  @override
  String get reviveWithAd => '広告を見て続ける';

  @override
  String get reviveNo => '終了する';

  @override
  String get sessionResumed => '中断したところから再開しました';

  @override
  String get gotIt => 'わかった、遊ぼう！';

  @override
  String dailyReward(int n) {
    return '今日の賞品：+$n 💎';
  }

  @override
  String dailyStreak(int days) {
    return '$days日連続！明日はもっともらえます。';
  }

  @override
  String dailyRewardHint(int n) {
    return 'クリアで $n 💎';
  }

  @override
  String get dailyRewardDone => '今日の賞品は受け取り済み ✓';

  @override
  String get gameDesmontaName => 'バラシ';

  @override
  String get gameDesmontaTagline => '矢印の方向に小さなキューブを抜いて、ブロックを消そう';

  @override
  String get desmontaHowTo =>
      '指でなぞってブロックを回します。キューブをタップ：前に何もなければ矢印の方向に抜けます。手数と時間に注意。';

  @override
  String get desmontaLeft => 'キューブ';

  @override
  String get movesLeftLabel => '手数';

  @override
  String get outOfTime => '時間切れ';

  @override
  String get outOfMoves => '手数切れ';

  @override
  String get invertRotation => '回転を反転';

  @override
  String get resetView => '最初の向きに戻す';

  @override
  String get itemPick => 'ピンセット';

  @override
  String get itemPickDesc => 'ふさがれていても、タップしたピースを取り除きます。';

  @override
  String get itemMix => 'シャッフル';

  @override
  String get itemMixDesc => '残りのピースの矢印を変えます（必ず解けます）。';

  @override
  String get pickPrompt => '取り除くピースをタップ';

  @override
  String get appSubtitle => '頭の挑戦';

  @override
  String get hintButton => 'ヒント';

  @override
  String get hintFree => '無料';

  @override
  String get hintAdShort => '広告';

  @override
  String get hintTitle => 'ヒントを使いますか？';

  @override
  String get hintDesc => 'ヒントは正しい一手を示すか、間違いを示します。ヒント1回ごとに星が1つ減ります。';

  @override
  String get hintDailyNote => 'デイリー：1回目は無料、2回目は広告で。';

  @override
  String get hintWatchAd => '広告を見てヒントを使う';

  @override
  String get hintFreeUsed => 'デイリーの無料ヒント';

  @override
  String hintWrongMarked(int count) {
    return '赤い$countマスが間違いです';
  }

  @override
  String get hintAllRight => '今のところ間違いなし。手が次の一手を示します。';

  @override
  String hintsUsedNote(int count) {
    return '使ったヒント：$count（−$count ⭐）';
  }

  @override
  String get zoomReset => '元の大きさ';

  @override
  String get gameSobeName => 'のぼれ';

  @override
  String get gameSobeTagline => 'ブロックを上へ飛ばして同じ数をくっつけよう';

  @override
  String get sobeHowTo =>
      '列をタップして次のブロックを飛ばします。その列の一番下のブロックに当たるまで上がります。上や横で同じ数のブロックがくっつくと合体して2倍になり、連鎖もします。次のブロックがどの列にも入らなくなると終わりです。';

  @override
  String get modeDailyHardDesc => '1日1回の難しいチャレンジ、全員共通';

  @override
  String get rankingsTabDemo => 'デモ';

  @override
  String get rankingsTabMine => '自分の記録';

  @override
  String get rankingsDemoBanner =>
      'デモランキング：練習用の架空のプレイヤーです。本当の記録は別に保存され、本物のランキングはオンライン対応で登場します。';

  @override
  String get rankingsDailyBoard => '今日のチャレンジ';

  @override
  String get rankingsRecordsBoard => '記録';

  @override
  String get rankingsByTime => 'ベストタイム';

  @override
  String get rankingsByScore => 'ハイスコア';

  @override
  String get rankingsEndlessNote => 'IQチャレンジのベスト';

  @override
  String get rankingsYou => 'あなた';

  @override
  String rankingsPosition(int rank, int total) {
    return 'あなたの順位：$total人中$rank位';
  }

  @override
  String get rankingsNotPlayed => 'まだこのランキングに入っていません。プレイして参加しよう！';

  @override
  String goalNext(String name, String value) {
    return '次の目標：$name（$value）を超える';
  }

  @override
  String get goalTop => 'デモランキングで1位です！';

  @override
  String goalEnter(String value) {
    return '目標：ランキング入り（$value）';
  }

  @override
  String yourRecord(String value) {
    return '自己ベスト：$value';
  }

  @override
  String yourBestTime(String value) {
    return 'ベストタイム：$value';
  }

  @override
  String demoRankShort(int rank) {
    return 'デモランキング$rank位';
  }

  @override
  String get competeTitle => '競争';

  @override
  String bonusRecord(int n) {
    return '自己ベスト更新：+$n 💎';
  }

  @override
  String bonusMilestone(int n, int stage) {
    return 'ステージ$stage到達：+$n 💎';
  }

  @override
  String achUnlocked(String name) {
    return '実績：$name';
  }

  @override
  String get achClaimInProfile => 'プロフィール › 実績 で賞品を受け取ろう';

  @override
  String get achClaim => '受け取る';

  @override
  String achClaimAll(int n) {
    return 'すべて受け取る（$n）';
  }

  @override
  String achSummary(int done, int total) {
    return '$total個中$done個達成';
  }

  @override
  String achToClaim(int n) {
    return '受け取り待ち $n';
  }

  @override
  String get achGeneral => '全般';

  @override
  String get achSecretName => 'シークレット実績';

  @override
  String get achSecretHint => 'プレイを続けて見つけよう';

  @override
  String get achFirst => '初めてのゲームをクリア';

  @override
  String achPlays(int n) {
    return '$n回クリア';
  }

  @override
  String achScore(String points) {
    return '1回で$points点を取る';
  }

  @override
  String achScoreEndless(String points) {
    return 'IQチャレンジで$points点を取る';
  }

  @override
  String achDailyTime(String time) {
    return 'デイリーを$time以内にクリア';
  }

  @override
  String achStreak(int n) {
    return '負けずに$nステージ連続クリア';
  }

  @override
  String achDaily(int n) {
    return 'デイリーを$n回クリア';
  }

  @override
  String achStages(int n) {
    return '$nステージをクリア';
  }

  @override
  String achStagesAll(int n) {
    return '全$nステージをクリア';
  }

  @override
  String achPerfect(int n) {
    return 'ヒントなしで$nステージ星3つ';
  }

  @override
  String achTotalPlays(int n) {
    return '合計$n回クリア';
  }

  @override
  String achExplorer(int n) {
    return '全$nゲームをプレイ';
  }

  @override
  String achDailyDays(int n) {
    return '$n日間デイリーに挑戦';
  }

  @override
  String get achDailyFull => '同じ日に全デイリーをクリア';

  @override
  String achAvatars(int n) {
    return 'アイコンを$n個集める';
  }

  @override
  String achClaimed(int n) {
    return '実績を$n個受け取る';
  }

  @override
  String get achSecretOwl => '夜ふかし：深夜0時〜5時にプレイ';

  @override
  String get achSecretFlash => '稲妻：ステージ10以降を5秒未満でクリア';

  @override
  String get achSecretLucky => 'ラッキー：下3桁777のスコアで終える';

  @override
  String get achSecretPure => '純粋な頭脳：ヒント・アイテム・復活なしでデイリーをクリア';

  @override
  String get achSecretComeback => '逆転：コンティニュー後にクリア';

  @override
  String get achSecretBirthday => '1周年：始めてから1年後にプレイ';

  @override
  String get tierBronze => 'ブロンズ';

  @override
  String get tierSilver => 'シルバー';

  @override
  String get tierGold => 'ゴールド';

  @override
  String get tierDiamond => 'ダイヤ';

  @override
  String get rewardAvatar => '限定アイコン';

  @override
  String rewardTitle(String title) {
    return '称号：$title';
  }

  @override
  String rewardItems(int n, String item) {
    return '$item ×$n';
  }

  @override
  String get rewardGot => '賞品を受け取りました！';

  @override
  String titleMaster(String game) {
    return '$gameマスター';
  }

  @override
  String get titleExplorer => '探検家';

  @override
  String get titleMarathon => 'マラソンランナー';

  @override
  String get titleDailyHero => 'デイリーヒーロー';

  @override
  String get titleSpeedster => 'スピードスター';

  @override
  String get titlePerfectionist => '完璧主義者';

  @override
  String get titleUnstoppable => '止まらない';

  @override
  String get titleCollector => 'コレクター';

  @override
  String get titleLegend => 'レジェンド';

  @override
  String get titleNightOwl => '夜ふかし';

  @override
  String get titleLightning => '稲妻';

  @override
  String get titleChoose => '称号';

  @override
  String get titleNone => '称号なし';

  @override
  String get titlesEmpty => '実績で称号を解放しよう。';

  @override
  String get avatarChoose => 'プロフィールアイコン';

  @override
  String avatarOwnedCount(int n, int total) {
    return '$total個中$n個';
  }

  @override
  String get avatarByAchievement => '実績で解放';

  @override
  String get avatarUse => '使う';

  @override
  String get avatarInUse => '使用中';

  @override
  String get avatarFilterAll => 'すべて';

  @override
  String get avatarGroupAnimals => '動物';

  @override
  String get avatarGroupCharacters => 'キャラクター';

  @override
  String get avatarGroupObjects => 'もの';

  @override
  String get avatarGroupFood => '食べ物';

  @override
  String get avatarGroupNature => '自然';

  @override
  String get avatarGroupSports => 'スポーツ';

  @override
  String get avatarGroupSymbols => 'シンボル';

  @override
  String get avatarGroupDrawings => 'イラスト';

  @override
  String get shopAvatars => 'プロフィールアイコン';

  @override
  String shopAvatarsDesc(int n) {
    return '$n種類：動物・キャラ・イラストなど';
  }

  @override
  String shopAdLimit(int n) {
    return '報酬つき広告：今日あと$n回';
  }

  @override
  String get shopAdLimitReached => '今日の報酬つき広告はすべて視聴しました。また明日！';

  @override
  String get backupIntro =>
      '進行状況はこの端末と、オンになっていればGoogleの自動バックアップに保存されます。再インストールや機種変更に備えて、ファイルをエクスポートしてドライブやメールなどに保管してください。';

  @override
  String get backupExport => '進行状況をエクスポート';

  @override
  String get backupExportSub => '実績・ダイヤ・アイコン・記録・ステージ・設定を含むファイル';

  @override
  String get backupImport => '進行状況をインポート';

  @override
  String get backupImportSub => 'この端末の進行状況をファイルの内容で置き換えます';

  @override
  String get backupImportConfirmTitle => '進行状況をインポートしますか？';

  @override
  String get backupImportConfirm =>
      'この端末の現在の進行状況はファイルの内容に置き換わります。気が変わったら、この画面で元に戻せます。';

  @override
  String get backupImportAction => 'インポート';

  @override
  String get backupUndo => '前回のインポートを取り消す';

  @override
  String get backupUndoSub => 'インポート前の進行状況に戻します';

  @override
  String get backupExported => 'ファイルを保存しました';

  @override
  String get backupImported => '進行状況を復元しました';

  @override
  String get backupUndone => 'インポートを取り消しました';

  @override
  String get backupInvalid => '無効または破損したファイルです';

  @override
  String get backupNewer => 'このファイルは新しいバージョンのアプリのものです。アプリを更新してもう一度お試しください。';

  @override
  String get backupError => 'ファイルにアクセスできませんでした';

  @override
  String get backupCopyTitle => '進行状況コード';

  @override
  String get backupCopyText => 'このコードをコピーして、メールやメモ、ドライブなど安全な場所に保管してください。';

  @override
  String get backupCopy => 'コピー';

  @override
  String get backupCopied => 'コピーしました';

  @override
  String get backupPasteTitle => '進行状況コードを貼り付け';

  @override
  String get backupOnlineNote =>
      '古い端末を無効にする機種間の引き継ぎは、オンラインアカウントと一緒に登場します。それまでは、ファイルで自分の進行状況を復元できます。';

  @override
  String get itemUpgrade => '進化';

  @override
  String get itemUpgradeDesc => 'タイルを選ぶと1段階上がります。';

  @override
  String get itemLine => 'いなずま';

  @override
  String get itemLineDesc => 'マスを選ぶと、その行と列を消します。';

  @override
  String get itemReshuffle => 'シャッフル';

  @override
  String get itemReshuffleDesc => '盤面のタイルをランダムに入れ替えます。';

  @override
  String aimPrompt(String item) {
    return '使う場所をタップ：$item';
  }

  @override
  String get aimConfirm => '使う';

  @override
  String get aimNothingHere => 'ここでは何も当たりません。別の場所をタップ。';

  @override
  String dailyGoalTile(String target, int moves) {
    return '目標：$moves手以内に$targetを作る';
  }

  @override
  String dailyGoalLines(int target, int moves) {
    return '目標：$moves個以内で$target列を消す';
  }

  @override
  String dailyGoalStatus(String now, String target, int left) {
    return '$now / $target・残り$left手';
  }

  @override
  String get dailyGoalDone => '目標達成！';

  @override
  String get dailyGoalMissed => '目標未達成';

  @override
  String dailyGoalScoreDone(int left) {
    return '目標で1000点＋残り$left手のボーナス';
  }

  @override
  String dailyGoalScoreMissed(int percent) {
    return '目標の$percent%まで到達';
  }

  @override
  String get dailyGoalNoItems => 'デイリーではアイテムと復活なし。全員同じ条件です。';

  @override
  String get dailyGiveUpConfirm => 'やり直すとこの挑戦は終了し、今日の結果になります。次からは練習です。';

  @override
  String get somaHintOver => '目標を超えた合計があります（赤）。ヒントの前に直してください。';

  @override
  String get somaHintRevealed => 'ヒントで1マス直しました（青い枠）。固定されます。';

  @override
  String get sobeRuleIma => 'マグネット';

  @override
  String get sobeRuleDobroDesc => '接した同じブロック2つが合体して2倍：2+2=4';

  @override
  String get sobeRuleTrioDesc => 'つながった同じブロックが3つ以上で合体：3,3,3 → 9';

  @override
  String get sobeRuleImaDesc =>
      'ダブルと同じだが、ときどきマグネットが来る。触れたブロックの数字になり、同じ行と列の同じ数字を引き寄せる';

  @override
  String get calendarTooltip => 'カレンダーとチャレンジ';

  @override
  String get calendarTitle => 'カレンダー';

  @override
  String get calendarTabPresence => '出席';

  @override
  String get calendarTabChallenges => 'チャレンジ';

  @override
  String get checkInButton => '今日の出席をする';

  @override
  String get checkInDone => '今日の出席を確認しました ✓';

  @override
  String checkInPrize(int diamonds, int xp) {
    return '毎日：$diamonds 💎 と $xp XP';
  }

  @override
  String get claimChecking => '日付を確認中…';

  @override
  String get claimOffline => 'インターネットに接続されていません。日付を確認して報酬を受け取るには接続してください。';

  @override
  String get claimWrongDate => '端末の日付がインターネットの日付と一致しません。日付と時刻の自動設定をオンにしてください。';

  @override
  String presenceStreak(int n) {
    return '連続：$n日';
  }

  @override
  String newDayAt(String time) {
    return '新しい日は $time から（全員共通）';
  }

  @override
  String get weekTitle => '今週';

  @override
  String get weekChestHint => '7日間（月〜日）すべて出席すると週の宝箱が開きます。';

  @override
  String get monthChestHint => '月のすべての日に出席すると大きな宝箱が開きます。';

  @override
  String get chestReady => '宝箱の準備完了！タップして開ける';

  @override
  String get chestOpened => '宝箱を開けました ✓';

  @override
  String get chestMissed => '1日欠けたため、今回の宝箱は開きません。';

  @override
  String get prizeTitle => '獲得しました';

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
  String get challengesDaily => '今日のチャレンジ';

  @override
  String get challengesMonthly => '今月のチャレンジ';

  @override
  String get challengesDailyNote => '全員共通。それぞれアイテムがもらえます。';

  @override
  String dailyTrioBonus(int diamonds) {
    return '3つすべて達成：+$diamonds 💎';
  }

  @override
  String monthlyAllBonus(int diamonds) {
    return '4つすべて達成：+$diamonds 💎 とアイテム';
  }

  @override
  String get claimButton => '受け取る';

  @override
  String chStages(int n) {
    return 'コースのステージを$n回クリア';
  }

  @override
  String chStagesIn(int n, String game) {
    return '$gameで$nステージクリア';
  }

  @override
  String chStars3(int n) {
    return '星3つで$nステージクリア';
  }

  @override
  String chPure(int n) {
    return 'ヒントもアイテムも使わず$nステージクリア';
  }

  @override
  String chDailies(int n) {
    return '$nつのゲームのデイリーチャレンジを達成';
  }

  @override
  String chEndless(int n, String mode) {
    return '$modeモードを$n回プレイ';
  }

  @override
  String chScore(int n) {
    return 'スコアゲームを$n回プレイ';
  }

  @override
  String chGames(int n) {
    return '$n種類のゲームをプレイ';
  }

  @override
  String chXp(int n) {
    return 'プレイで$n XP獲得';
  }

  @override
  String chTrios(int n) {
    return '今日のチャレンジ3つを$n日達成';
  }

  @override
  String chAchievements(int n) {
    return '実績を$n個受け取る';
  }

  @override
  String chLogins(int n) {
    return '$n日出席する';
  }

  @override
  String levelLabel(int n) {
    return 'レベル $n';
  }

  @override
  String xpProgress(String a, String b) {
    return '$a / $b XP';
  }

  @override
  String get levelMax => '最大レベル';

  @override
  String levelUp(int n) {
    return 'レベル$nに到達！';
  }

  @override
  String rankUp(String name, int diamonds) {
    return '新しいランク：$name（+$diamonds 💎）';
  }

  @override
  String get ranksTitle => 'ランク';

  @override
  String nextRankAt(String name, int n) {
    return '次：レベル$nで$name';
  }

  @override
  String rankPrize(int n) {
    return '報酬：$n 💎';
  }

  @override
  String get xpHowTitle => 'XPの獲得方法';

  @override
  String get xpHowStages => '新しいステージ：10〜40 XP（難しいほど多く、星1つごとに+15%）';

  @override
  String get xpHowDaily => '各ゲームのデイリーチャレンジ：40 XP（助けなしで+10）';

  @override
  String get xpHowPlays => 'IQチャレンジとスコアゲーム：スコアに応じて5〜50 XP';

  @override
  String get xpHowAchievements => '実績：40〜600 XP';

  @override
  String get xpHowCalendar => '出席、宝箱、チャレンジ：10〜500 XP';

  @override
  String dailyDoubleAd(int n) {
    return '広告を見て2倍（+$n 💎）';
  }

  @override
  String get dailyDoubled => '賞品が2倍になりました ✓';
}
