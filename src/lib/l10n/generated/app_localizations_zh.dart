// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Chinese (`zh`).
class AppLocalizationsZh extends AppLocalizations {
  AppLocalizationsZh([String locale = 'zh']) : super(locale);

  @override
  String get appName => 'NihongoHub';

  @override
  String get copyrightNotice => '© 2026 TsukasaSakuraochi';

  @override
  String get loginSubtitle => '登录以继续你的日语学习';

  @override
  String get serverSettingsSaved => '服务器设置已保存';

  @override
  String get serverSettingsLoadFailed => '读取服务器设置失败，请重试';

  @override
  String get serverSettingsSaveFailed => '保存服务器设置失败，请重试';

  @override
  String get serverRequired => '请先配置服务器地址';

  @override
  String get loginTitle => '账号登录';

  @override
  String get loginDescription => '使用你的 NihongoHub 账号继续';

  @override
  String get usernameLabel => '用户名';

  @override
  String get usernameHint => '请输入用户名';

  @override
  String get passwordLabel => '密码';

  @override
  String get passwordHint => '请输入密码';

  @override
  String get showPasswordTooltip => '显示密码';

  @override
  String get hidePasswordTooltip => '隐藏密码';

  @override
  String get loginButton => '登录';

  @override
  String get loginBlockedByServer => '配置服务器后才能登录';

  @override
  String get storedSessionTitle => '已保存的登录状态';

  @override
  String get storedSessionDescription => '使用上次保存的 Token 继续登录，无需重新输入账号密码。';

  @override
  String get continueWithTokenAction => '继续登录';

  @override
  String get sessionCheckFailedTitle => '无法验证登录状态';

  @override
  String get sessionCheckFailedHint => '可能是服务器问题。你可以重试，或使用账号密码重新登录。';

  @override
  String get serverConfigured => '服务器已配置';

  @override
  String get serverNotConfigured => '服务器未配置';

  @override
  String get serverSettingsHint => '修改地址、端口或连接协议';

  @override
  String get serverSetupHint => '请先填写 NihongoHub 服务器地址';

  @override
  String get settingsAction => '设置';

  @override
  String get goToSettingsAction => '去设置';

  @override
  String get settingsTitle => '设置';

  @override
  String get serverSectionTitle => '服务器';

  @override
  String get serverSectionDescription => '配置 NihongoHub 后端地址，保存后返回登录页';

  @override
  String get serverHostLabel => '服务器地址';

  @override
  String get serverHostHint => '例如 192.168.1.10 或 api.example.com';

  @override
  String get serverPortLabel => '端口';

  @override
  String get serverPortHint => '留空使用默认端口（443 / 80）';

  @override
  String get httpsEnabledHint => '使用加密连接（推荐）';

  @override
  String get httpEnabledHint => '使用明文 HTTP 连接';

  @override
  String get httpWarning => 'HTTP 为明文传输，仅建议在本地或测试环境使用。';

  @override
  String get httpRiskConfirmTitle => '使用 HTTP 连接？';

  @override
  String get httpRiskConfirmMessage =>
      'HTTP 不会加密传输内容，账号、密码和 Token 可能被同一网络中的其他人看到。仅在本地或测试环境使用。';

  @override
  String get httpRiskContinueAction => '仍使用 HTTP';

  @override
  String get finalAddressLabel => '最终地址';

  @override
  String get finalAddressEmpty => '填写服务器地址后显示最终地址';

  @override
  String get saveButton => '保存';

  @override
  String get validationHostRequired => '请输入服务器地址';

  @override
  String get validationHostInvalid => '请输入域名或 IP，不要包含协议、路径或空格';

  @override
  String get validationPortInvalid => '端口需为 1–65535 的整数';

  @override
  String get validationUsernameRequired => '请输入用户名';

  @override
  String get validationPasswordRequired => '请输入密码';

