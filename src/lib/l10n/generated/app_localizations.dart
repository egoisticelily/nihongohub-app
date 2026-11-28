import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_ja.dart';
import 'app_localizations_zh.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('ja'),
    Locale('zh'),
  ];

  /// No description provided for @appName.
  ///
  /// In zh, this message translates to:
  /// **'NihongoHub'**
  String get appName;

  /// No description provided for @copyrightNotice.
  ///
  /// In zh, this message translates to:
  /// **'© 2026 TsukasaSakuraochi'**
  String get copyrightNotice;

  /// No description provided for @loginSubtitle.
  ///
  /// In zh, this message translates to:
  /// **'登录以继续你的日语学习'**
  String get loginSubtitle;

  /// No description provided for @serverSettingsSaved.
  ///
  /// In zh, this message translates to:
  /// **'服务器设置已保存'**
  String get serverSettingsSaved;

  /// No description provided for @serverSettingsLoadFailed.
  ///
  /// In zh, this message translates to:
  /// **'读取服务器设置失败，请重试'**
  String get serverSettingsLoadFailed;

  /// No description provided for @serverSettingsSaveFailed.
  ///
  /// In zh, this message translates to:
  /// **'保存服务器设置失败，请重试'**
  String get serverSettingsSaveFailed;

  /// No description provided for @serverRequired.
  ///
  /// In zh, this message translates to:
  /// **'请先配置服务器地址'**
  String get serverRequired;

  /// No description provided for @loginTitle.
  ///
  /// In zh, this message translates to:
  /// **'账号登录'**
  String get loginTitle;

  /// No description provided for @loginDescription.
  ///
  /// In zh, this message translates to:
  /// **'使用你的 NihongoHub 账号继续'**
  String get loginDescription;

  /// No description provided for @usernameLabel.
  ///
  /// In zh, this message translates to:
  /// **'用户名'**
  String get usernameLabel;

  /// No description provided for @usernameHint.
  ///
  /// In zh, this message translates to:
  /// **'请输入用户名'**
  String get usernameHint;

  /// No description provided for @passwordLabel.
  ///
  /// In zh, this message translates to:
  /// **'密码'**
  String get passwordLabel;

  /// No description provided for @passwordHint.
  ///
  /// In zh, this message translates to:
  /// **'请输入密码'**
  String get passwordHint;

  /// No description provided for @showPasswordTooltip.
  ///
  /// In zh, this message translates to:
  /// **'显示密码'**
  String get showPasswordTooltip;

  /// No description provided for @hidePasswordTooltip.
  ///
  /// In zh, this message translates to:
  /// **'隐藏密码'**
  String get hidePasswordTooltip;

  /// No description provided for @loginButton.
  ///
  /// In zh, this message translates to:
  /// **'登录'**
  String get loginButton;

  /// No description provided for @loginBlockedByServer.
  ///
  /// In zh, this message translates to:
  /// **'配置服务器后才能登录'**
  String get loginBlockedByServer;

  /// No description provided for @storedSessionTitle.
  ///
  /// In zh, this message translates to:
  /// **'已保存的登录状态'**
  String get storedSessionTitle;

  /// No description provided for @storedSessionDescription.
  ///
  /// In zh, this message translates to:
  /// **'使用上次保存的 Token 继续登录，无需重新输入账号密码。'**
  String get storedSessionDescription;

  /// No description provided for @continueWithTokenAction.
  ///
  /// In zh, this message translates to:
  /// **'继续登录'**
  String get continueWithTokenAction;

  /// No description provided for @sessionCheckFailedTitle.
  ///
  /// In zh, this message translates to:
  /// **'无法验证登录状态'**
  String get sessionCheckFailedTitle;

  /// No description provided for @sessionCheckFailedHint.
  ///
  /// In zh, this message translates to:
  /// **'可能是服务器问题。你可以重试，或使用账号密码重新登录。'**
  String get sessionCheckFailedHint;

  /// No description provided for @serverConfigured.
  ///
  /// In zh, this message translates to:
  /// **'服务器已配置'**
  String get serverConfigured;

  /// No description provided for @serverNotConfigured.
  ///
  /// In zh, this message translates to:
  /// **'服务器未配置'**
  String get serverNotConfigured;

  /// No description provided for @serverSettingsHint.
  ///
  /// In zh, this message translates to:
  /// **'修改地址、端口或连接协议'**
  String get serverSettingsHint;

  /// No description provided for @serverSetupHint.
  ///
  /// In zh, this message translates to:
  /// **'请先填写 NihongoHub 服务器地址'**
  String get serverSetupHint;

  /// No description provided for @settingsAction.
  ///
  /// In zh, this message translates to:
  /// **'设置'**
  String get settingsAction;

  /// No description provided for @goToSettingsAction.
  ///
  /// In zh, this message translates to:
  /// **'去设置'**
  String get goToSettingsAction;

  /// No description provided for @settingsTitle.
  ///
  /// In zh, this message translates to:
  /// **'设置'**
  String get settingsTitle;

  /// No description provided for @serverSectionTitle.
  ///
  /// In zh, this message translates to:
  /// **'服务器'**
  String get serverSectionTitle;

  /// No description provided for @serverSectionDescription.
  ///
  /// In zh, this message translates to:
  /// **'配置 NihongoHub 后端地址，保存后返回登录页'**
  String get serverSectionDescription;

  /// No description provided for @serverHostLabel.
  ///
  /// In zh, this message translates to:
  /// **'服务器地址'**
  String get serverHostLabel;

  /// No description provided for @serverHostHint.
  ///
  /// In zh, this message translates to:
  /// **'例如 192.168.1.10 或 api.example.com'**
  String get serverHostHint;

  /// No description provided for @serverPortLabel.
  ///
  /// In zh, this message translates to:
  /// **'端口'**
  String get serverPortLabel;

  /// No description provided for @serverPortHint.
  ///
  /// In zh, this message translates to:
  /// **'留空使用默认端口（443 / 80）'**
  String get serverPortHint;

  /// No description provided for @httpsEnabledHint.
  ///
  /// In zh, this message translates to:
  /// **'使用加密连接（推荐）'**
  String get httpsEnabledHint;

  /// No description provided for @httpEnabledHint.
  ///
  /// In zh, this message translates to:
  /// **'使用明文 HTTP 连接'**
  String get httpEnabledHint;

  /// No description provided for @httpWarning.
  ///
  /// In zh, this message translates to:
  /// **'HTTP 为明文传输，仅建议在本地或测试环境使用。'**
  String get httpWarning;

  /// No description provided for @httpRiskConfirmTitle.
  ///
  /// In zh, this message translates to:
  /// **'使用 HTTP 连接？'**
  String get httpRiskConfirmTitle;

  /// No description provided for @httpRiskConfirmMessage.
  ///
  /// In zh, this message translates to:
  /// **'HTTP 不会加密传输内容，账号、密码和 Token 可能被同一网络中的其他人看到。仅在本地或测试环境使用。'**
  String get httpRiskConfirmMessage;

  /// No description provided for @httpRiskContinueAction.
  ///
  /// In zh, this message translates to:
  /// **'仍使用 HTTP'**
  String get httpRiskContinueAction;

  /// No description provided for @finalAddressLabel.
  ///
  /// In zh, this message translates to:
  /// **'最终地址'**
  String get finalAddressLabel;

  /// No description provided for @finalAddressEmpty.
  ///
  /// In zh, this message translates to:
  /// **'填写服务器地址后显示最终地址'**
  String get finalAddressEmpty;

  /// No description provided for @saveButton.
  ///
  /// In zh, this message translates to:
  /// **'保存'**
  String get saveButton;

  /// No description provided for @validationHostRequired.
  ///
  /// In zh, this message translates to:
  /// **'请输入服务器地址'**
  String get validationHostRequired;

  /// No description provided for @validationHostInvalid.
  ///
  /// In zh, this message translates to:
  /// **'请输入域名或 IP，不要包含协议、路径或空格'**
  String get validationHostInvalid;

  /// No description provided for @validationPortInvalid.
  ///
  /// In zh, this message translates to:
  /// **'端口需为 1–65535 的整数'**
  String get validationPortInvalid;

  /// No description provided for @validationUsernameRequired.
  ///
  /// In zh, this message translates to:
  /// **'请输入用户名'**
  String get validationUsernameRequired;

  /// No description provided for @validationPasswordRequired.
  ///
  /// In zh, this message translates to:
  /// **'请输入密码'**
  String get validationPasswordRequired;

  /// No description provided for @authErrorNetwork.
  ///
  /// In zh, this message translates to:
  /// **'无法连接服务器，请检查网络或服务器地址'**
  String get authErrorNetwork;

  /// No description provided for @authErrorTimeout.
  ///
  /// In zh, this message translates to:
  /// **'连接超时，请检查网络或服务器地址'**
  String get authErrorTimeout;

  /// No description provided for @authErrorTls.
  ///
  /// In zh, this message translates to:
  /// **'HTTPS 证书校验失败；如为本地测试环境，可尝试使用 HTTP'**
  String get authErrorTls;

  /// No description provided for @authErrorInvalidCredentials.
  ///
  /// In zh, this message translates to:
  /// **'用户名或密码错误，或账号已被禁用'**
  String get authErrorInvalidCredentials;

  /// No description provided for @authErrorUnauthorized.
  ///
  /// In zh, this message translates to:
  /// **'登录状态已失效，请重新登录'**
  String get authErrorUnauthorized;

  /// No description provided for @authErrorBadRequest.
  ///
  /// In zh, this message translates to:
  /// **'请求内容有误，请检查输入'**
  String get authErrorBadRequest;

  /// No description provided for @authErrorServer.
  ///
  /// In zh, this message translates to:
  /// **'服务器暂时不可用，请稍后重试'**
  String get authErrorServer;

  /// No description provided for @authErrorEndpoint.
  ///
  /// In zh, this message translates to:
  /// **'服务器未提供预期的接口，请检查服务器地址'**
  String get authErrorEndpoint;

  /// No description provided for @authErrorInvalidResponse.
  ///
  /// In zh, this message translates to:
  /// **'服务器返回了无法识别的数据，请检查服务器地址'**
  String get authErrorInvalidResponse;

  /// No description provided for @authErrorStorage.
  ///
  /// In zh, this message translates to:
  /// **'保存登录状态失败，请重试'**
  String get authErrorStorage;

  /// No description provided for @authErrorUnknown.
  ///
  /// In zh, this message translates to:
  /// **'发生未知错误，请稍后重试'**
  String get authErrorUnknown;

  /// No description provided for @restoringSession.
  ///
  /// In zh, this message translates to:
  /// **'正在恢复登录状态'**
  String get restoringSession;

  /// No description provided for @accountUserIdLabel.
  ///
  /// In zh, this message translates to:
  /// **'用户 ID'**
  String get accountUserIdLabel;

  /// No description provided for @accountUserTypeLabel.
  ///
  /// In zh, this message translates to:
  /// **'用户类型'**
  String get accountUserTypeLabel;

  /// No description provided for @accountTokenExpiresLabel.
  ///
  /// In zh, this message translates to:
  /// **'Token 有效期至'**
  String get accountTokenExpiresLabel;

  /// No description provided for @userTypeAdmin.
  ///
  /// In zh, this message translates to:
  /// **'管理员'**
  String get userTypeAdmin;

  /// No description provided for @userTypeUser.
  ///
  /// In zh, this message translates to:
  /// **'普通用户'**
  String get userTypeUser;

  /// No description provided for @userTypeUnknown.
  ///
  /// In zh, this message translates to:
  /// **'未知'**
  String get userTypeUnknown;

  /// No description provided for @logoutButton.
  ///
  /// In zh, this message translates to:
  /// **'退出登录'**
  String get logoutButton;

  /// No description provided for @logoutConfirmTitle.
  ///
  /// In zh, this message translates to:
  /// **'退出登录'**
  String get logoutConfirmTitle;

  /// No description provided for @logoutConfirmMessage.
  ///
  /// In zh, this message translates to:
  /// **'将清除本地保存的登录状态，下次使用需要重新登录。'**
  String get logoutConfirmMessage;

  /// No description provided for @cancelAction.
  ///
  /// In zh, this message translates to:
  /// **'取消'**
  String get cancelAction;

  /// No description provided for @confirmAction.
  ///
  /// In zh, this message translates to:
  /// **'确认'**
  String get confirmAction;

  /// No description provided for @closeAction.
  ///
  /// In zh, this message translates to:
  /// **'关闭'**
  String get closeAction;

  /// No description provided for @notebooksTabLabel.
  ///
  /// In zh, this message translates to:
  /// **'单词本'**
  String get notebooksTabLabel;

  /// No description provided for @practiceTabLabel.
  ///
  /// In zh, this message translates to:
  /// **'练习'**
  String get practiceTabLabel;

  /// No description provided for @settingsTabLabel.
  ///
  /// In zh, this message translates to:
  /// **'设置'**
  String get settingsTabLabel;

  /// No description provided for @batchSelectAction.
  ///
  /// In zh, this message translates to:
  /// **'批量选择'**
  String get batchSelectAction;

  /// No description provided for @defaultNotebookTitle.
  ///
  /// In zh, this message translates to:
  /// **'默认单词本'**
  String get defaultNotebookTitle;

  /// No description provided for @readOnlyLabel.
  ///
  /// In zh, this message translates to:
  /// **'只读'**
  String get readOnlyLabel;

  /// No description provided for @notebooksPageTitle.
  ///
  /// In zh, this message translates to:
  /// **'单词本'**
  String get notebooksPageTitle;

  /// No description provided for @newNotebookAction.
  ///
  /// In zh, this message translates to:
  /// **'新建单词本'**
  String get newNotebookAction;

  /// No description provided for @tagFilterTitle.
  ///
  /// In zh, this message translates to:
  /// **'标签筛选'**
  String get tagFilterTitle;

  /// No description provided for @tagFilterEmptyHint.
  ///
  /// In zh, this message translates to:
  /// **'加载单词本后会显示已有标签'**
  String get tagFilterEmptyHint;

  /// No description provided for @allTagsLabel.
  ///
  /// In zh, this message translates to:
  /// **'全部'**
  String get allTagsLabel;

  /// No description provided for @tagsLabel.
  ///
  /// In zh, this message translates to:
  /// **'标签'**
  String get tagsLabel;

  /// No description provided for @notebookNoteLabel.
  ///
  /// In zh, this message translates to:
  /// **'备注'**
  String get notebookNoteLabel;

  /// No description provided for @notebooksEmptyTitle.
  ///
  /// In zh, this message translates to:
  /// **'还没有单词本'**
  String get notebooksEmptyTitle;

  /// No description provided for @notebooksEmptyDescription.
  ///
  /// In zh, this message translates to:
  /// **'从服务器加载单词本后，它们会显示在这里。'**
  String get notebooksEmptyDescription;

  /// No description provided for @notebookWordsSectionTitle.
  ///
  /// In zh, this message translates to:
  /// **'单词列表'**
  String get notebookWordsSectionTitle;

  /// No description provided for @notebookWordsEmptyTitle.
  ///
  /// In zh, this message translates to:
  /// **'该单词本还没有单词'**
  String get notebookWordsEmptyTitle;

  /// No description provided for @notebookWordsEmptyDescription.
  ///
  /// In zh, this message translates to:
  /// **'点击“添加单词”创建并加入该单词本。'**
  String get notebookWordsEmptyDescription;

  /// No description provided for @virtualNotebookReadOnlyHint.
  ///
  /// In zh, this message translates to:
  /// **'默认单词本为只读容器，不能修改名称、备注、标签或删除。单词列表会从服务器实时查询；单词本身可编辑，并可添加到其他普通单词本，默认本不能作为添加目标。'**
  String get virtualNotebookReadOnlyHint;

  /// No description provided for @notebooksSelectedCount.
  ///
  /// In zh, this message translates to:
  /// **'已选择 {count} 项'**
  String notebooksSelectedCount(int count);

  /// No description provided for @selectAllAction.
  ///
  /// In zh, this message translates to:
  /// **'全选'**
  String get selectAllAction;

  /// No description provided for @exitSelectionAction.
  ///
  /// In zh, this message translates to:
  /// **'退出选择'**
  String get exitSelectionAction;

  /// No description provided for @deleteAction.
  ///
  /// In zh, this message translates to:
  /// **'删除'**
  String get deleteAction;

  /// No description provided for @editAction.
  ///
  /// In zh, this message translates to:
  /// **'编辑'**
  String get editAction;

  /// No description provided for @editNotebookAction.
  ///
  /// In zh, this message translates to:
  /// **'编辑单词本'**
  String get editNotebookAction;

  /// No description provided for @moreActionsLabel.
  ///
  /// In zh, this message translates to:
  /// **'更多操作'**
  String get moreActionsLabel;

  /// No description provided for @notebookFilterEmptyTitle.
  ///
  /// In zh, this message translates to:
  /// **'没有匹配的单词本'**
  String get notebookFilterEmptyTitle;

  /// No description provided for @notebookFilterEmptyDescription.
  ///
  /// In zh, this message translates to:
  /// **'尝试清除标签筛选。'**
  String get notebookFilterEmptyDescription;

  /// No description provided for @clearFilterAction.
  ///
  /// In zh, this message translates to:
  /// **'清除筛选'**
  String get clearFilterAction;

  /// No description provided for @notebookDeleteConfirmTitle.
  ///
  /// In zh, this message translates to:
  /// **'删除单词本'**
  String get notebookDeleteConfirmTitle;

  /// No description provided for @notebookDeleteConfirmMessage.
  ///
  /// In zh, this message translates to:
  /// **'将删除该单词本，是否继续？'**
  String get notebookDeleteConfirmMessage;

  /// No description provided for @notebookDeleted.
  ///
  /// In zh, this message translates to:
  /// **'单词本已删除'**
  String get notebookDeleted;

  /// No description provided for @deleteSelectedNotebooksTitle.
  ///
  /// In zh, this message translates to:
  /// **'批量删除单词本'**
  String get deleteSelectedNotebooksTitle;

  /// No description provided for @deleteSelectedNotebooksMessage.
  ///
  /// In zh, this message translates to:
  /// **'将删除选中的 {count} 个单词本，是否继续？'**
  String deleteSelectedNotebooksMessage(int count);

  /// No description provided for @notebooksDeleted.
  ///
  /// In zh, this message translates to:
  /// **'已删除选中的单词本'**
  String get notebooksDeleted;

  /// No description provided for @notebookCreateTitle.
  ///
  /// In zh, this message translates to:
  /// **'新建单词本'**
  String get notebookCreateTitle;

  /// No description provided for @notebookEditTitle.
  ///
  /// In zh, this message translates to:
  /// **'编辑单词本'**
  String get notebookEditTitle;

  /// No description provided for @notebookFieldsHint.
  ///
  /// In zh, this message translates to:
  /// **'名称和备注由你填写。'**
  String get notebookFieldsHint;

  /// No description provided for @notebookNameLabel.
  ///
  /// In zh, this message translates to:
  /// **'名称'**
  String get notebookNameLabel;

  /// No description provided for @notebookNameHint.
  ///
  /// In zh, this message translates to:
  /// **'例如 N5 单词'**
  String get notebookNameHint;

  /// No description provided for @notebookNoteHint.
  ///
  /// In zh, this message translates to:
  /// **'可选，用于说明这个单词本'**
  String get notebookNoteHint;

  /// No description provided for @notebookNoTagsLabel.
  ///
  /// In zh, this message translates to:
  /// **'无标签'**
  String get notebookNoTagsLabel;

  /// No description provided for @validationNotebookNameRequired.
  ///
  /// In zh, this message translates to:
  /// **'请输入单词本名称'**
  String get validationNotebookNameRequired;

  /// No description provided for @batchDeleteFailedTitle.
  ///
  /// In zh, this message translates to:
  /// **'部分项目删除失败'**
  String get batchDeleteFailedTitle;

  /// No description provided for @batchDeleteFailedDescription.
  ///
  /// In zh, this message translates to:
  /// **'{count} 个项目未能删除，请稍后重试。'**
  String batchDeleteFailedDescription(int count);

  /// No description provided for @batchDeleteFailedItem.
  ///
  /// In zh, this message translates to:
  /// **'ID {id}：删除失败'**
  String batchDeleteFailedItem(int id);

  /// No description provided for @batchDeleteFailedUnknownItem.
  ///
  /// In zh, this message translates to:
  /// **'有项目删除失败'**
  String get batchDeleteFailedUnknownItem;

  /// No description provided for @retryAction.
  ///
  /// In zh, this message translates to:
  /// **'重试'**
  String get retryAction;

  /// No description provided for @wordsSelectedCount.
  ///
  /// In zh, this message translates to:
  /// **'已选择 {count} 个单词'**
  String wordsSelectedCount(int count);

  /// No description provided for @newWordAction.
  ///
  /// In zh, this message translates to:
  /// **'新建单词'**
  String get newWordAction;

  /// No description provided for @wordGlobalSearchLabel.
  ///
  /// In zh, this message translates to:
  /// **'全局搜索'**
  String get wordGlobalSearchLabel;

  /// No description provided for @wordSearchHint.
  ///
  /// In zh, this message translates to:
  /// **'搜索汉字、假名或释义'**
  String get wordSearchHint;

  /// No description provided for @wordSearchPageTitle.
  ///
  /// In zh, this message translates to:
  /// **'搜索单词'**
  String get wordSearchPageTitle;

  /// No description provided for @wordSearchAction.
  ///
  /// In zh, this message translates to:
  /// **'搜索'**
  String get wordSearchAction;

  /// No description provided for @wordSearchInitialHint.
  ///
  /// In zh, this message translates to:
  /// **'输入关键词后搜索全部单词'**
  String get wordSearchInitialHint;

  /// No description provided for @clearSearchAction.
  ///
  /// In zh, this message translates to:
  /// **'清除搜索'**
  String get clearSearchAction;

  /// No description provided for @wordGlobalEffectHint.
  ///
  /// In zh, this message translates to:
  /// **'单词是全局实体；修改或删除会影响所有单词本；添加到其他单词本不会移除当前关联。'**
  String get wordGlobalEffectHint;

  /// No description provided for @wordPartialLoadWarning.
  ///
  /// In zh, this message translates to:
  /// **'部分单词未能加载（{count} 项）'**
  String wordPartialLoadWarning(int count);

  /// No description provided for @wordSearchEmptyTitle.
  ///
  /// In zh, this message translates to:
  /// **'没有匹配的单词'**
  String get wordSearchEmptyTitle;

  /// No description provided for @wordSearchEmptyDescription.
  ///
  /// In zh, this message translates to:
  /// **'尝试更换关键词。'**
  String get wordSearchEmptyDescription;

  /// No description provided for @wordsEmptyTitle.
  ///
  /// In zh, this message translates to:
  /// **'还没有单词'**
  String get wordsEmptyTitle;

  /// No description provided for @wordsEmptyDescription.
  ///
  /// In zh, this message translates to:
  /// **'新建第一个单词后，它会显示在这里。'**
  String get wordsEmptyDescription;

  /// No description provided for @wordNotInNotebook.
  ///
  /// In zh, this message translates to:
  /// **'未加入普通单词本'**
  String get wordNotInNotebook;

  /// No description provided for @deleteWordConfirmTitle.
  ///
  /// In zh, this message translates to:
  /// **'删除单词'**
  String get deleteWordConfirmTitle;

  /// No description provided for @deleteWordConfirmMessage.
  ///
  /// In zh, this message translates to:
  /// **'该操作会从所有单词本中移除该单词，是否继续？'**
  String get deleteWordConfirmMessage;

  /// No description provided for @wordDeleted.
  ///
  /// In zh, this message translates to:
  /// **'单词已删除'**
  String get wordDeleted;

  /// No description provided for @deleteSelectedWordsTitle.
  ///
  /// In zh, this message translates to:
  /// **'批量删除单词'**
  String get deleteSelectedWordsTitle;

  /// No description provided for @deleteSelectedWordsMessage.
  ///
  /// In zh, this message translates to:
  /// **'将从所有单词本中移除选中的 {count} 个单词，是否继续？'**
  String deleteSelectedWordsMessage(int count);

  /// No description provided for @wordsDeleted.
  ///
  /// In zh, this message translates to:
  /// **'已删除选中的单词'**
  String get wordsDeleted;

  /// No description provided for @batchWordActionsLabel.
  ///
  /// In zh, this message translates to:
  /// **'批量操作'**
  String get batchWordActionsLabel;

  /// No description provided for @batchWordActionsTitle.
  ///
  /// In zh, this message translates to:
  /// **'已选择 {count} 个单词'**
  String batchWordActionsTitle(int count);

  /// No description provided for @batchWordActionsHint.
  ///
  /// In zh, this message translates to:
  /// **'批量操作会逐条执行，并统计成功和失败数量。'**
  String get batchWordActionsHint;

  /// No description provided for @removeSelectedWordsTitle.
  ///
  /// In zh, this message translates to:
  /// **'从当前单词本移除'**
  String get removeSelectedWordsTitle;

  /// No description provided for @removeSelectedWordsMessage.
  ///
  /// In zh, this message translates to:
  /// **'将把选中的 {count} 个单词从当前单词本移除，单词本身不会被删除。'**
  String removeSelectedWordsMessage(int count);

  /// No description provided for @batchOperationInProgress.
  ///
  /// In zh, this message translates to:
  /// **'正在处理，请稍候…'**
  String get batchOperationInProgress;

  /// No description provided for @batchOperationTargetHint.
  ///
  /// In zh, this message translates to:
  /// **'将选中的 {count} 个单词添加到该单词本'**
  String batchOperationTargetHint(int count);

  /// No description provided for @batchOperationResultTitle.
  ///
  /// In zh, this message translates to:
  /// **'批量操作完成'**
  String get batchOperationResultTitle;

  /// No description provided for @batchOperationSummary.
  ///
  /// In zh, this message translates to:
  /// **'成功 {success} 个，失败 {failed} 个'**
  String batchOperationSummary(int success, int failed);

  /// No description provided for @batchOperationNoFailures.
  ///
  /// In zh, this message translates to:
  /// **'全部成功。'**
  String get batchOperationNoFailures;

  /// No description provided for @batchOperationFailuresLabel.
  ///
  /// In zh, this message translates to:
  /// **'失败详情'**
  String get batchOperationFailuresLabel;

  /// No description provided for @batchOperationFailedItem.
  ///
  /// In zh, this message translates to:
  /// **'{word}（ID {id}）'**
  String batchOperationFailedItem(String word, int id);

  /// No description provided for @batchOperationSeverityInfo.
  ///
  /// In zh, this message translates to:
  /// **'提示'**
  String get batchOperationSeverityInfo;

  /// No description provided for @batchOperationSeverityWarning.
  ///
  /// In zh, this message translates to:
  /// **'警告'**
  String get batchOperationSeverityWarning;

  /// No description provided for @batchOperationSeverityError.
  ///
  /// In zh, this message translates to:
  /// **'错误'**
  String get batchOperationSeverityError;

  /// No description provided for @batchOperationSeverityCritical.
  ///
  /// In zh, this message translates to:
  /// **'严重'**
  String get batchOperationSeverityCritical;

  /// No description provided for @wordCreateTitle.
  ///
  /// In zh, this message translates to:
  /// **'新建单词'**
  String get wordCreateTitle;

  /// No description provided for @wordEditTitle.
  ///
  /// In zh, this message translates to:
  /// **'编辑单词'**
  String get wordEditTitle;

  /// No description provided for @wordDetailTitle.
  ///
  /// In zh, this message translates to:
  /// **'单词详情'**
  String get wordDetailTitle;

  /// No description provided for @wordNotebooksLabel.
  ///
  /// In zh, this message translates to:
  /// **'所属单词本'**
  String get wordNotebooksLabel;

  /// No description provided for @wordKannjiLabel.
  ///
  /// In zh, this message translates to:
  /// **'汉字'**
  String get wordKannjiLabel;

  /// No description provided for @wordKanaLabel.
  ///
  /// In zh, this message translates to:
  /// **'假名'**
  String get wordKanaLabel;

  /// No description provided for @wordAccentLabel.
  ///
  /// In zh, this message translates to:
  /// **'音调'**
  String get wordAccentLabel;

  /// No description provided for @wordMeaningLabel.
  ///
  /// In zh, this message translates to:
  /// **'释义'**
  String get wordMeaningLabel;

  /// No description provided for @wordNoteLabel.
  ///
  /// In zh, this message translates to:
  /// **'备注'**
  String get wordNoteLabel;

  /// No description provided for @wordKannjiHint.
  ///
  /// In zh, this message translates to:
  /// **'例如 食べる'**
  String get wordKannjiHint;

  /// No description provided for @wordKanaHint.
  ///
  /// In zh, this message translates to:
  /// **'例如 たべる'**
  String get wordKanaHint;

  /// No description provided for @wordAccentHint.
  ///
  /// In zh, this message translates to:
  /// **'数字，可留空'**
  String get wordAccentHint;

  /// No description provided for @wordMeaningHint.
  ///
  /// In zh, this message translates to:
  /// **'例如 吃'**
  String get wordMeaningHint;

  /// No description provided for @wordNoteHint.
  ///
  /// In zh, this message translates to:
  /// **'可选，留空即可'**
  String get wordNoteHint;

  /// No description provided for @validationKanaRequired.
  ///
  /// In zh, this message translates to:
  /// **'请输入假名'**
  String get validationKanaRequired;

  /// No description provided for @validationMeaningRequired.
  ///
  /// In zh, this message translates to:
  /// **'请输入释义'**
  String get validationMeaningRequired;

  /// No description provided for @validationAccentInvalid.
  ///
  /// In zh, this message translates to:
  /// **'音调需为整数'**
  String get validationAccentInvalid;

  /// No description provided for @wordCreateGlobalHint.
  ///
  /// In zh, this message translates to:
  /// **'新建单词不会自动加入普通单词本；它会出现在默认单词本中。'**
  String get wordCreateGlobalHint;

  /// No description provided for @wordEditGlobalHint.
  ///
  /// In zh, this message translates to:
  /// **'修改会影响该单词在所有单词本中的显示。'**
  String get wordEditGlobalHint;

  /// No description provided for @addWordAction.
  ///
  /// In zh, this message translates to:
  /// **'添加单词'**
  String get addWordAction;

  /// No description provided for @wordManagementHint.
  ///
  /// In zh, this message translates to:
  /// **'长按单词或点击右侧菜单可管理单词；编辑单词内容会影响所有单词本。'**
  String get wordManagementHint;

  /// No description provided for @wordActionsSheetTitle.
  ///
  /// In zh, this message translates to:
  /// **'单词操作'**
  String get wordActionsSheetTitle;

  /// No description provided for @editWordContentAction.
  ///
  /// In zh, this message translates to:
  /// **'编辑单词内容'**
  String get editWordContentAction;

  /// No description provided for @addToOtherNotebookAction.
  ///
  /// In zh, this message translates to:
  /// **'添加到其他单词本'**
  String get addToOtherNotebookAction;

  /// No description provided for @removeFromCurrentNotebookAction.
  ///
  /// In zh, this message translates to:
  /// **'从当前单词本移除'**
  String get removeFromCurrentNotebookAction;

  /// No description provided for @removeWordFromNotebookTitle.
  ///
  /// In zh, this message translates to:
  /// **'移除单词'**
  String get removeWordFromNotebookTitle;

  /// No description provided for @removeWordFromNotebookMessage.
  ///
  /// In zh, this message translates to:
  /// **'将把该单词从《{notebook}》中移除，单词本身和其他单词本中的关联不会删除。'**
  String removeWordFromNotebookMessage(String notebook);

  /// No description provided for @wordRemovedFromNotebook.
  ///
  /// In zh, this message translates to:
  /// **'已从当前单词本移除'**
  String get wordRemovedFromNotebook;

  /// No description provided for @addToNotebookSheetTitle.
  ///
  /// In zh, this message translates to:
  /// **'添加到其他单词本'**
  String get addToNotebookSheetTitle;

  /// No description provided for @addToNotebookHint.
  ///
  /// In zh, this message translates to:
  /// **'只新增关联，不会从当前单词本移除。'**
  String get addToNotebookHint;

  /// No description provided for @addToNotebookEmptyTitle.
  ///
  /// In zh, this message translates to:
  /// **'没有可添加的单词本'**
  String get addToNotebookEmptyTitle;

  /// No description provided for @addToNotebookEmptyDescription.
  ///
  /// In zh, this message translates to:
  /// **'该单词已在所有可用单词本中，或还没有其他普通单词本。'**
  String get addToNotebookEmptyDescription;

  /// No description provided for @wordAssociationRejected.
  ///
  /// In zh, this message translates to:
  /// **'无法添加：该单词可能已在目标单词本中，或目标单词本不可用。'**
  String get wordAssociationRejected;

  /// No description provided for @wordAddedToNotebook.
  ///
  /// In zh, this message translates to:
  /// **'已添加到《{notebook}》'**
  String wordAddedToNotebook(String notebook);

  /// No description provided for @wordAlreadyInNotebook.
  ///
  /// In zh, this message translates to:
  /// **'该单词已在目标单词本中'**
  String get wordAlreadyInNotebook;

  /// No description provided for @wordCreateAndAddHint.
  ///
  /// In zh, this message translates to:
  /// **'保存后会创建该单词并加入《{notebook}》。单词本身仍是全局实体，可同时属于多个单词本。'**
  String wordCreateAndAddHint(String notebook);

  /// No description provided for @wordCreatePendingAssociationHint.
  ///
  /// In zh, this message translates to:
  /// **'单词已创建，但尚未加入单词本；再次点击保存只会重试加入操作。'**
  String get wordCreatePendingAssociationHint;

  /// No description provided for @wordCreateLookupPendingHint.
  ///
  /// In zh, this message translates to:
  /// **'单词可能已创建；再次点击保存会重试查找并加入单词本。'**
  String get wordCreateLookupPendingHint;

  /// No description provided for @wordAccentChip.
  ///
  /// In zh, this message translates to:
  /// **'音调 {accent}'**
  String wordAccentChip(int accent);

  /// No description provided for @practicePageTitle.
  ///
  /// In zh, this message translates to:
  /// **'练习'**
  String get practicePageTitle;

  /// No description provided for @practiceIntroTitle.
  ///
  /// In zh, this message translates to:
  /// **'本地练习'**
  String get practiceIntroTitle;

  /// No description provided for @practiceIntroDescription.
  ///
  /// In zh, this message translates to:
  /// **'出题、判分和进度都在本机完成，不会提交到服务器。'**
  String get practiceIntroDescription;

  /// No description provided for @practiceScopeLabel.
  ///
  /// In zh, this message translates to:
  /// **'练习范围'**
  String get practiceScopeLabel;

  /// No description provided for @practiceScopePlaceholder.
  ///
  /// In zh, this message translates to:
  /// **'选择单词本或单词'**
  String get practiceScopePlaceholder;

  /// No description provided for @practiceScopeHint.
  ///
  /// In zh, this message translates to:
  /// **'可整本选择，也可跨单词本逐词勾选'**
  String get practiceScopeHint;

  /// No description provided for @practiceScopeWordCount.
  ///
  /// In zh, this message translates to:
  /// **'已选 {count} 个单词'**
  String practiceScopeWordCount(int count);

  /// No description provided for @practiceScopeTitle.
  ///
  /// In zh, this message translates to:
  /// **'选择练习范围'**
  String get practiceScopeTitle;

  /// No description provided for @practiceScopeEmptyTitle.
  ///
  /// In zh, this message translates to:
  /// **'还没有单词可选'**
  String get practiceScopeEmptyTitle;

  /// No description provided for @practiceScopeEmptyDescription.
  ///
  /// In zh, this message translates to:
  /// **'先在单词本中添加单词，再回来选择练习范围。'**
  String get practiceScopeEmptyDescription;

  /// No description provided for @practiceScopeLoadFailed.
  ///
  /// In zh, this message translates to:
  /// **'加载单词本失败'**
  String get practiceScopeLoadFailed;

  /// No description provided for @practiceScopeWordsLoadFailed.
  ///
  /// In zh, this message translates to:
  /// **'加载单词失败'**
  String get practiceScopeWordsLoadFailed;

  /// No description provided for @practiceScopeNotebookWords.
  ///
  /// In zh, this message translates to:
  /// **'{count} 个单词'**
  String practiceScopeNotebookWords(int count);

  /// No description provided for @practiceScopeSelectNotebook.
  ///
  /// In zh, this message translates to:
  /// **'整本选择'**
  String get practiceScopeSelectNotebook;

  /// No description provided for @practiceScopeDeselectNotebook.
  ///
  /// In zh, this message translates to:
  /// **'取消整本'**
  String get practiceScopeDeselectNotebook;

  /// No description provided for @practiceScopeExpandTooltip.
  ///
  /// In zh, this message translates to:
  /// **'展开或收起单词'**
  String get practiceScopeExpandTooltip;

  /// No description provided for @practiceScopeSelectedCount.
  ///
  /// In zh, this message translates to:
  /// **'已选 {count} 个单词'**
  String practiceScopeSelectedCount(int count);

  /// No description provided for @practiceScopeApplyAction.
  ///
  /// In zh, this message translates to:
  /// **'使用所选单词'**
  String get practiceScopeApplyAction;

  /// No description provided for @practiceScopeClearAction.
  ///
  /// In zh, this message translates to:
  /// **'清空'**
  String get practiceScopeClearAction;

  /// No description provided for @practiceScopeDefaultNotebookHint.
  ///
  /// In zh, this message translates to:
  /// **'包含全部单词'**
  String get practiceScopeDefaultNotebookHint;

  /// No description provided for @practiceDirectionLabel.
  ///
  /// In zh, this message translates to:
  /// **'练习方向'**
  String get practiceDirectionLabel;

  /// No description provided for @practiceDirectionKanaKanji.
  ///
  /// In zh, this message translates to:
  /// **'假名-汉字'**
  String get practiceDirectionKanaKanji;

  /// No description provided for @practiceDirectionMeaningKana.
  ///
  /// In zh, this message translates to:
  /// **'释义-假名'**
  String get practiceDirectionMeaningKana;

  /// No description provided for @practiceDirectionKanaKanjiHint.
  ///
  /// In zh, this message translates to:
  /// **'看汉字写假名，或看假名写汉字（输入题）'**
  String get practiceDirectionKanaKanjiHint;

  /// No description provided for @practiceDirectionMeaningKanaHint.
  ///
  /// In zh, this message translates to:
  /// **'看假名选释义，或看释义选假名（选择题）'**
  String get practiceDirectionMeaningKanaHint;

  /// No description provided for @practiceDirectionNeedsKanji.
  ///
  /// In zh, this message translates to:
  /// **'该方向需要所选单词中至少一个有汉字'**
  String get practiceDirectionNeedsKanji;

  /// No description provided for @practiceCountLabel.
  ///
  /// In zh, this message translates to:
  /// **'题目数量'**
  String get practiceCountLabel;

  /// No description provided for @practiceCountAll.
  ///
  /// In zh, this message translates to:
  /// **'全部'**
  String get practiceCountAll;

  /// No description provided for @practiceCountAvailable.
  ///
  /// In zh, this message translates to:
  /// **'可用 {count} 个单词'**
  String practiceCountAvailable(int count);

  /// No description provided for @practiceNoEligibleWords.
  ///
  /// In zh, this message translates to:
  /// **'所选单词中没有可以用于该方向的题目'**
  String get practiceNoEligibleWords;

  /// No description provided for @practiceExcludeNoKanjiTitle.
  ///
  /// In zh, this message translates to:
  /// **'部分单词无法使用'**
  String get practiceExcludeNoKanjiTitle;

  /// No description provided for @practiceExcludeNoKanjiMessage.
  ///
  /// In zh, this message translates to:
  /// **'所选单词中有 {count} 个没有汉字，不会进入“假名-汉字”方向的题目。'**
  String practiceExcludeNoKanjiMessage(int count);

  /// No description provided for @practiceContinueAction.
  ///
  /// In zh, this message translates to:
  /// **'继续练习'**
  String get practiceContinueAction;

  /// No description provided for @startPracticeAction.
  ///
  /// In zh, this message translates to:
  /// **'开始练习'**
  String get startPracticeAction;

  /// No description provided for @practiceExitConfirmTitle.
  ///
  /// In zh, this message translates to:
  /// **'退出练习'**
  String get practiceExitConfirmTitle;

  /// No description provided for @practiceExitConfirmMessage.
  ///
  /// In zh, this message translates to:
  /// **'当前练习进度将不会保存，确定退出吗？'**
  String get practiceExitConfirmMessage;

  /// No description provided for @practiceProgressLabel.
  ///
  /// In zh, this message translates to:
  /// **'第 {current} / {total} 题'**
  String practiceProgressLabel(int current, int total);

  /// No description provided for @practicePromptKanjiToKana.
  ///
  /// In zh, this message translates to:
  /// **'写出假名和音拍'**
  String get practicePromptKanjiToKana;

  /// No description provided for @practicePromptKanaToKanji.
  ///
  /// In zh, this message translates to:
  /// **'写出汉字'**
  String get practicePromptKanaToKanji;

  /// No description provided for @practicePromptKanaToMeaning.
  ///
  /// In zh, this message translates to:
  /// **'选择正确的释义'**
  String get practicePromptKanaToMeaning;

  /// No description provided for @practicePromptMeaningToKana.
  ///
  /// In zh, this message translates to:
  /// **'选择正确的假名和音拍'**
  String get practicePromptMeaningToKana;

  /// No description provided for @practiceKanaLabel.
  ///
  /// In zh, this message translates to:
  /// **'假名'**
  String get practiceKanaLabel;

  /// No description provided for @practiceAccentLabel.
  ///
  /// In zh, this message translates to:
  /// **'音拍'**
  String get practiceAccentLabel;

  /// No description provided for @practiceAccentHint.
  ///
  /// In zh, this message translates to:
  /// **'可留空'**
  String get practiceAccentHint;

  /// No description provided for @practiceAccentTapHint.
  ///
  /// In zh, this message translates to:
  /// **'点击输入音拍'**
  String get practiceAccentTapHint;

  /// No description provided for @practiceAccentKeyboardTitle.
  ///
  /// In zh, this message translates to:
  /// **'输入音拍'**
  String get practiceAccentKeyboardTitle;

  /// No description provided for @practiceAccentInputHint.
  ///
  /// In zh, this message translates to:
  /// **'输入数字，可留空'**
  String get practiceAccentInputHint;

  /// No description provided for @practiceAccentClearAction.
  ///
  /// In zh, this message translates to:
  /// **'清空'**
  String get practiceAccentClearAction;

  /// No description provided for @practiceKanjiLabel.
  ///
  /// In zh, this message translates to:
  /// **'汉字'**
  String get practiceKanjiLabel;

  /// No description provided for @practiceInputModeKeyboard.
  ///
  /// In zh, this message translates to:
  /// **'键盘'**
  String get practiceInputModeKeyboard;

  /// No description provided for @practiceInputModeHandwriting.
  ///
  /// In zh, this message translates to:
  /// **'手写'**
  String get practiceInputModeHandwriting;

  /// No description provided for @practiceKanaModeHiragana.
  ///
  /// In zh, this message translates to:
  /// **'あ'**
  String get practiceKanaModeHiragana;

  /// No description provided for @practiceKanaModeKatakana.
  ///
  /// In zh, this message translates to:
  /// **'ア'**
  String get practiceKanaModeKatakana;

  /// No description provided for @practiceSwitchKanaScriptTooltip.
  ///
  /// In zh, this message translates to:
  /// **'切换平假名/片假名'**
  String get practiceSwitchKanaScriptTooltip;

  /// No description provided for @practiceLongVowelKey.
  ///
  /// In zh, this message translates to:
  /// **'ー'**
  String get practiceLongVowelKey;

  /// No description provided for @practiceHandwritingHint.
  ///
  /// In zh, this message translates to:
  /// **'在下方区域书写'**
  String get practiceHandwritingHint;

  /// No description provided for @practiceHandwritingOverlayTitle.
  ///
  /// In zh, this message translates to:
  /// **'手写'**
  String get practiceHandwritingOverlayTitle;

  /// No description provided for @practiceHandwritingCandidates.
  ///
  /// In zh, this message translates to:
  /// **'识别结果'**
  String get practiceHandwritingCandidates;

  /// No description provided for @practiceHandwritingNoCandidates.
  ///
  /// In zh, this message translates to:
  /// **'没有识别到内容，请重试'**
  String get practiceHandwritingNoCandidates;

  /// No description provided for @practiceHandwritingClear.
  ///
  /// In zh, this message translates to:
  /// **'清除笔迹'**
  String get practiceHandwritingClear;

  /// No description provided for @practiceHandwritingRecognize.
  ///
  /// In zh, this message translates to:
  /// **'识别'**
  String get practiceHandwritingRecognize;

  /// No description provided for @practiceHandwritingModelDownload.
  ///
  /// In zh, this message translates to:
  /// **'下载手写识别模型'**
  String get practiceHandwritingModelDownload;

  /// No description provided for @practiceHandwritingModelDownloading.
  ///
  /// In zh, this message translates to:
  /// **'正在下载模型…'**
  String get practiceHandwritingModelDownloading;

  /// No description provided for @practiceHandwritingModelHint.
  ///
  /// In zh, this message translates to:
  /// **'首次使用手写需要下载日语识别模型。'**
  String get practiceHandwritingModelHint;

  /// No description provided for @practiceHandwritingUnavailable.
  ///
  /// In zh, this message translates to:
  /// **'手写暂不可用，请使用键盘输入'**
  String get practiceHandwritingUnavailable;

  /// No description provided for @practiceHandwritingUseKeyboard.
  ///
  /// In zh, this message translates to:
  /// **'改用键盘'**
  String get practiceHandwritingUseKeyboard;

  /// No description provided for @practiceSubmitAction.
  ///
  /// In zh, this message translates to:
  /// **'提交'**
  String get practiceSubmitAction;

  /// No description provided for @practiceConfirmAction.
  ///
  /// In zh, this message translates to:
  /// **'确定'**
  String get practiceConfirmAction;

  /// No description provided for @practiceNextAction.
  ///
  /// In zh, this message translates to:
  /// **'下一题'**
  String get practiceNextAction;

  /// No description provided for @practiceCorrectLabel.
  ///
  /// In zh, this message translates to:
  /// **'回答正确'**
  String get practiceCorrectLabel;

  /// No description provided for @practiceWrongLabel.
  ///
  /// In zh, this message translates to:
  /// **'回答错误'**
  String get practiceWrongLabel;

  /// No description provided for @practiceYourAnswerLabel.
  ///
  /// In zh, this message translates to:
  /// **'你的答案'**
  String get practiceYourAnswerLabel;

  /// No description provided for @practiceCorrectAnswerLabel.
  ///
  /// In zh, this message translates to:
  /// **'正确答案'**
  String get practiceCorrectAnswerLabel;

  /// No description provided for @practiceResultTitle.
  ///
  /// In zh, this message translates to:
  /// **'练习结果'**
  String get practiceResultTitle;

  /// No description provided for @practiceResultTotal.
  ///
  /// In zh, this message translates to:
  /// **'总题数'**
  String get practiceResultTotal;

  /// No description provided for @practiceResultCorrect.
  ///
  /// In zh, this message translates to:
  /// **'正确'**
  String get practiceResultCorrect;

  /// No description provided for @practiceResultWrong.
  ///
  /// In zh, this message translates to:
  /// **'错误'**
  String get practiceResultWrong;

  /// No description provided for @practiceResultAccuracy.
  ///
  /// In zh, this message translates to:
  /// **'正确率'**
  String get practiceResultAccuracy;

  /// No description provided for @practiceAgainAction.
  ///
  /// In zh, this message translates to:
  /// **'再练一次'**
  String get practiceAgainAction;

  /// No description provided for @practiceBackHomeAction.
  ///
  /// In zh, this message translates to:
  /// **'返回练习首页'**
  String get practiceBackHomeAction;

  /// No description provided for @practiceNoQuestions.
  ///
  /// In zh, this message translates to:
  /// **'没有生成任何题目'**
  String get practiceNoQuestions;

  /// No description provided for @settingsAccountSectionTitle.
  ///
  /// In zh, this message translates to:
  /// **'账号'**
  String get settingsAccountSectionTitle;

  /// No description provided for @clearSavedCredentialsAction.
  ///
  /// In zh, this message translates to:
  /// **'清除已保存的账号密码'**
  String get clearSavedCredentialsAction;

  /// No description provided for @clearSavedCredentialsConfirmTitle.
  ///
  /// In zh, this message translates to:
  /// **'清除已保存的账号密码'**
  String get clearSavedCredentialsConfirmTitle;

  /// No description provided for @clearSavedCredentialsConfirmMessage.
  ///
  /// In zh, this message translates to:
  /// **'清除后，登录页将不再自动填充账号和密码。'**
  String get clearSavedCredentialsConfirmMessage;

  /// No description provided for @credentialsCleared.
  ///
  /// In zh, this message translates to:
  /// **'已清除保存的账号密码'**
  String get credentialsCleared;

  /// No description provided for @credentialsClearFailed.
  ///
  /// In zh, this message translates to:
  /// **'清除失败，请重试'**
  String get credentialsClearFailed;

  /// No description provided for @changePasswordAction.
  ///
  /// In zh, this message translates to:
  /// **'修改密码'**
  String get changePasswordAction;

  /// No description provided for @passwordChangeRowHint.
  ///
  /// In zh, this message translates to:
  /// **'修改后需要使用新密码重新登录'**
  String get passwordChangeRowHint;

  /// No description provided for @clearSavedCredentialsHint.
  ///
  /// In zh, this message translates to:
  /// **'登录页将不再自动填充账号和密码'**
  String get clearSavedCredentialsHint;

  /// No description provided for @passwordChangePageTitle.
  ///
  /// In zh, this message translates to:
  /// **'修改密码'**
  String get passwordChangePageTitle;

  /// No description provided for @passwordChangeInfo.
  ///
  /// In zh, this message translates to:
  /// **'修改成功后需要使用新密码重新登录；如已开启自动保存密码，保存的密码会同步更新。'**
  String get passwordChangeInfo;

  /// No description provided for @autoSavePasswordLabel.
  ///
  /// In zh, this message translates to:
  /// **'自动保存密码'**
  String get autoSavePasswordLabel;

  /// No description provided for @autoSavePasswordHint.
  ///
  /// In zh, this message translates to:
  /// **'仅保存在本机安全存储；关闭时会清除已保存的密码'**
  String get autoSavePasswordHint;

  /// No description provided for @autoSavePasswordPreferenceFailed.
  ///
  /// In zh, this message translates to:
  /// **'无法保存自动保存密码设置，请重试'**
  String get autoSavePasswordPreferenceFailed;

  /// No description provided for @newPasswordLabel.
  ///
  /// In zh, this message translates to:
  /// **'新密码'**
  String get newPasswordLabel;

  /// No description provided for @newPasswordHint.
  ///
  /// In zh, this message translates to:
  /// **'至少 8 位'**
  String get newPasswordHint;

  /// No description provided for @confirmNewPasswordLabel.
  ///
  /// In zh, this message translates to:
  /// **'确认新密码'**
  String get confirmNewPasswordLabel;

  /// No description provided for @confirmNewPasswordHint.
  ///
  /// In zh, this message translates to:
  /// **'再次输入新密码'**
  String get confirmNewPasswordHint;

  /// No description provided for @validationNewPasswordRequired.
  ///
  /// In zh, this message translates to:
  /// **'请输入新密码'**
  String get validationNewPasswordRequired;

  /// No description provided for @validationPasswordMinLength.
  ///
  /// In zh, this message translates to:
  /// **'密码至少 8 位'**
  String get validationPasswordMinLength;

  /// No description provided for @validationPasswordMismatch.
  ///
  /// In zh, this message translates to:
  /// **'两次输入的密码不一致'**
  String get validationPasswordMismatch;

  /// No description provided for @validationPasswordSameAsOld.
  ///
  /// In zh, this message translates to:
  /// **'新密码不能与原密码相同'**
  String get validationPasswordSameAsOld;

  /// No description provided for @passwordChangeRejected.
  ///
  /// In zh, this message translates to:
  /// **'新密码不符合要求，请检查后重试'**
  String get passwordChangeRejected;

  /// No description provided for @passwordChangedPleaseLogin.
  ///
  /// In zh, this message translates to:
  /// **'密码已修改，请使用新密码重新登录'**
  String get passwordChangedPleaseLogin;

  /// No description provided for @serverProtocolLabel.
  ///
  /// In zh, this message translates to:
  /// **'连接协议'**
  String get serverProtocolLabel;

  /// No description provided for @serverProtocolHttps.
  ///
  /// In zh, this message translates to:
  /// **'HTTPS'**
  String get serverProtocolHttps;

  /// No description provided for @serverProtocolHttp.
  ///
  /// In zh, this message translates to:
  /// **'HTTP'**
  String get serverProtocolHttp;

  /// No description provided for @serverHostSummaryLabel.
  ///
  /// In zh, this message translates to:
  /// **'主机'**
  String get serverHostSummaryLabel;

  /// No description provided for @serverPortSummaryLabel.
  ///
  /// In zh, this message translates to:
  /// **'端口'**
  String get serverPortSummaryLabel;

  /// No description provided for @serverProtocolSummaryLabel.
  ///
  /// In zh, this message translates to:
  /// **'协议'**
  String get serverProtocolSummaryLabel;

  /// No description provided for @serverSettingsPageTitle.
  ///
  /// In zh, this message translates to:
  /// **'服务器设置'**
  String get serverSettingsPageTitle;

  /// No description provided for @serverSettingsPageDescription.
  ///
  /// In zh, this message translates to:
  /// **'配置 NihongoHub 后端地址、端口和连接协议。'**
  String get serverSettingsPageDescription;

  /// No description provided for @changeServerWarning.
  ///
  /// In zh, this message translates to:
  /// **'修改服务器地址后将清除已保存的登录状态（Token），需要重新登录。'**
  String get changeServerWarning;

  /// No description provided for @serverChangedRelogin.
  ///
  /// In zh, this message translates to:
  /// **'服务器地址已修改，登录状态已清除，请重新登录'**
  String get serverChangedRelogin;

  /// No description provided for @featureComingSoon.
  ///
  /// In zh, this message translates to:
  /// **'该功能将在后续版本提供'**
  String get featureComingSoon;

  /// No description provided for @languageSectionTitle.
  ///
  /// In zh, this message translates to:
  /// **'语言'**
  String get languageSectionTitle;

  /// No description provided for @changeLanguageAction.
  ///
  /// In zh, this message translates to:
  /// **'更改语言'**
  String get changeLanguageAction;

  /// No description provided for @languageCurrentHint.
  ///
  /// In zh, this message translates to:
  /// **'当前界面语言'**
  String get languageCurrentHint;

  /// No description provided for @languageChinese.
  ///
  /// In zh, this message translates to:
  /// **'简体中文'**
  String get languageChinese;

  /// No description provided for @languageEnglish.
  ///
  /// In zh, this message translates to:
  /// **'English'**
  String get languageEnglish;

  /// No description provided for @languageJapanese.
  ///
  /// In zh, this message translates to:
  /// **'日本語'**
  String get languageJapanese;

  /// No description provided for @languageSwitchHint.
  ///
  /// In zh, this message translates to:
  /// **'选择后立即生效'**
  String get languageSwitchHint;

  /// No description provided for @storageSectionTitle.
  ///
  /// In zh, this message translates to:
  /// **'存储空间'**
  String get storageSectionTitle;

  /// No description provided for @storageSectionHint.
  ///
  /// In zh, this message translates to:
  /// **'查看和清理日志文件'**
  String get storageSectionHint;

  /// No description provided for @storageSettingsTitle.
  ///
  /// In zh, this message translates to:
  /// **'存储空间'**
  String get storageSettingsTitle;

  /// No description provided for @storageLogsLabel.
  ///
  /// In zh, this message translates to:
  /// **'日志文件'**
  String get storageLogsLabel;

  /// No description provided for @storageTotalSummary.
  ///
  /// In zh, this message translates to:
  /// **'共 {count} 个文件，{size}'**
  String storageTotalSummary(int count, String size);

  /// No description provided for @storageEmptyTitle.
  ///
  /// In zh, this message translates to:
  /// **'暂无日志文件'**
  String get storageEmptyTitle;

  /// No description provided for @storageEmptyDescription.
  ///
  /// In zh, this message translates to:
  /// **'发生 API 或应用错误后，日志会显示在这里。'**
  String get storageEmptyDescription;

  /// No description provided for @storageDeleteAllAction.
  ///
  /// In zh, this message translates to:
  /// **'删除全部'**
  String get storageDeleteAllAction;

  /// No description provided for @storageDeleteFileConfirmTitle.
  ///
  /// In zh, this message translates to:
  /// **'删除日志文件'**
  String get storageDeleteFileConfirmTitle;

  /// No description provided for @storageDeleteFileConfirmMessage.
  ///
  /// In zh, this message translates to:
  /// **'将删除该日志文件，是否继续？'**
  String get storageDeleteFileConfirmMessage;

  /// No description provided for @storageDeleteAllConfirmTitle.
  ///
  /// In zh, this message translates to:
  /// **'删除全部日志'**
  String get storageDeleteAllConfirmTitle;

  /// No description provided for @storageDeleteAllConfirmMessage.
  ///
  /// In zh, this message translates to:
  /// **'将删除所有本地日志文件，是否继续？'**
  String get storageDeleteAllConfirmMessage;

  /// No description provided for @storageDeleted.
  ///
  /// In zh, this message translates to:
  /// **'日志已删除'**
  String get storageDeleted;

  /// No description provided for @storageDeleteFailed.
  ///
  /// In zh, this message translates to:
  /// **'删除日志失败，请重试'**
  String get storageDeleteFailed;

  /// No description provided for @storageScanFailed.
  ///
  /// In zh, this message translates to:
  /// **'扫描日志文件失败'**
  String get storageScanFailed;

  /// No description provided for @storageRefreshAction.
  ///
  /// In zh, this message translates to:
  /// **'刷新'**
  String get storageRefreshAction;

  /// No description provided for @storageExportAction.
  ///
  /// In zh, this message translates to:
  /// **'导出日志'**
  String get storageExportAction;

  /// No description provided for @storageExportAllAction.
  ///
  /// In zh, this message translates to:
  /// **'导出全部'**
  String get storageExportAllAction;

  /// No description provided for @storageExported.
  ///
  /// In zh, this message translates to:
  /// **'日志已导出'**
  String get storageExported;

  /// No description provided for @storageExportDismissed.
  ///
  /// In zh, this message translates to:
  /// **'已取消导出'**
  String get storageExportDismissed;

  /// No description provided for @storageExportFailed.
  ///
  /// In zh, this message translates to:
  /// **'导出日志失败，请重试'**
  String get storageExportFailed;

  /// No description provided for @storageFileMeta.
  ///
  /// In zh, this message translates to:
  /// **'{size} · {time}'**
  String storageFileMeta(String size, String time);

  /// No description provided for @aboutSectionTitle.
  ///
  /// In zh, this message translates to:
  /// **'关于软件'**
  String get aboutSectionTitle;

  /// No description provided for @aboutSectionSummary.
  ///
  /// In zh, this message translates to:
  /// **'版本、版权、许可与协议'**
  String get aboutSectionSummary;

  /// No description provided for @aboutTitle.
  ///
  /// In zh, this message translates to:
  /// **'关于软件'**
  String get aboutTitle;

  /// No description provided for @aboutAppDescription.
  ///
  /// In zh, this message translates to:
  /// **'NihongoHub 日语学习客户端'**
  String get aboutAppDescription;

  /// No description provided for @aboutVersionLabel.
  ///
  /// In zh, this message translates to:
  /// **'版本 {version}'**
  String aboutVersionLabel(String version);

  /// No description provided for @aboutVersionTapHint.
  ///
  /// In zh, this message translates to:
  /// **'连续点击版本号 7 次可开启开发者模式'**
  String get aboutVersionTapHint;

  /// No description provided for @aboutVersionTapProgress.
  ///
  /// In zh, this message translates to:
  /// **'再点击 {count} 次开启开发者模式'**
  String aboutVersionTapProgress(int count);

  /// No description provided for @aboutCopyrightLabel.
  ///
  /// In zh, this message translates to:
  /// **'版权信息'**
  String get aboutCopyrightLabel;

  /// No description provided for @aboutLegalSectionTitle.
  ///
  /// In zh, this message translates to:
  /// **'法律与许可'**
  String get aboutLegalSectionTitle;

  /// No description provided for @aboutOpenSourceLicenses.
  ///
  /// In zh, this message translates to:
  /// **'开源许可'**
  String get aboutOpenSourceLicenses;

  /// No description provided for @aboutOpenSourceLicensesHint.
  ///
  /// In zh, this message translates to:
  /// **'查看第三方软件许可'**
  String get aboutOpenSourceLicensesHint;

  /// No description provided for @aboutUserAgreement.
  ///
  /// In zh, this message translates to:
  /// **'用户协议'**
  String get aboutUserAgreement;

  /// No description provided for @aboutPrivacyPolicy.
  ///
  /// In zh, this message translates to:
  /// **'隐私政策'**
  String get aboutPrivacyPolicy;

  /// No description provided for @aboutDeveloperMode.
  ///
  /// In zh, this message translates to:
  /// **'开发者模式'**
  String get aboutDeveloperMode;

  /// No description provided for @aboutDeveloperModeEnabled.
  ///
  /// In zh, this message translates to:
  /// **'开发者模式已开启'**
  String get aboutDeveloperModeEnabled;

  /// No description provided for @aboutDeveloperModeDisabled.
  ///
  /// In zh, this message translates to:
  /// **'开发者模式已关闭'**
  String get aboutDeveloperModeDisabled;

  /// No description provided for @aboutDisableDeveloperMode.
  ///
  /// In zh, this message translates to:
  /// **'关闭开发者模式'**
  String get aboutDisableDeveloperMode;

  /// No description provided for @aboutSelfTestAction.
  ///
  /// In zh, this message translates to:
  /// **'测试所有内容'**
  String get aboutSelfTestAction;

  /// No description provided for @aboutSelfTestHint.
  ///
  /// In zh, this message translates to:
  /// **'运行 API 与本地功能自检，生成可导出的独立日志'**
  String get aboutSelfTestHint;

  /// No description provided for @aboutDeveloperModeHint.
  ///
  /// In zh, this message translates to:
  /// **'开发者选项'**
  String get aboutDeveloperModeHint;

  /// No description provided for @legalUserAgreementTitle.
  ///
  /// In zh, this message translates to:
  /// **'用户协议'**
  String get legalUserAgreementTitle;

  /// No description provided for @legalPrivacyPolicyTitle.
  ///
  /// In zh, this message translates to:
  /// **'隐私说明'**
  String get legalPrivacyPolicyTitle;

  /// No description provided for @legalDocumentLoadFailed.
  ///
  /// In zh, this message translates to:
  /// **'无法读取协议文件'**
  String get legalDocumentLoadFailed;

  /// No description provided for @selfTestTitle.
  ///
  /// In zh, this message translates to:
  /// **'测试所有内容'**
  String get selfTestTitle;

  /// No description provided for @selfTestDescription.
  ///
  /// In zh, this message translates to:
  /// **'将依次检查服务器、登录、API、练习与手写等模块，并生成独立日志。'**
  String get selfTestDescription;

  /// No description provided for @selfTestWarning.
  ///
  /// In zh, this message translates to:
  /// **'测试会临时创建并删除测试单词本和单词，不会修改现有单词或单词本；不会测试修改密码。请勿在共享设备上导出包含服务器信息的日志。'**
  String get selfTestWarning;

  /// No description provided for @selfTestStartAction.
  ///
  /// In zh, this message translates to:
  /// **'开始测试'**
  String get selfTestStartAction;

  /// No description provided for @selfTestRunning.
  ///
  /// In zh, this message translates to:
  /// **'正在测试…'**
  String get selfTestRunning;

  /// No description provided for @selfTestProgress.
  ///
  /// In zh, this message translates to:
  /// **'已完成 {count} 项'**
  String selfTestProgress(int count);

  /// No description provided for @selfTestResultTitle.
  ///
  /// In zh, this message translates to:
  /// **'测试结果'**
  String get selfTestResultTitle;

  /// No description provided for @selfTestSummary.
  ///
  /// In zh, this message translates to:
  /// **'通过 {passed}，失败 {failed}，跳过 {skipped}'**
  String selfTestSummary(int passed, int failed, int skipped);

  /// No description provided for @selfTestAllPassed.
  ///
  /// In zh, this message translates to:
  /// **'全部通过'**
  String get selfTestAllPassed;

  /// No description provided for @selfTestHasFailures.
  ///
  /// In zh, this message translates to:
  /// **'有失败项'**
  String get selfTestHasFailures;

  /// No description provided for @selfTestExportAction.
  ///
  /// In zh, this message translates to:
  /// **'导出日志'**
  String get selfTestExportAction;

  /// No description provided for @selfTestExportHint.
  ///
  /// In zh, this message translates to:
  /// **'导出成功后会自动删除临时日志文件。'**
  String get selfTestExportHint;

  /// No description provided for @selfTestExported.
  ///
  /// In zh, this message translates to:
  /// **'日志已导出，临时文件已删除'**
  String get selfTestExported;

  /// No description provided for @selfTestExportDismissed.
  ///
  /// In zh, this message translates to:
  /// **'已取消导出，日志仍保留'**
  String get selfTestExportDismissed;

  /// No description provided for @selfTestExportFailed.
  ///
  /// In zh, this message translates to:
  /// **'导出日志失败，请重试'**
  String get selfTestExportFailed;

  /// No description provided for @selfTestNoReport.
  ///
  /// In zh, this message translates to:
  /// **'尚未生成日志'**
  String get selfTestNoReport;

  /// No description provided for @selfTestCredentialsTitle.
  ///
  /// In zh, this message translates to:
  /// **'需要登录'**
  String get selfTestCredentialsTitle;

  /// No description provided for @selfTestCredentialsMessage.
  ///
  /// In zh, this message translates to:
  /// **'当前 Token 不可用。请使用账号密码继续测试，凭据只用于本次测试，不会保存。'**
  String get selfTestCredentialsMessage;

  /// No description provided for @selfTestUsernameLabel.
  ///
  /// In zh, this message translates to:
  /// **'用户名'**
  String get selfTestUsernameLabel;

  /// No description provided for @selfTestUsernameHint.
  ///
  /// In zh, this message translates to:
  /// **'请输入用户名'**
  String get selfTestUsernameHint;

  /// No description provided for @selfTestPasswordLabel.
  ///
  /// In zh, this message translates to:
  /// **'密码'**
  String get selfTestPasswordLabel;

  /// No description provided for @selfTestPasswordHint.
  ///
  /// In zh, this message translates to:
  /// **'请输入密码'**
  String get selfTestPasswordHint;

  /// No description provided for @selfTestContinueAction.
  ///
  /// In zh, this message translates to:
  /// **'继续测试'**
  String get selfTestContinueAction;

  /// No description provided for @selfTestCancelAction.
  ///
  /// In zh, this message translates to:
  /// **'取消'**
  String get selfTestCancelAction;

  /// No description provided for @selfTestCheckPassed.
  ///
  /// In zh, this message translates to:
  /// **'通过'**
  String get selfTestCheckPassed;

  /// No description provided for @selfTestCheckFailed.
  ///
  /// In zh, this message translates to:
  /// **'失败'**
  String get selfTestCheckFailed;

  /// No description provided for @selfTestCheckSkipped.
  ///
  /// In zh, this message translates to:
  /// **'跳过'**
  String get selfTestCheckSkipped;

  /// No description provided for @selfTestAuthFailed.
  ///
  /// In zh, this message translates to:
  /// **'无法获得有效登录状态，API 测试已跳过'**
  String get selfTestAuthFailed;

  /// No description provided for @selfTestStartFailed.
  ///
  /// In zh, this message translates to:
  /// **'测试启动失败，请稍后重试'**
  String get selfTestStartFailed;

  /// No description provided for @selfTestCredentialsInvalid.
  ///
  /// In zh, this message translates to:
  /// **'用户名或密码无效'**
  String get selfTestCredentialsInvalid;

  /// No description provided for @selfTestReportFileLabel.
  ///
  /// In zh, this message translates to:
  /// **'报告文件'**
  String get selfTestReportFileLabel;

  /// No description provided for @selfTestRunAgainAction.
  ///
  /// In zh, this message translates to:
  /// **'重新测试'**
  String get selfTestRunAgainAction;

  /// No description provided for @aboutDeveloperModeRequired.
  ///
  /// In zh, this message translates to:
  /// **'请先在“关于软件”中开启开发者模式'**
  String get aboutDeveloperModeRequired;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'ja', 'zh'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'ja':
      return AppLocalizationsJa();
    case 'zh':
      return AppLocalizationsZh();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
