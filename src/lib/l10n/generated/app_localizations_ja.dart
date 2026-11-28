// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Japanese (`ja`).
class AppLocalizationsJa extends AppLocalizations {
  AppLocalizationsJa([String locale = 'ja']) : super(locale);

  @override
  String get appName => 'NihongoHub';

  @override
  String get copyrightNotice => '© 2026 TsukasaSakuraochi';

  @override
  String get loginSubtitle => '日本語の勉強を続けるにはログインしてください';

  @override
  String get serverSettingsSaved => 'サーバーの設定を保存しました';

  @override
  String get serverSettingsLoadFailed => 'サーバーの設定を読めませんでした。もう一度お試しください。';

  @override
  String get serverSettingsSaveFailed => 'サーバーの設定を保存できませんでした。もう一度お試しください。';

  @override
  String get serverRequired => '先にサーバーのアドレスを設定してください';

  @override
  String get loginTitle => 'ログイン';

  @override
  String get loginDescription => 'NihongoHub のアカウントで続けます';

  @override
  String get usernameLabel => 'ユーザー名';

  @override
  String get usernameHint => 'ユーザー名を入力してください';

  @override
  String get passwordLabel => 'パスワード';

  @override
  String get passwordHint => 'パスワードを入力してください';

  @override
  String get showPasswordTooltip => 'パスワードを表示';

  @override
  String get hidePasswordTooltip => 'パスワードを隠す';

  @override
  String get loginButton => 'ログイン';

  @override
  String get loginBlockedByServer => 'サーバーを設定するとログインできます';

  @override
  String get storedSessionTitle => '保存したログイン';

  @override
  String get storedSessionDescription =>
      '前回保存したトークンでログインできます。ユーザー名とパスワードを入力する必要はありません。';

  @override
  String get continueWithTokenAction => '続ける';

  @override
  String get sessionCheckFailedTitle => 'ログインを確認できませんでした';

  @override
  String get sessionCheckFailedHint =>
      'サーバーの問題かもしれません。もう一度試すか、ユーザー名とパスワードでログインしてください。';

  @override
  String get serverConfigured => 'サーバー設定済み';

  @override
  String get serverNotConfigured => 'サーバー未設定';

  @override
  String get serverSettingsHint => 'アドレス、ポート、接続方法を変更';

  @override
  String get serverSetupHint => '先に NihongoHub サーバーのアドレスを入力してください';

  @override
  String get settingsAction => '設定';

  @override
  String get goToSettingsAction => '設定へ';

  @override
  String get settingsTitle => '設定';

  @override
  String get serverSectionTitle => 'サーバー';

  @override
  String get serverSectionDescription =>
      'NihongoHub のサーバーのアドレスを設定します。保存するとログイン画面に戻ります。';

  @override
  String get serverHostLabel => 'サーバーのアドレス';

  @override
  String get serverHostHint => '例：192.168.1.10 または api.example.com';

  @override
  String get serverPortLabel => 'ポート';

  @override
  String get serverPortHint => '空欄の場合は標準ポート（443 / 80）を使います';

  @override
  String get httpsEnabledHint => '暗号化された接続を使う（おすすめ）';

  @override
  String get httpEnabledHint => '暗号化されていない HTTP 接続を使う';

  @override
  String get httpWarning => 'HTTP はデータを暗号化しません。ローカルやテストでの使用だけをおすすめします。';

  @override
  String get httpRiskConfirmTitle => 'HTTP 接続を使いますか？';

  @override
  String get httpRiskConfirmMessage =>
      'HTTP は通信を暗号化しません。同じネットワークのほかの人に、ユーザー名、パスワード、トークンが見られる可能性があります。ローカルやテストでの使用だけをおすすめします。';

  @override
  String get httpRiskContinueAction => 'HTTP を使う';

  @override
  String get finalAddressLabel => '最終的なアドレス';

  @override
  String get finalAddressEmpty => 'サーバーのアドレスを入力すると表示されます';

  @override
  String get saveButton => '保存';

  @override
  String get validationHostRequired => 'サーバーのアドレスを入力してください';

  @override
  String get validationHostInvalid => 'プロトコル、パス、空白を含めずにドメインか IP アドレスを入力してください';

  @override
  String get validationPortInvalid => 'ポートは 1〜65535 の整数で入力してください';

  @override
  String get validationUsernameRequired => 'ユーザー名を入力してください';