  @override
  String get authErrorNetwork => '无法连接服务器，请检查网络或服务器地址';

  @override
  String get authErrorTimeout => '连接超时，请检查网络或服务器地址';

  @override
  String get authErrorTls => 'HTTPS 证书校验失败；如为本地测试环境，可尝试使用 HTTP';

  @override
  String get authErrorInvalidCredentials => '用户名或密码错误，或账号已被禁用';

  @override
  String get authErrorUnauthorized => '登录状态已失效，请重新登录';

  @override
  String get authErrorBadRequest => '请求内容有误，请检查输入';

  @override
  String get authErrorServer => '服务器暂时不可用，请稍后重试';

  @override
  String get authErrorEndpoint => '服务器未提供预期的接口，请检查服务器地址';

  @override
  String get authErrorInvalidResponse => '服务器返回了无法识别的数据，请检查服务器地址';

  @override
  String get authErrorStorage => '保存登录状态失败，请重试';

  @override
  String get authErrorUnknown => '发生未知错误，请稍后重试';

  @override
  String get restoringSession => '正在恢复登录状态';

  @override
  String get accountUserIdLabel => '用户 ID';

  @override
  String get accountUserTypeLabel => '用户类型';

  @override
  String get accountTokenExpiresLabel => 'Token 有效期至';

  @override
  String get userTypeAdmin => '管理员';

  @override
  String get userTypeUser => '普通用户';

  @override
  String get userTypeUnknown => '未知';

  @override
  String get logoutButton => '退出登录';

  @override
  String get logoutConfirmTitle => '退出登录';

  @override
  String get logoutConfirmMessage => '将清除本地保存的登录状态，下次使用需要重新登录。';

  @override
  String get cancelAction => '取消';

  @override
  String get confirmAction => '确认';

  @override
  String get closeAction => '关闭';

  @override
  String get notebooksTabLabel => '单词本';

  @override
  String get practiceTabLabel => '练习';

  @override
  String get settingsTabLabel => '设置';

  @override
  String get batchSelectAction => '批量选择';

  @override
  String get defaultNotebookTitle => '默认单词本';

  @override
  String get readOnlyLabel => '只读';

  @override
  String get notebooksPageTitle => '单词本';

  @override
  String get newNotebookAction => '新建单词本';

  @override
  String get tagFilterTitle => '标签筛选';

  @override
  String get tagFilterEmptyHint => '加载单词本后会显示已有标签';

  @override
  String get allTagsLabel => '全部';

  @override
  String get tagsLabel => '标签';

  @override
  String get notebookNoteLabel => '备注';

  @override
  String get notebooksEmptyTitle => '还没有单词本';

  @override
  String get notebooksEmptyDescription => '从服务器加载单词本后，它们会显示在这里。';

  @override
  String get notebookWordsSectionTitle => '单词列表';

  @override
  String get notebookWordsEmptyTitle => '该单词本还没有单词';

  @override
  String get notebookWordsEmptyDescription => '点击“添加单词”创建并加入该单词本。';

  @override
  String get virtualNotebookReadOnlyHint =>
      '默认单词本为只读容器，不能修改名称、备注、标签或删除。单词列表会从服务器实时查询；单词本身可编辑，并可添加到其他普通单词本，默认本不能作为添加目标。';

  @override
  String notebooksSelectedCount(int count) {
    return '已选择 $count 项';
  }

  @override
  String get selectAllAction => '全选';

  @override
  String get exitSelectionAction => '退出选择';

  @override
  String get deleteAction => '删除';

  @override
  String get editAction => '编辑';

  @override
  String get editNotebookAction => '编辑单词本';

  @override
  String get moreActionsLabel => '更多操作';

  @override
  String get notebookFilterEmptyTitle => '没有匹配的单词本';

  @override
  String get notebookFilterEmptyDescription => '尝试清除标签筛选。';

  @override
  String get clearFilterAction => '清除筛选';

  @override
  String get notebookDeleteConfirmTitle => '删除单词本';

  @override
  String get notebookDeleteConfirmMessage => '将删除该单词本，是否继续？';

  @override
  String get notebookDeleted => '单词本已删除';

  @override
  String get deleteSelectedNotebooksTitle => '批量删除单词本';

  @override
  String deleteSelectedNotebooksMessage(int count) {
    return '将删除选中的 $count 个单词本，是否继续？';
  }

  @override
  String get notebooksDeleted => '已删除选中的单词本';

  @override
  String get notebookCreateTitle => '新建单词本';

  @override
  String get notebookEditTitle => '编辑单词本';

  @override
  String get notebookFieldsHint => '名称和备注由你填写。';

  @override
  String get notebookNameLabel => '名称';

  @override
  String get notebookNameHint => '例如 N5 单词';

  @override
  String get notebookNoteHint => '可选，用于说明这个单词本';

  @override
  String get notebookNoTagsLabel => '无标签';

  @override
  String get validationNotebookNameRequired => '请输入单词本名称';

  @override
  String get batchDeleteFailedTitle => '部分项目删除失败';

  @override
  String batchDeleteFailedDescription(int count) {
    return '$count 个项目未能删除，请稍后重试。';
  }

  @override
  String batchDeleteFailedItem(int id) {
    return 'ID $id：删除失败';
  }

  @override
  String get batchDeleteFailedUnknownItem => '有项目删除失败';

  @override
  String get retryAction => '重试';

  @override
  String wordsSelectedCount(int count) {
    return '已选择 $count 个单词';
  }

  @override
  String get newWordAction => '新建单词';

  @override
  String get wordGlobalSearchLabel => '全局搜索';

  @override
  String get wordSearchHint => '搜索汉字、假名或释义';

  @override
  String get wordSearchPageTitle => '搜索单词';

  @override
  String get wordSearchAction => '搜索';

  @override
  String get wordSearchInitialHint => '输入关键词后搜索全部单词';

  @override
  String get clearSearchAction => '清除搜索';

  @override
  String get wordGlobalEffectHint => '单词是全局实体；修改或删除会影响所有单词本；添加到其他单词本不会移除当前关联。';

  @override
  String wordPartialLoadWarning(int count) {
    return '部分单词未能加载（$count 项）';
  }

  @override
  String get wordSearchEmptyTitle => '没有匹配的单词';

  @override
  String get wordSearchEmptyDescription => '尝试更换关键词。';

  @override
  String get wordsEmptyTitle => '还没有单词';

  @override
  String get wordsEmptyDescription => '新建第一个单词后，它会显示在这里。';

  @override
  String get wordNotInNotebook => '未加入普通单词本';

  @override
  String get deleteWordConfirmTitle => '删除单词';

  @override
  String get deleteWordConfirmMessage => '该操作会从所有单词本中移除该单词，是否继续？';

  @override
  String get wordDeleted => '单词已删除';

  @override
  String get deleteSelectedWordsTitle => '批量删除单词';

  @override
  String deleteSelectedWordsMessage(int count) {
    return '将从所有单词本中移除选中的 $count 个单词，是否继续？';
  }

  @override
  String get wordsDeleted => '已删除选中的单词';

  @override
  String get batchWordActionsLabel => '批量操作';

  @override
  String batchWordActionsTitle(int count) {
    return '已选择 $count 个单词';
  }

  @override
  String get batchWordActionsHint => '批量操作会逐条执行，并统计成功和失败数量。';

  @override
  String get removeSelectedWordsTitle => '从当前单词本移除';

  @override
  String removeSelectedWordsMessage(int count) {
    return '将把选中的 $count 个单词从当前单词本移除，单词本身不会被删除。';
  }

  @override
  String get batchOperationInProgress => '正在处理，请稍候…';