  @override
  String get validationPasswordRequired => 'パスワードを入力してください';

  @override
  String get authErrorNetwork => 'サーバーに接続できません。ネットワークとサーバーのアドレスを確認してください。';

  @override
  String get authErrorTimeout => '接続がタイムアウトしました。ネットワークとサーバーのアドレスを確認してください。';

  @override
  String get authErrorTls =>
      'HTTPS の証明書を確認できませんでした。ローカルのテスト環境なら HTTP を試してください。';

  @override
  String get authErrorInvalidCredentials => 'ユーザー名かパスワードが違うか、アカウントが無効です';

  @override
  String get authErrorUnauthorized => 'ログインの有効期限が切れました。もう一度ログインしてください。';

  @override
  String get authErrorBadRequest => 'リクエストに問題があります。入力を確認してください。';

  @override
  String get authErrorServer => 'サーバーを一時的に使えません。しばらくしてからもう一度お試しください。';

  @override
  String get authErrorEndpoint => 'サーバーが必要な API に対応していません。サーバーのアドレスを確認してください。';

  @override
  String get authErrorInvalidResponse =>
      'サーバーから読めないデータが返されました。サーバーのアドレスを確認してください。';

  @override
  String get authErrorStorage => 'ログイン情報を保存できませんでした。もう一度お試しください。';

  @override
  String get authErrorUnknown => '不明なエラーが起きました。しばらくしてからもう一度お試しください。';

  @override
  String get restoringSession => 'ログイン情報を読み込んでいます';

  @override
  String get accountUserIdLabel => 'ユーザー ID';

  @override
  String get accountUserTypeLabel => 'ユーザーの種類';

  @override
  String get accountTokenExpiresLabel => 'トークンの有効期限';

  @override
  String get userTypeAdmin => '管理者';

  @override
  String get userTypeUser => '一般ユーザー';

  @override
  String get userTypeUnknown => '不明';

  @override
  String get logoutButton => 'ログアウト';

  @override
  String get logoutConfirmTitle => 'ログアウト';

  @override
  String get logoutConfirmMessage => 'この端末に保存したログイン情報を消します。次回はもう一度ログインが必要です。';

  @override
  String get cancelAction => 'キャンセル';

  @override
  String get confirmAction => '決定';

  @override
  String get closeAction => '閉じる';

  @override
  String get notebooksTabLabel => '単語帳';

  @override
  String get practiceTabLabel => '練習';

  @override
  String get settingsTabLabel => '設定';

  @override
  String get batchSelectAction => 'まとめて選ぶ';

  @override
  String get defaultNotebookTitle => 'デフォルト単語帳';

  @override
  String get readOnlyLabel => '読み取り専用';

  @override
  String get notebooksPageTitle => '単語帳';

  @override
  String get newNotebookAction => '単語帳を作る';

  @override
  String get tagFilterTitle => 'タグで絞り込む';

  @override
  String get tagFilterEmptyHint => '単語帳を読み込むとタグが表示されます';

  @override
  String get allTagsLabel => 'すべて';

  @override
  String get tagsLabel => 'タグ';

  @override
  String get notebookNoteLabel => 'メモ';

  @override
  String get notebooksEmptyTitle => '単語帳がありません';

  @override
  String get notebooksEmptyDescription => 'サーバーから単語帳を読み込むと、ここに表示されます。';

  @override
  String get notebookWordsSectionTitle => '単語リスト';

  @override
  String get notebookWordsEmptyTitle => 'この単語帳にはまだ単語がありません';

  @override
  String get notebookWordsEmptyDescription =>
      '「単語を追加」をタップすると、単語を作ってこの単語帳に追加できます。';

  @override
  String get virtualNotebookReadOnlyHint =>
      'デフォルト単語帳は読み取り専用です。名前、メモ、タグの変更や削除はできません。単語リストはサーバーから取得します。単語は編集でき、ほかの通常の単語帳に追加できますが、デフォルト単語帳を追加先にはできません。';

  @override
  String notebooksSelectedCount(int count) {
    return '$count 件選択中';
  }

  @override
  String get selectAllAction => 'すべて選ぶ';

  @override
  String get exitSelectionAction => '選択をやめる';

  @override
  String get deleteAction => '削除';

  @override
  String get editAction => '編集';

  @override
  String get editNotebookAction => '単語帳を編集';