  @override
  String batchOperationTargetHint(int count) {
    return '将选中的 $count 个单词添加到该单词本';
  }

  @override
  String get batchOperationResultTitle => '批量操作完成';

  @override
  String batchOperationSummary(int success, int failed) {
    return '成功 $success 个，失败 $failed 个';
  }

  @override
  String get batchOperationNoFailures => '全部成功。';

  @override
  String get batchOperationFailuresLabel => '失败详情';

  @override
  String batchOperationFailedItem(String word, int id) {
    return '$word（ID $id）';
  }

  @override
  String get batchOperationSeverityInfo => '提示';

  @override
  String get batchOperationSeverityWarning => '警告';

  @override
  String get batchOperationSeverityError => '错误';

  @override
  String get batchOperationSeverityCritical => '严重';

  @override
  String get wordCreateTitle => '新建单词';

  @override
  String get wordEditTitle => '编辑单词';

  @override
  String get wordDetailTitle => '单词详情';

  @override
  String get wordNotebooksLabel => '所属单词本';

  @override
  String get wordKannjiLabel => '汉字';

  @override
  String get wordKanaLabel => '假名';

  @override
  String get wordAccentLabel => '音调';

  @override
  String get wordMeaningLabel => '释义';

  @override
  String get wordNoteLabel => '备注';

  @override
  String get wordKannjiHint => '例如 食べる';

  @override
  String get wordKanaHint => '例如 たべる';

  @override
  String get wordAccentHint => '数字，可留空';

  @override
  String get wordMeaningHint => '例如 吃';

  @override
  String get wordNoteHint => '可选，留空即可';

  @override
  String get validationKanaRequired => '请输入假名';

  @override
  String get validationMeaningRequired => '请输入释义';

  @override
  String get validationAccentInvalid => '音调需为整数';

  @override
  String get wordCreateGlobalHint => '新建单词不会自动加入普通单词本；它会出现在默认单词本中。';

  @override
  String get wordEditGlobalHint => '修改会影响该单词在所有单词本中的显示。';

  @override
  String get addWordAction => '添加单词';

  @override
  String get wordManagementHint => '长按单词或点击右侧菜单可管理单词；编辑单词内容会影响所有单词本。';

  @override
  String get wordActionsSheetTitle => '单词操作';

  @override
  String get editWordContentAction => '编辑单词内容';

  @override
  String get addToOtherNotebookAction => '添加到其他单词本';

  @override
  String get removeFromCurrentNotebookAction => '从当前单词本移除';

  @override
  String get removeWordFromNotebookTitle => '移除单词';

  @override
  String removeWordFromNotebookMessage(String notebook) {
    return '将把该单词从《$notebook》中移除，单词本身和其他单词本中的关联不会删除。';
  }

  @override
  String get wordRemovedFromNotebook => '已从当前单词本移除';

  @override
  String get addToNotebookSheetTitle => '添加到其他单词本';

  @override
  String get addToNotebookHint => '只新增关联，不会从当前单词本移除。';

  @override
  String get addToNotebookEmptyTitle => '没有可添加的单词本';

  @override
  String get addToNotebookEmptyDescription => '该单词已在所有可用单词本中，或还没有其他普通单词本。';

  @override
  String get wordAssociationRejected => '无法添加：该单词可能已在目标单词本中，或目标单词本不可用。';

  @override
  String wordAddedToNotebook(String notebook) {
    return '已添加到《$notebook》';
  }

  @override
  String get wordAlreadyInNotebook => '该单词已在目标单词本中';

  @override
  String wordCreateAndAddHint(String notebook) {
    return '保存后会创建该单词并加入《$notebook》。单词本身仍是全局实体，可同时属于多个单词本。';
  }

  @override
  String get wordCreatePendingAssociationHint =>
      '单词已创建，但尚未加入单词本；再次点击保存只会重试加入操作。';

  @override
  String get wordCreateLookupPendingHint => '单词可能已创建；再次点击保存会重试查找并加入单词本。';

  @override
  String wordAccentChip(int accent) {
    return '音调 $accent';
  }

  @override
  String get practicePageTitle => '练习';

  @override
  String get practiceIntroTitle => '本地练习';

  @override
  String get practiceIntroDescription => '出题、判分和进度都在本机完成，不会提交到服务器。';

  @override
  String get practiceScopeLabel => '练习范围';

  @override
  String get practiceScopePlaceholder => '选择单词本或单词';

  @override
  String get practiceScopeHint => '可整本选择，也可跨单词本逐词勾选';

  @override
  String practiceScopeWordCount(int count) {
    return '已选 $count 个单词';
  }

  @override
  String get practiceScopeTitle => '选择练习范围';

  @override
  String get practiceScopeEmptyTitle => '还没有单词可选';

  @override
  String get practiceScopeEmptyDescription => '先在单词本中添加单词，再回来选择练习范围。';

  @override
  String get practiceScopeLoadFailed => '加载单词本失败';

  @override
  String get practiceScopeWordsLoadFailed => '加载单词失败';

  @override
  String practiceScopeNotebookWords(int count) {
    return '$count 个单词';
  }

  @override
  String get practiceScopeSelectNotebook => '整本选择';

  @override
  String get practiceScopeDeselectNotebook => '取消整本';

  @override
  String get practiceScopeExpandTooltip => '展开或收起单词';

  @override
  String practiceScopeSelectedCount(int count) {
    return '已选 $count 个单词';
  }

  @override
  String get practiceScopeApplyAction => '使用所选单词';

  @override
  String get practiceScopeClearAction => '清空';

  @override
  String get practiceScopeDefaultNotebookHint => '包含全部单词';

  @override
  String get practiceDirectionLabel => '练习方向';

  @override
  String get practiceDirectionKanaKanji => '假名-汉字';

  @override
  String get practiceDirectionMeaningKana => '释义-假名';

  @override
  String get practiceDirectionKanaKanjiHint => '看汉字写假名，或看假名写汉字（输入题）';

  @override
  String get practiceDirectionMeaningKanaHint => '看假名选释义，或看释义选假名（选择题）';

  @override
  String get practiceDirectionNeedsKanji => '该方向需要所选单词中至少一个有汉字';

  @override
  String get practiceCountLabel => '题目数量';

  @override
  String get practiceCountAll => '全部';

  @override
  String practiceCountAvailable(int count) {
    return '可用 $count 个单词';
  }

  @override
  String get practiceNoEligibleWords => '所选单词中没有可以用于该方向的题目';

  @override
  String get practiceExcludeNoKanjiTitle => '部分单词无法使用';

  @override
  String practiceExcludeNoKanjiMessage(int count) {
    return '所选单词中有 $count 个没有汉字，不会进入“假名-汉字”方向的题目。';
  }

  @override
  String get practiceContinueAction => '继续练习';

  @override
  String get startPracticeAction => '开始练习';

  @override
  String get practiceExitConfirmTitle => '退出练习';

  @override
  String get practiceExitConfirmMessage => '当前练习进度将不会保存，确定退出吗？';

  @override
  String practiceProgressLabel(int current, int total) {
    return '第 $current / $total 题';
  }

  @override
  String get practicePromptKanjiToKana => '写出假名和音拍';

  @override
  String get practicePromptKanaToKanji => '写出汉字';

  @override
  String get practicePromptKanaToMeaning => '选择正确的释义';

  @override
  String get practicePromptMeaningToKana => '选择正确的假名和音拍';

  @override
  String get practiceKanaLabel => '假名';

  @override
  String get practiceAccentLabel => '音拍';

  @override
  String get practiceAccentHint => '可留空';

  @override
  String get practiceAccentTapHint => '点击输入音拍';

  @override
  String get practiceAccentKeyboardTitle => '输入音拍';