  @override
  String get moreActionsLabel => 'その他の操作';

  @override
  String get notebookFilterEmptyTitle => '条件に合う単語帳がありません';

  @override
  String get notebookFilterEmptyDescription => 'タグの絞り込みを解除してみてください。';

  @override
  String get clearFilterAction => '絞り込みを解除';

  @override
  String get notebookDeleteConfirmTitle => '単語帳を削除';

  @override
  String get notebookDeleteConfirmMessage => 'この単語帳を削除しますか？';

  @override
  String get notebookDeleted => '単語帳を削除しました';

  @override
  String get deleteSelectedNotebooksTitle => '単語帳をまとめて削除';

  @override
  String deleteSelectedNotebooksMessage(int count) {
    return '選んだ $count 個の単語帳を削除しますか？';
  }

  @override
  String get notebooksDeleted => '選んだ単語帳を削除しました';

  @override
  String get notebookCreateTitle => '単語帳を作る';

  @override
  String get notebookEditTitle => '単語帳を編集';

  @override
  String get notebookFieldsHint => '名前とメモを入力してください。';

  @override
  String get notebookNameLabel => '名前';

  @override
  String get notebookNameHint => '例：N5 の単語';

  @override
  String get notebookNoteHint => '任意：この単語帳についてのメモ';

  @override
  String get notebookNoTagsLabel => 'タグなし';

  @override
  String get validationNotebookNameRequired => '単語帳の名前を入力してください';

  @override
  String get batchDeleteFailedTitle => '削除できなかった項目があります';

  @override
  String batchDeleteFailedDescription(int count) {
    return '$count 件を削除できませんでした。しばらくしてからもう一度お試しください。';
  }

  @override
  String batchDeleteFailedItem(int id) {
    return 'ID $id：削除できませんでした';
  }

  @override
  String get batchDeleteFailedUnknownItem => '削除できなかった項目があります';

  @override
  String get retryAction => 'もう一度';

  @override
  String wordsSelectedCount(int count) {
    return '$count 個の単語を選択中';
  }

  @override
  String get newWordAction => '単語を作る';

  @override
  String get wordGlobalSearchLabel => 'すべての単語を検索';

  @override
  String get wordSearchHint => '漢字、かな、意味で検索';

  @override
  String get wordSearchPageTitle => '単語を検索';

  @override
  String get wordSearchAction => '検索';

  @override
  String get wordSearchInitialHint => 'キーワードを入力すると、すべての単語から検索します';

  @override
  String get clearSearchAction => '検索をやめる';

  @override
  String get wordGlobalEffectHint =>
      '単語はアプリ全体で共通です。単語を編集・削除すると、すべての単語帳に反映されます。ほかの単語帳に追加しても、今の単語帳からは消えません。';

  @override
  String wordPartialLoadWarning(int count) {
    return '一部の単語を読み込めませんでした（$count 件）';
  }

  @override
  String get wordSearchEmptyTitle => '見つかりませんでした';

  @override
  String get wordSearchEmptyDescription => '別のキーワードで試してください。';

  @override
  String get wordsEmptyTitle => '単語がありません';

  @override
  String get wordsEmptyDescription => '最初の単語を作ると、ここに表示されます。';

  @override
  String get wordNotInNotebook => '通常の単語帳には入っていません';

  @override
  String get deleteWordConfirmTitle => '単語を削除';

  @override
  String get deleteWordConfirmMessage => 'この単語をすべての単語帳から削除します。続けますか？';

  @override
  String get wordDeleted => '単語を削除しました';

  @override
  String get deleteSelectedWordsTitle => '単語をまとめて削除';

  @override
  String deleteSelectedWordsMessage(int count) {
    return '選んだ $count 個の単語をすべての単語帳から削除しますか？';
  }

  @override
  String get wordsDeleted => '選んだ単語を削除しました';

  @override
  String get batchWordActionsLabel => 'まとめて操作';

  @override
  String batchWordActionsTitle(int count) {
    return '$count 個の単語を選択中';
  }

  @override
  String get batchWordActionsHint => 'まとめて操作では 1 件ずつ実行し、成功と失敗の数を数えます。';

  @override
  String get removeSelectedWordsTitle => 'この単語帳から外す';

  @override
  String removeSelectedWordsMessage(int count) {
    return '選んだ $count 個の単語をこの単語帳から外します。単語そのものは削除されません。';
  }

  @override
  String get batchOperationInProgress => '処理中です。少々お待ちください…';

  @override
  String batchOperationTargetHint(int count) {
    return '選んだ $count 個の単語をこの単語帳に追加します';
  }

  @override
  String get batchOperationResultTitle => 'まとめて操作が終わりました';

  @override
  String batchOperationSummary(int success, int failed) {
    return '成功 $success 件、失敗 $failed 件';
  }

  @override
  String get batchOperationNoFailures => 'すべて成功しました。';

  @override
  String get batchOperationFailuresLabel => '失敗した項目';

  @override
  String batchOperationFailedItem(String word, int id) {
    return '$word（ID $id）';
  }

  @override
  String get batchOperationSeverityInfo => 'お知らせ';

  @override
  String get batchOperationSeverityWarning => '警告';

  @override
  String get batchOperationSeverityError => 'エラー';

  @override
  String get batchOperationSeverityCritical => '重大なエラー';

  @override
  String get wordCreateTitle => '単語を作る';

  @override
  String get wordEditTitle => '単語を編集';

  @override
  String get wordDetailTitle => '単語の詳細';

  @override
  String get wordNotebooksLabel => '入っている単語帳';

  @override
  String get wordKannjiLabel => '漢字';

  @override
  String get wordKanaLabel => 'かな';

  @override
  String get wordAccentLabel => 'アクセント';

  @override
  String get wordMeaningLabel => '意味';

  @override
  String get wordNoteLabel => 'メモ';

  @override
  String get wordKannjiHint => '例：食べる';

  @override
  String get wordKanaHint => '例：たべる';

  @override
  String get wordAccentHint => '数字（空欄でも可）';

  @override
  String get wordMeaningHint => '例：食事をする';

  @override
  String get wordNoteHint => '任意：空欄でも大丈夫です';

  @override
  String get validationKanaRequired => 'かなを入力してください';

  @override
  String get validationMeaningRequired => '意味を入力してください';

  @override
  String get validationAccentInvalid => 'アクセントは整数で入力してください';

  @override
  String get wordCreateGlobalHint => '新しい単語は通常の単語帳には自動で入りません。デフォルト単語帳に表示されます。';

  @override
  String get wordEditGlobalHint => '変更すると、すべての単語帳でのこの単語の表示が変わります。';

  @override
  String get addWordAction => '単語を追加';

  @override
  String get wordManagementHint =>
      '単語を長押しするか、右のメニューをタップすると操作できます。単語を編集すると、すべての単語帳に反映されます。';

  @override
  String get wordActionsSheetTitle => '単語の操作';

  @override
  String get editWordContentAction => '単語を編集';

  @override
  String get addToOtherNotebookAction => 'ほかの単語帳に追加';

  @override
  String get removeFromCurrentNotebookAction => 'この単語帳から外す';

  @override
  String get removeWordFromNotebookTitle => '単語を外す';

  @override
  String removeWordFromNotebookMessage(String notebook) {
    return 'この単語を「$notebook」から外します。単語そのものと、ほかの単語帳とのつながりは消えません。';
  }

  @override
  String get wordRemovedFromNotebook => 'この単語帳から外しました';

  @override
  String get addToNotebookSheetTitle => 'ほかの単語帳に追加';

  @override
  String get addToNotebookHint => '追加するだけです。今の単語帳からは消えません。';

  @override
  String get addToNotebookEmptyTitle => '追加できる単語帳がありません';

  @override
  String get addToNotebookEmptyDescription =>
      'この単語はすべての単語帳に入っているか、ほかの通常の単語帳がありません。';

  @override
  String get wordAssociationRejected =>
      '追加できませんでした。すでに追加先の単語帳に入っているか、単語帳を使えない可能性があります。';

  @override
  String wordAddedToNotebook(String notebook) {
    return '「$notebook」に追加しました';
  }

  @override
  String get wordAlreadyInNotebook => 'この単語はすでに追加先の単語帳にあります';

  @override
  String wordCreateAndAddHint(String notebook) {
    return '保存すると、この単語を作って「$notebook」に追加します。単語はアプリ全体で共通で、複数の単語帳に入れられます。';
  }

  @override
  String get wordCreatePendingAssociationHint =>
      '単語は作りましたが、まだ単語帳に入っていません。もう一度「保存」を押すと、追加し直します。';