  @override
  String get practiceAccentInputHint => '输入数字，可留空';

  @override
  String get practiceAccentClearAction => '清空';

  @override
  String get practiceKanjiLabel => '汉字';

  @override
  String get practiceInputModeKeyboard => '键盘';

  @override
  String get practiceInputModeHandwriting => '手写';

  @override
  String get practiceKanaModeHiragana => 'あ';

  @override
  String get practiceKanaModeKatakana => 'ア';

  @override
  String get practiceSwitchKanaScriptTooltip => '切换平假名/片假名';

  @override
  String get practiceLongVowelKey => 'ー';

  @override
  String get practiceHandwritingHint => '在下方区域书写';

  @override
  String get practiceHandwritingOverlayTitle => '手写';

  @override
  String get practiceHandwritingCandidates => '识别结果';

  @override
  String get practiceHandwritingNoCandidates => '没有识别到内容，请重试';

  @override
  String get practiceHandwritingClear => '清除笔迹';

  @override
  String get practiceHandwritingRecognize => '识别';

  @override
  String get practiceHandwritingModelDownload => '下载手写识别模型';

  @override
  String get practiceHandwritingModelDownloading => '正在下载模型…';

  @override
  String get practiceHandwritingModelHint => '首次使用手写需要下载日语识别模型。';

  @override
  String get practiceHandwritingUnavailable => '手写暂不可用，请使用键盘输入';

  @override
  String get practiceHandwritingUseKeyboard => '改用键盘';

  @override
  String get practiceSubmitAction => '提交';

  @override
  String get practiceConfirmAction => '确定';

  @override
  String get practiceNextAction => '下一题';

  @override
  String get practiceCorrectLabel => '回答正确';

  @override
  String get practiceWrongLabel => '回答错误';

  @override
  String get practiceYourAnswerLabel => '你的答案';

  @override
  String get practiceCorrectAnswerLabel => '正确答案';

  @override
  String get practiceResultTitle => '练习结果';

  @override
  String get practiceResultTotal => '总题数';

  @override
  String get practiceResultCorrect => '正确';

  @override
  String get practiceResultWrong => '错误';

  @override
  String get practiceResultAccuracy => '正确率';

  @override
  String get practiceAgainAction => '再练一次';

  @override
  String get practiceBackHomeAction => '返回练习首页';

  @override
  String get practiceNoQuestions => '没有生成任何题目';

  @override
  String get settingsAccountSectionTitle => '账号';

  @override
  String get clearSavedCredentialsAction => '清除已保存的账号密码';

  @override
  String get clearSavedCredentialsConfirmTitle => '清除已保存的账号密码';

  @override
  String get clearSavedCredentialsConfirmMessage => '清除后，登录页将不再自动填充账号和密码。';

  @override
  String get credentialsCleared => '已清除保存的账号密码';

  @override
  String get credentialsClearFailed => '清除失败，请重试';

  @override
  String get changePasswordAction => '修改密码';

  @override
  String get passwordChangeRowHint => '修改后需要使用新密码重新登录';

  @override
  String get clearSavedCredentialsHint => '登录页将不再自动填充账号和密码';

  @override
  String get passwordChangePageTitle => '修改密码';

  @override
  String get passwordChangeInfo => '修改成功后需要使用新密码重新登录；如已开启自动保存密码，保存的密码会同步更新。';

  @override
  String get autoSavePasswordLabel => '自动保存密码';

  @override
  String get autoSavePasswordHint => '仅保存在本机安全存储；关闭时会清除已保存的密码';

  @override
  String get autoSavePasswordPreferenceFailed => '无法保存自动保存密码设置，请重试';

  @override
  String get newPasswordLabel => '新密码';

  @override
  String get newPasswordHint => '至少 8 位';

  @override
  String get confirmNewPasswordLabel => '确认新密码';

  @override
  String get confirmNewPasswordHint => '再次输入新密码';