  @override
  String get wordCreateLookupPendingHint =>
      '単語が作られた可能性があります。もう一度「保存」を押すと、単語を探して単語帳に追加し直します。';

  @override
  String wordAccentChip(int accent) {
    return 'アクセント $accent';
  }

  @override
  String get practicePageTitle => '練習';

  @override
  String get practiceIntroTitle => 'この端末で練習';

  @override
  String get practiceIntroDescription =>
      '問題、採点、進み具合はすべてこの端末で処理します。サーバーには送りません。';

  @override
  String get practiceScopeLabel => '練習する単語';

  @override
  String get practiceScopePlaceholder => '単語帳か単語を選ぶ';

  @override
  String get practiceScopeHint => '単語帳をまるごと選ぶことも、複数の単語帳から単語を選ぶこともできます';

  @override
  String practiceScopeWordCount(int count) {
    return '$count 個の単語を選択中';
  }

  @override
  String get practiceScopeTitle => '練習する単語を選ぶ';

  @override
  String get practiceScopeEmptyTitle => '選べる単語がありません';

  @override
  String get practiceScopeEmptyDescription => '先に単語帳に単語を追加してから、練習する単語を選んでください。';

  @override
  String get practiceScopeLoadFailed => '単語帳を読み込めませんでした';

  @override
  String get practiceScopeWordsLoadFailed => '単語を読み込めませんでした';

  @override
  String practiceScopeNotebookWords(int count) {
    return '$count 個の単語';
  }

  @override
  String get practiceScopeSelectNotebook => 'すべて選ぶ';

  @override
  String get practiceScopeDeselectNotebook => 'すべて外す';

  @override
  String get practiceScopeExpandTooltip => '単語を開く／閉じる';

  @override
  String practiceScopeSelectedCount(int count) {
    return '$count 個の単語を選択中';
  }

  @override
  String get practiceScopeApplyAction => '選んだ単語を使う';

  @override
  String get practiceScopeClearAction => '空にする';

  @override
  String get practiceScopeDefaultNotebookHint => 'すべての単語が入っています';

  @override
  String get practiceDirectionLabel => '練習の方向';

  @override
  String get practiceDirectionKanaKanji => 'かな ↔ 漢字';

  @override
  String get practiceDirectionMeaningKana => '意味 ↔ かな';

  @override
  String get practiceDirectionKanaKanjiHint =>
      '漢字を見てかなを書く、またはかなを見て漢字を書きます（入力問題）';

  @override
  String get practiceDirectionMeaningKanaHint =>
      'かなを見て意味を選ぶ、または意味を見てかなを選びます（選択問題）';

  @override
  String get practiceDirectionNeedsKanji => 'この方向には、漢字のある単語が少なくとも 1 つ必要です';

  @override
  String get practiceCountLabel => '問題数';

  @override
  String get practiceCountAll => 'すべて';

  @override
  String practiceCountAvailable(int count) {
    return '$count 個の単語を使えます';
  }

  @override
  String get practiceNoEligibleWords => '選んだ単語には、この方向で使える問題がありません';

  @override
  String get practiceExcludeNoKanjiTitle => '使えない単語があります';

  @override
  String practiceExcludeNoKanjiMessage(int count) {
    return '選んだ単語のうち $count 個には漢字がありません。「かな ↔ 漢字」の問題には使いません。';
  }

  @override
  String get practiceContinueAction => '練習を続ける';

  @override
  String get startPracticeAction => '練習を始める';

  @override
  String get practiceExitConfirmTitle => '練習をやめる';

  @override
  String get practiceExitConfirmMessage => '今の進み具合は保存されません。やめますか？';

  @override
  String practiceProgressLabel(int current, int total) {
    return '$current / $total 問目';
  }

  @override
  String get practicePromptKanjiToKana => 'かなとアクセントを書いてください';

  @override
  String get practicePromptKanaToKanji => '漢字を書いてください';

  @override
  String get practicePromptKanaToMeaning => '正しい意味を選んでください';

  @override
  String get practicePromptMeaningToKana => '正しいかなとアクセントを選んでください';

  @override
  String get practiceKanaLabel => 'かな';

  @override
  String get practiceAccentLabel => 'アクセント';

  @override
  String get practiceAccentHint => '空欄でも可';

  @override
  String get practiceAccentTapHint => 'タップしてアクセントを入力';

  @override
  String get practiceAccentKeyboardTitle => 'アクセントを入力';