  @override
  String get validationNewPasswordRequired => '请输入新密码';

  @override
  String get validationPasswordMinLength => '密码至少 8 位';

  @override
  String get validationPasswordMismatch => '两次输入的密码不一致';

  @override
  String get validationPasswordSameAsOld => '新密码不能与原密码相同';

  @override
  String get passwordChangeRejected => '新密码不符合要求，请检查后重试';

  @override
  String get passwordChangedPleaseLogin => '密码已修改，请使用新密码重新登录';

  @override
  String get serverProtocolLabel => '连接协议';

  @override
  String get serverProtocolHttps => 'HTTPS';

  @override
  String get serverProtocolHttp => 'HTTP';

  @override
  String get serverHostSummaryLabel => '主机';

  @override
  String get serverPortSummaryLabel => '端口';

  @override
  String get serverProtocolSummaryLabel => '协议';

  @override
  String get serverSettingsPageTitle => '服务器设置';

  @override
  String get serverSettingsPageDescription => '配置 NihongoHub 后端地址、端口和连接协议。';

  @override
  String get changeServerWarning => '修改服务器地址后将清除已保存的登录状态（Token），需要重新登录。';

  @override
  String get serverChangedRelogin => '服务器地址已修改，登录状态已清除，请重新登录';

  @override
  String get featureComingSoon => '该功能将在后续版本提供';

  @override
  String get languageSectionTitle => '语言';

  @override
  String get changeLanguageAction => '更改语言';

  @override
  String get languageCurrentHint => '当前界面语言';

  @override
  String get languageChinese => '简体中文';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageJapanese => '日本語';

  @override
  String get languageSwitchHint => '选择后立即生效';

  @override
  String get storageSectionTitle => '存储空间';

  @override
  String get storageSectionHint => '查看和清理日志文件';

  @override
  String get storageSettingsTitle => '存储空间';

  @override
  String get storageLogsLabel => '日志文件';

  @override
  String storageTotalSummary(int count, String size) {
    return '共 $count 个文件，$size';
  }

  @override
  String get storageEmptyTitle => '暂无日志文件';

  @override
  String get storageEmptyDescription => '发生 API 或应用错误后，日志会显示在这里。';

  @override
  String get storageDeleteAllAction => '删除全部';

  @override
  String get storageDeleteFileConfirmTitle => '删除日志文件';

  @override
  String get storageDeleteFileConfirmMessage => '将删除该日志文件，是否继续？';

  @override
  String get storageDeleteAllConfirmTitle => '删除全部日志';

  @override
  String get storageDeleteAllConfirmMessage => '将删除所有本地日志文件，是否继续？';

  @override
  String get storageDeleted => '日志已删除';

  @override
  String get storageDeleteFailed => '删除日志失败，请重试';

  @override
  String get storageScanFailed => '扫描日志文件失败';

  @override
  String get storageRefreshAction => '刷新';

  @override
  String get storageExportAction => '导出日志';

  @override
  String get storageExportAllAction => '导出全部';

  @override
  String get storageExported => '日志已导出';

  @override
  String get storageExportDismissed => '已取消导出';

  @override
  String get storageExportFailed => '导出日志失败，请重试';

  @override
  String storageFileMeta(String size, String time) {
    return '$size · $time';
  }

  @override
  String get aboutSectionTitle => '关于软件';

  @override
  String get aboutSectionSummary => '版本、版权、许可与协议';

  @override
  String get aboutTitle => '关于软件';

  @override
  String get aboutAppDescription => 'NihongoHub 日语学习客户端';

  @override
  String aboutVersionLabel(String version) {
    return '版本 $version';
  }

  @override
  String get aboutVersionTapHint => '连续点击版本号 7 次可开启开发者模式';

  @override
  String aboutVersionTapProgress(int count) {
    return '再点击 $count 次开启开发者模式';
  }

  @override
  String get aboutCopyrightLabel => '版权信息';

  @override
  String get aboutLegalSectionTitle => '法律与许可';

  @override
  String get aboutOpenSourceLicenses => '开源许可';

  @override
  String get aboutOpenSourceLicensesHint => '查看第三方软件许可';

  @override
  String get aboutUserAgreement => '用户协议';

  @override
  String get aboutPrivacyPolicy => '隐私政策';

  @override
  String get aboutDeveloperMode => '开发者模式';

  @override
  String get aboutDeveloperModeEnabled => '开发者模式已开启';

  @override
  String get aboutDeveloperModeDisabled => '开发者模式已关闭';

  @override
  String get aboutDisableDeveloperMode => '关闭开发者模式';

  @override
  String get aboutSelfTestAction => '测试所有内容';

  @override
  String get aboutSelfTestHint => '运行 API 与本地功能自检，生成可导出的独立日志';

  @override
  String get aboutDeveloperModeHint => '开发者选项';

  @override
  String get legalUserAgreementTitle => '用户协议';

  @override
  String get legalPrivacyPolicyTitle => '隐私说明';

  @override
  String get legalDocumentLoadFailed => '无法读取协议文件';

  @override
  String get selfTestTitle => '测试所有内容';

  @override
  String get selfTestDescription => '将依次检查服务器、登录、API、练习与手写等模块，并生成独立日志。';

  @override
  String get selfTestWarning =>
      '测试会临时创建并删除测试单词本和单词，不会修改现有单词或单词本；不会测试修改密码。请勿在共享设备上导出包含服务器信息的日志。';

  @override
  String get selfTestStartAction => '开始测试';

  @override
  String get selfTestRunning => '正在测试…';

  @override
  String selfTestProgress(int count) {
    return '已完成 $count 项';
  }

  @override
  String get selfTestResultTitle => '测试结果';

  @override
  String selfTestSummary(int passed, int failed, int skipped) {
    return '通过 $passed，失败 $failed，跳过 $skipped';
  }

  @override
  String get selfTestAllPassed => '全部通过';

  @override
  String get selfTestHasFailures => '有失败项';

  @override
  String get selfTestExportAction => '导出日志';

  @override
  String get selfTestExportHint => '导出成功后会自动删除临时日志文件。';

  @override
  String get selfTestExported => '日志已导出，临时文件已删除';

  @override
  String get selfTestExportDismissed => '已取消导出，日志仍保留';

  @override
  String get selfTestExportFailed => '导出日志失败，请重试';

  @override
  String get selfTestNoReport => '尚未生成日志';

  @override
  String get selfTestCredentialsTitle => '需要登录';

  @override
  String get selfTestCredentialsMessage =>
      '当前 Token 不可用。请使用账号密码继续测试，凭据只用于本次测试，不会保存。';

  @override
  String get selfTestUsernameLabel => '用户名';

  @override
  String get selfTestUsernameHint => '请输入用户名';

  @override
  String get selfTestPasswordLabel => '密码';

  @override
  String get selfTestPasswordHint => '请输入密码';

  @override
  String get selfTestContinueAction => '继续测试';

  @override
  String get selfTestCancelAction => '取消';

  @override
  String get selfTestCheckPassed => '通过';

  @override
  String get selfTestCheckFailed => '失败';

  @override
  String get selfTestCheckSkipped => '跳过';

  @override
  String get selfTestAuthFailed => '无法获得有效登录状态，API 测试已跳过';

  @override
  String get selfTestStartFailed => '测试启动失败，请稍后重试';

  @override
  String get selfTestCredentialsInvalid => '用户名或密码无效';

  @override
  String get selfTestReportFileLabel => '报告文件';

  @override
  String get selfTestRunAgainAction => '重新测试';

  @override
  String get aboutDeveloperModeRequired => '请先在“关于软件”中开启开发者模式';
}