  @override
  String get practiceAccentInputHint => '数字を入力（空欄でも可）';

  @override
  String get practiceAccentClearAction => '空にする';

  @override
  String get practiceKanjiLabel => '漢字';

  @override
  String get practiceInputModeKeyboard => 'キーボード';

  @override
  String get practiceInputModeHandwriting => '手書き';

  @override
  String get practiceKanaModeHiragana => 'あ';

  @override
  String get practiceKanaModeKatakana => 'ア';

  @override
  String get practiceSwitchKanaScriptTooltip => 'ひらがなとカタカナを切り替える';

  @override
  String get practiceLongVowelKey => 'ー';

  @override
  String get practiceHandwritingHint => '下の枠に書いてください';

  @override
  String get practiceHandwritingOverlayTitle => '手書き';

  @override
  String get practiceHandwritingCandidates => '認識した文字';

  @override
  String get practiceHandwritingNoCandidates => '文字を認識できませんでした。もう一度お試しください。';

  @override
  String get practiceHandwritingClear => '線を消す';

  @override
  String get practiceHandwritingRecognize => '認識する';

  @override
  String get practiceHandwritingModelDownload => '手書き認識モデルをダウンロード';

  @override
  String get practiceHandwritingModelDownloading => 'モデルをダウンロードしています…';

  @override
  String get practiceHandwritingModelHint =>
      '手書きを初めて使うときは、日本語の認識モデルをダウンロードする必要があります。';

  @override
  String get practiceHandwritingUnavailable => '今は手書きを使えません。キーボードで入力してください。';

  @override
  String get practiceHandwritingUseKeyboard => 'キーボードを使う';

  @override
  String get practiceSubmitAction => '答える';

  @override
  String get practiceConfirmAction => '決定';

  @override
  String get practiceNextAction => '次の問題';

  @override
  String get practiceCorrectLabel => '正解';

  @override
  String get practiceWrongLabel => '不正解';

  @override
  String get practiceYourAnswerLabel => 'あなたの答え';

  @override
  String get practiceCorrectAnswerLabel => '正しい答え';

  @override
  String get practiceResultTitle => '練習の結果';

  @override
  String get practiceResultTotal => '問題数';

  @override
  String get practiceResultCorrect => '正解';

  @override
  String get practiceResultWrong => '不正解';

  @override
  String get practiceResultAccuracy => '正解率';

  @override
  String get practiceAgainAction => 'もう一度練習する';

  @override
  String get practiceBackHomeAction => '練習のトップに戻る';

  @override
  String get practiceNoQuestions => '問題がありません';

  @override
  String get settingsAccountSectionTitle => 'アカウント';

  @override
  String get clearSavedCredentialsAction => '保存したユーザー名とパスワードを消す';

  @override
  String get clearSavedCredentialsConfirmTitle => '保存したユーザー名とパスワードを消す';

  @override
  String get clearSavedCredentialsConfirmMessage =>
      'ログイン画面でユーザー名とパスワードが自動で入らなくなります。';

  @override
  String get credentialsCleared => '保存したユーザー名とパスワードを消しました';

  @override
  String get credentialsClearFailed => '消せませんでした。もう一度お試しください。';

  @override
  String get changePasswordAction => 'パスワードを変える';

  @override
  String get passwordChangeRowHint => '変更後は新しいパスワードでログインしてください';

  @override
  String get clearSavedCredentialsHint => 'ログイン画面でユーザー名とパスワードが自動で入らなくなります';

  @override
  String get passwordChangePageTitle => 'パスワードを変える';

  @override
  String get passwordChangeInfo =>
      '変更後は新しいパスワードでログインしてください。パスワードの自動保存がオンの場合、保存したパスワードも新しくなります。';

  @override
  String get autoSavePasswordLabel => 'パスワードを自動保存';

  @override
  String get autoSavePasswordHint =>
      'この端末の安全な保存領域にだけ保存します。オフにすると、保存したパスワードを消します。';

  @override
  String get autoSavePasswordPreferenceFailed =>
      '自動保存の設定を保存できませんでした。もう一度お試しください。';

  @override
  String get newPasswordLabel => '新しいパスワード';

  @override
  String get newPasswordHint => '8 文字以上';

  @override
  String get confirmNewPasswordLabel => '新しいパスワード（確認）';

  @override
  String get confirmNewPasswordHint => 'もう一度新しいパスワードを入力';

  @override
  String get validationNewPasswordRequired => '新しいパスワードを入力してください';

  @override
  String get validationPasswordMinLength => 'パスワードは 8 文字以上にしてください';

  @override
  String get validationPasswordMismatch => '2 つのパスワードが違います';

  @override
  String get validationPasswordSameAsOld => '新しいパスワードは今のパスワードと違うものにしてください';

  @override
  String get passwordChangeRejected => '新しいパスワードが条件に合いません。確認してもう一度お試しください。';

  @override
  String get passwordChangedPleaseLogin => 'パスワードを変更しました。新しいパスワードでログインしてください。';

  @override
  String get serverProtocolLabel => '接続方法';

  @override
  String get serverProtocolHttps => 'HTTPS';

  @override
  String get serverProtocolHttp => 'HTTP';

  @override
  String get serverHostSummaryLabel => 'ホスト';

  @override
  String get serverPortSummaryLabel => 'ポート';

  @override
  String get serverProtocolSummaryLabel => '接続方法';

  @override
  String get serverSettingsPageTitle => 'サーバーの設定';

  @override
  String get serverSettingsPageDescription =>
      'NihongoHub のサーバーのアドレス、ポート、接続方法を設定します。';

  @override
  String get changeServerWarning =>
      'サーバーを変えると、保存したログイン状態（トークン）を消します。もう一度ログインが必要です。';

  @override
  String get serverChangedRelogin => 'サーバーを変更しました。ログイン状態を消したので、もう一度ログインしてください。';

  @override
  String get featureComingSoon => 'この機能は今後のバージョンで使えるようになります。';

  @override
  String get languageSectionTitle => '言語';

  @override
  String get changeLanguageAction => '言語を変える';

  @override
  String get languageCurrentHint => '今の表示言語';

  @override
  String get languageChinese => '简体中文';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageJapanese => '日本語';

  @override
  String get languageSwitchHint => '選ぶとすぐに切り替わります。';

  @override
  String get storageSectionTitle => 'ストレージ';

  @override
  String get storageSectionHint => 'ログファイルを見る・消す';

  @override
  String get storageSettingsTitle => 'ストレージ';

  @override
  String get storageLogsLabel => 'ログファイル';

  @override
  String storageTotalSummary(int count, String size) {
    return '$count 個のファイル、$size';
  }

  @override
  String get storageEmptyTitle => 'ログファイルがありません';

  @override
  String get storageEmptyDescription => 'API やアプリでエラーが起きると、ここにログが表示されます。';

  @override
  String get storageDeleteAllAction => 'すべて消す';

  @override
  String get storageDeleteFileConfirmTitle => 'ログファイルを消す';

  @override
  String get storageDeleteFileConfirmMessage => 'このログファイルを消しますか？';

  @override
  String get storageDeleteAllConfirmTitle => 'すべてのログを消す';

  @override
  String get storageDeleteAllConfirmMessage => 'この端末のログファイルをすべて消しますか？';

  @override
  String get storageDeleted => 'ログを消しました';

  @override
  String get storageDeleteFailed => 'ログを消せませんでした。もう一度お試しください。';

  @override
  String get storageScanFailed => 'ログファイルを調べられませんでした';

  @override
  String get storageRefreshAction => '更新';

  @override
  String get storageExportAction => 'ログを書き出す';

  @override
  String get storageExportAllAction => 'すべて書き出す';

  @override
  String get storageExported => 'ログを書き出しました';

  @override
  String get storageExportDismissed => '書き出しをやめました';

  @override
  String get storageExportFailed => 'ログを書き出せませんでした。もう一度お試しください。';

  @override
  String storageFileMeta(String size, String time) {
    return '$size · $time';
  }

  @override
  String get aboutSectionTitle => 'このアプリについて';

  @override
  String get aboutSectionSummary => 'バージョン、著作権、ライセンス、規約';

  @override
  String get aboutTitle => 'このアプリについて';

  @override
  String get aboutAppDescription => 'NihongoHub 日本語学習クライアント';

  @override
  String aboutVersionLabel(String version) {
    return 'バージョン $version';
  }

  @override
  String get aboutVersionTapHint => 'バージョンを7回続けてタップすると開発者モードになります';

  @override
  String aboutVersionTapProgress(int count) {
    return 'あと $count 回タップすると開発者モードになります';
  }

  @override
  String get aboutCopyrightLabel => '著作権';

  @override
  String get aboutLegalSectionTitle => '法務とライセンス';

  @override
  String get aboutOpenSourceLicenses => 'オープンソースライセンス';

  @override
  String get aboutOpenSourceLicensesHint => 'サードパーティのライセンスを見る';

  @override
  String get aboutUserAgreement => '利用規約';

  @override
  String get aboutPrivacyPolicy => 'プライバシー';

  @override
  String get aboutDeveloperMode => '開発者モード';

  @override
  String get aboutDeveloperModeEnabled => '開発者モードをオンにしました';

  @override
  String get aboutDeveloperModeDisabled => '開発者モードをオフにしました';

  @override
  String get aboutDisableDeveloperMode => '開発者モードをオフにする';

  @override
  String get aboutSelfTestAction => 'すべてをテスト';

  @override
  String get aboutSelfTestHint => 'API とローカル機能を自己テストし、書き出せるログを作ります';

  @override
  String get aboutDeveloperModeHint => '開発者向けの機能';

  @override
  String get legalUserAgreementTitle => '利用規約';

  @override
  String get legalPrivacyPolicyTitle => 'プライバシーについて';

  @override
  String get legalDocumentLoadFailed => '規約ファイルを読み込めませんでした';

  @override
  String get selfTestTitle => 'すべてをテスト';

  @override
  String get selfTestDescription =>
      'サーバー、ログイン、API、練習、手書きなどを順番に確認し、別のログファイルを作ります。';

  @override
  String get selfTestWarning =>
      'テストでは一時的な単語帳と単語を作り、あとで削除します。今ある単語や単語帳は変更しません。パスワード変更のテストは行いません。サーバー情報を含むログを共有の端末で書き出さないでください。';

  @override
  String get selfTestStartAction => 'テストを始める';

  @override
  String get selfTestRunning => 'テスト中…';

  @override
  String selfTestProgress(int count) {
    return '$count 件完了';
  }

  @override
  String get selfTestResultTitle => 'テスト結果';

  @override
  String selfTestSummary(int passed, int failed, int skipped) {
    return '成功 $passed、失敗 $failed、スキップ $skipped';
  }

  @override
  String get selfTestAllPassed => 'すべて成功しました';

  @override
  String get selfTestHasFailures => '失敗した項目があります';

  @override
  String get selfTestExportAction => 'ログを書き出す';

  @override
  String get selfTestExportHint => '書き出しに成功すると、一時ログは自動で削除されます。';

  @override
  String get selfTestExported => 'ログを書き出し、一時ファイルを削除しました';

  @override
  String get selfTestExportDismissed => '書き出しをやめました。ログは残っています';

  @override
  String get selfTestExportFailed => 'ログを書き出せませんでした。もう一度お試しください。';

  @override
  String get selfTestNoReport => 'ログはまだありません';

  @override
  String get selfTestCredentialsTitle => 'ログインが必要です';

  @override
  String get selfTestCredentialsMessage =>
      '今のトークンは使えません。ユーザー名とパスワードで続けてください。入力内容は今回のテストだけに使い、保存しません。';

  @override
  String get selfTestUsernameLabel => 'ユーザー名';

  @override
  String get selfTestUsernameHint => 'ユーザー名を入力してください';

  @override
  String get selfTestPasswordLabel => 'パスワード';

  @override
  String get selfTestPasswordHint => 'パスワードを入力してください';

  @override
  String get selfTestContinueAction => 'テストを続ける';

  @override
  String get selfTestCancelAction => 'キャンセル';

  @override
  String get selfTestCheckPassed => '成功';

  @override
  String get selfTestCheckFailed => '失敗';

  @override
  String get selfTestCheckSkipped => 'スキップ';

  @override
  String get selfTestAuthFailed => '有効なログイン状態を得られなかったため、API テストをスキップしました';

  @override
  String get selfTestStartFailed => 'テストを始められませんでした。しばらくしてからもう一度お試しください。';

  @override
  String get selfTestCredentialsInvalid => 'ユーザー名かパスワードが正しくありません';

  @override
  String get selfTestReportFileLabel => 'レポートファイル';

  @override
  String get selfTestRunAgainAction => 'もう一度テストする';

  @override
  String get aboutDeveloperModeRequired => '先に「このアプリについて」で開発者モードをオンにしてください';
}
