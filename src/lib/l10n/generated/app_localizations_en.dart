// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'NihongoHub';

  @override
  String get copyrightNotice => '© 2026 TsukasaSakuraochi';

  @override
  String get loginSubtitle => 'Sign in to continue learning Japanese';

  @override
  String get serverSettingsSaved => 'Server settings saved';

  @override
  String get serverSettingsLoadFailed =>
      'Couldn\'t load server settings. Please try again.';

  @override
  String get serverSettingsSaveFailed =>
      'Couldn\'t save server settings. Please try again.';

  @override
  String get serverRequired => 'Set up a server address first';

  @override
  String get loginTitle => 'Sign in';

  @override
  String get loginDescription => 'Continue with your NihongoHub account';

  @override
  String get usernameLabel => 'Username';

  @override
  String get usernameHint => 'Enter your username';

  @override
  String get passwordLabel => 'Password';

  @override
  String get passwordHint => 'Enter your password';

  @override
  String get showPasswordTooltip => 'Show password';

  @override
  String get hidePasswordTooltip => 'Hide password';

  @override
  String get loginButton => 'Sign in';

  @override
  String get loginBlockedByServer => 'Set up a server before signing in';

  @override
  String get storedSessionTitle => 'Saved session';

  @override
  String get storedSessionDescription =>
      'Continue with the token saved last time. You don\'t need to enter your username and password again.';

  @override
  String get continueWithTokenAction => 'Continue';

  @override
  String get sessionCheckFailedTitle => 'Couldn\'t verify your sign-in';

  @override
  String get sessionCheckFailedHint =>
      'This may be a server problem. Try again, or sign in with your username and password.';

  @override
  String get serverConfigured => 'Server configured';

  @override
  String get serverNotConfigured => 'Server not configured';

  @override
  String get serverSettingsHint =>
      'Change the address, port, or connection protocol';

  @override
  String get serverSetupHint => 'Enter your NihongoHub server address first';

  @override
  String get settingsAction => 'Settings';

  @override
  String get goToSettingsAction => 'Go to settings';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get serverSectionTitle => 'Server';

  @override
  String get serverSectionDescription =>
      'Set the NihongoHub backend address. You\'ll return to the sign-in page after saving.';

  @override
  String get serverHostLabel => 'Server address';

  @override
  String get serverHostHint => 'For example, 192.168.1.10 or api.example.com';

  @override
  String get serverPortLabel => 'Port';

  @override
  String get serverPortHint => 'Leave empty to use the default port (443 / 80)';

  @override
  String get httpsEnabledHint => 'Use an encrypted connection (recommended)';

  @override
  String get httpEnabledHint => 'Use an unencrypted HTTP connection';

  @override
  String get httpWarning =>
      'HTTP sends data without encryption. Use it only locally or in a test environment.';

  @override
  String get httpRiskConfirmTitle => 'Use an HTTP connection?';

  @override
  String get httpRiskConfirmMessage =>
      'HTTP does not encrypt traffic. Your username, password, and token could be seen by others on the same network. Use it only locally or in a test environment.';

  @override
  String get httpRiskContinueAction => 'Use HTTP anyway';

  @override
  String get finalAddressLabel => 'Final address';

  @override
  String get finalAddressEmpty =>
      'Enter a server address to see the final address';

  @override
  String get saveButton => 'Save';

  @override
  String get validationHostRequired => 'Enter a server address';

  @override
  String get validationHostInvalid =>
      'Enter a domain or IP address without a protocol, path, or spaces';

  @override
  String get validationPortInvalid =>
      'Port must be a whole number from 1 to 65535';

  @override
  String get validationUsernameRequired => 'Enter your username';

  @override
  String get validationPasswordRequired => 'Enter your password';

  @override
  String get authErrorNetwork =>
      'Couldn\'t connect to the server. Check your network and the server address.';

  @override
  String get authErrorTimeout =>
      'Connection timed out. Check your network and the server address.';

  @override
  String get authErrorTls =>
      'Couldn\'t verify the HTTPS certificate. If this is a local test environment, try HTTP.';

  @override
  String get authErrorInvalidCredentials =>
      'Incorrect username or password, or the account is disabled';

  @override
  String get authErrorUnauthorized =>
      'Your session has expired. Please sign in again.';

  @override
  String get authErrorBadRequest =>
      'The request was invalid. Check your input.';

  @override
  String get authErrorServer =>
      'The server is temporarily unavailable. Please try again later.';

  @override
  String get authErrorEndpoint =>
      'The server doesn\'t provide the expected API. Check the server address.';

  @override
  String get authErrorInvalidResponse =>
      'The server returned data the app couldn\'t read. Check the server address.';

  @override
  String get authErrorStorage =>
      'Couldn\'t save your sign-in. Please try again.';

  @override
  String get authErrorUnknown =>
      'Something went wrong. Please try again later.';

  @override
  String get restoringSession => 'Restoring your session';

  @override
  String get accountUserIdLabel => 'User ID';

  @override
  String get accountUserTypeLabel => 'User type';

  @override
  String get accountTokenExpiresLabel => 'Token expires';

  @override
  String get userTypeAdmin => 'Admin';

  @override
  String get userTypeUser => 'Regular user';

  @override
  String get userTypeUnknown => 'Unknown';

  @override
  String get logoutButton => 'Sign out';

  @override
  String get logoutConfirmTitle => 'Sign out';

  @override
  String get logoutConfirmMessage =>
      'This will clear the saved session on this device. You\'ll need to sign in again next time.';

  @override
  String get cancelAction => 'Cancel';

  @override
  String get confirmAction => 'Confirm';

  @override
  String get closeAction => 'Close';

  @override
  String get notebooksTabLabel => 'Notebooks';

  @override
  String get practiceTabLabel => 'Practice';

  @override
  String get settingsTabLabel => 'Settings';

  @override
  String get batchSelectAction => 'Select';

  @override
  String get defaultNotebookTitle => 'Default notebook';

  @override
  String get readOnlyLabel => 'Read-only';

  @override
  String get notebooksPageTitle => 'Notebooks';

  @override
  String get newNotebookAction => 'New notebook';

  @override
  String get tagFilterTitle => 'Filter by tag';

  @override
  String get tagFilterEmptyHint => 'Tags will appear after notebooks load';

  @override
  String get allTagsLabel => 'All';

  @override
  String get tagsLabel => 'Tags';

  @override
  String get notebookNoteLabel => 'Note';

  @override
  String get notebooksEmptyTitle => 'No notebooks yet';

  @override
  String get notebooksEmptyDescription =>
      'Notebooks will appear here after they load from the server.';

  @override
  String get notebookWordsSectionTitle => 'Words';

  @override
  String get notebookWordsEmptyTitle => 'This notebook has no words yet';

  @override
  String get notebookWordsEmptyDescription =>
      'Tap \"Add word\" to create a word and add it to this notebook.';

  @override
  String get virtualNotebookReadOnlyHint =>
      'The default notebook is a read-only container. You can\'t change its name, note, tags, or delete it. Its word list is fetched from the server. Words themselves can be edited and added to other regular notebooks, but the default notebook can\'t be an add target.';

  @override
  String notebooksSelectedCount(int count) {
    return '$count selected';
  }

  @override
  String get selectAllAction => 'Select all';

  @override
  String get exitSelectionAction => 'Exit selection';

  @override
  String get deleteAction => 'Delete';

  @override
  String get editAction => 'Edit';

  @override
  String get editNotebookAction => 'Edit notebook';

  @override
  String get moreActionsLabel => 'More actions';

  @override
  String get notebookFilterEmptyTitle => 'No matching notebooks';

  @override
  String get notebookFilterEmptyDescription => 'Try clearing the tag filter.';

  @override
  String get clearFilterAction => 'Clear filter';

  @override
  String get notebookDeleteConfirmTitle => 'Delete notebook';

  @override
  String get notebookDeleteConfirmMessage => 'Delete this notebook?';

  @override
  String get notebookDeleted => 'Notebook deleted';

  @override
  String get deleteSelectedNotebooksTitle => 'Delete notebooks';

  @override
  String deleteSelectedNotebooksMessage(int count) {
    return 'Delete the $count selected notebooks?';
  }

  @override
  String get notebooksDeleted => 'Selected notebooks deleted';

  @override
  String get notebookCreateTitle => 'New notebook';

  @override
  String get notebookEditTitle => 'Edit notebook';

  @override
  String get notebookFieldsHint => 'Enter a name and note.';

  @override
  String get notebookNameLabel => 'Name';

  @override
  String get notebookNameHint => 'For example, N5 words';

  @override
  String get notebookNoteHint => 'Optional: describe this notebook';

  @override
  String get notebookNoTagsLabel => 'No tags';

  @override
  String get validationNotebookNameRequired => 'Enter a notebook name';

  @override
  String get batchDeleteFailedTitle => 'Some items weren\'t deleted';

  @override
  String batchDeleteFailedDescription(int count) {
    return '$count items couldn\'t be deleted. Please try again later.';
  }

  @override
  String batchDeleteFailedItem(int id) {
    return 'ID $id: couldn\'t delete';
  }

  @override
  String get batchDeleteFailedUnknownItem => 'An item couldn\'t be deleted';

  @override
  String get retryAction => 'Retry';

  @override
  String wordsSelectedCount(int count) {
    return '$count words selected';
  }

  @override
  String get newWordAction => 'New word';

  @override
  String get wordGlobalSearchLabel => 'Search all words';

  @override
  String get wordSearchHint => 'Search kanji, kana, or meaning';

  @override
  String get wordSearchPageTitle => 'Search words';

  @override
  String get wordSearchAction => 'Search';

  @override
  String get wordSearchInitialHint => 'Enter a keyword to search all words';

  @override
  String get clearSearchAction => 'Clear search';

  @override
  String get wordGlobalEffectHint =>
      'Words are shared across the app. Editing or deleting a word affects every notebook. Adding it to another notebook won\'t remove its current link.';

  @override
  String wordPartialLoadWarning(int count) {
    return 'Some words couldn\'t load ($count)';
  }

  @override
  String get wordSearchEmptyTitle => 'No matching words';

  @override
  String get wordSearchEmptyDescription => 'Try a different keyword.';

  @override
  String get wordsEmptyTitle => 'No words yet';

  @override
  String get wordsEmptyDescription =>
      'Your new word will appear here after you create it.';

  @override
  String get wordNotInNotebook => 'Not in a regular notebook';

  @override
  String get deleteWordConfirmTitle => 'Delete word';

  @override
  String get deleteWordConfirmMessage =>
      'This will remove the word from every notebook. Continue?';

  @override
  String get wordDeleted => 'Word deleted';

  @override
  String get deleteSelectedWordsTitle => 'Delete words';

  @override
  String deleteSelectedWordsMessage(int count) {
    return 'Remove the $count selected words from every notebook?';
  }

  @override
  String get wordsDeleted => 'Selected words deleted';

  @override
  String get batchWordActionsLabel => 'Batch actions';

  @override
  String batchWordActionsTitle(int count) {
    return '$count words selected';
  }

  @override
  String get batchWordActionsHint =>
      'Batch actions run one at a time and count successes and failures.';

  @override
  String get removeSelectedWordsTitle => 'Remove from this notebook';

  @override
  String removeSelectedWordsMessage(int count) {
    return 'Remove the $count selected words from this notebook? The words themselves won\'t be deleted.';
  }

  @override
  String get batchOperationInProgress => 'Working… please wait';

  @override
  String batchOperationTargetHint(int count) {
    return 'Add the $count selected words to this notebook';
  }

  @override
  String get batchOperationResultTitle => 'Batch action complete';

  @override
  String batchOperationSummary(int success, int failed) {
    return '$success succeeded, $failed failed';
  }

  @override
  String get batchOperationNoFailures => 'All succeeded.';

  @override
  String get batchOperationFailuresLabel => 'Failure details';

  @override
  String batchOperationFailedItem(String word, int id) {
    return '$word (ID $id)';
  }

  @override
  String get batchOperationSeverityInfo => 'Info';

  @override
  String get batchOperationSeverityWarning => 'Warning';

  @override
  String get batchOperationSeverityError => 'Error';

  @override
  String get batchOperationSeverityCritical => 'Critical';

  @override
  String get wordCreateTitle => 'New word';

  @override
  String get wordEditTitle => 'Edit word';

  @override
  String get wordDetailTitle => 'Word details';

  @override
  String get wordNotebooksLabel => 'Notebooks';

  @override
  String get wordKannjiLabel => 'Kanji';

  @override
  String get wordKanaLabel => 'Kana';

  @override
  String get wordAccentLabel => 'Pitch accent';

  @override
  String get wordMeaningLabel => 'Meaning';

  @override
  String get wordNoteLabel => 'Note';

  @override
  String get wordKannjiHint => 'For example, 食べる';

  @override
  String get wordKanaHint => 'For example, たべる';

  @override
  String get wordAccentHint => 'Number, can be empty';

  @override
  String get wordMeaningHint => 'For example, to eat';

  @override
  String get wordNoteHint => 'Optional; leave empty if you like';

  @override
  String get validationKanaRequired => 'Enter kana';

  @override
  String get validationMeaningRequired => 'Enter a meaning';

  @override
  String get validationAccentInvalid => 'Pitch accent must be a whole number';

  @override
  String get wordCreateGlobalHint =>
      'A new word isn\'t added to a regular notebook automatically. It will appear in the default notebook.';

  @override
  String get wordEditGlobalHint =>
      'Changes affect how this word appears in every notebook.';

  @override
  String get addWordAction => 'Add word';

  @override
  String get wordManagementHint =>
      'Long-press a word or tap its menu to manage it. Editing a word affects every notebook.';

  @override
  String get wordActionsSheetTitle => 'Word actions';

  @override
  String get editWordContentAction => 'Edit word';

  @override
  String get addToOtherNotebookAction => 'Add to another notebook';

  @override
  String get removeFromCurrentNotebookAction => 'Remove from this notebook';

  @override
  String get removeWordFromNotebookTitle => 'Remove word';

  @override
  String removeWordFromNotebookMessage(String notebook) {
    return 'Remove this word from \"$notebook\"? The word itself and its links in other notebooks won\'t be deleted.';
  }

  @override
  String get wordRemovedFromNotebook => 'Removed from this notebook';

  @override
  String get addToNotebookSheetTitle => 'Add to another notebook';

  @override
  String get addToNotebookHint =>
      'This only adds a link and won\'t remove the word from its current notebook.';

  @override
  String get addToNotebookEmptyTitle => 'No notebooks to add to';

  @override
  String get addToNotebookEmptyDescription =>
      'This word is already in every available notebook, or there are no other regular notebooks.';

  @override
  String get wordAssociationRejected =>
      'Couldn\'t add the word. It may already be in the target notebook, or the notebook isn\'t available.';

  @override
  String wordAddedToNotebook(String notebook) {
    return 'Added to \"$notebook\"';
  }

  @override
  String get wordAlreadyInNotebook =>
      'This word is already in the target notebook';

  @override
  String wordCreateAndAddHint(String notebook) {
    return 'When you save, the word will be created and added to \"$notebook\". The word is still shared and can belong to several notebooks.';
  }

  @override
  String get wordCreatePendingAssociationHint =>
      'The word was created but hasn\'t been added to the notebook yet. Tap Save again to retry adding it.';

  @override
  String get wordCreateLookupPendingHint =>
      'The word may have been created. Tap Save again to retry finding and adding it to the notebook.';

  @override
  String wordAccentChip(int accent) {
    return 'Pitch accent $accent';
  }

  @override
  String get practicePageTitle => 'Practice';

  @override
  String get practiceIntroTitle => 'Practice on this device';

  @override
  String get practiceIntroDescription =>
      'Questions, grading, and progress all happen on this device. Nothing is sent to the server.';

  @override
  String get practiceScopeLabel => 'Practice words';

  @override
  String get practiceScopePlaceholder => 'Choose notebooks or words';

  @override
  String get practiceScopeHint =>
      'Choose whole notebooks or pick words across notebooks';

  @override
  String practiceScopeWordCount(int count) {
    return '$count words selected';
  }

  @override
  String get practiceScopeTitle => 'Choose words to practice';

  @override
  String get practiceScopeEmptyTitle => 'No words to choose yet';

  @override
  String get practiceScopeEmptyDescription =>
      'Add words to a notebook first, then come back to choose what to practice.';

  @override
  String get practiceScopeLoadFailed => 'Couldn\'t load notebooks';

  @override
  String get practiceScopeWordsLoadFailed => 'Couldn\'t load words';

  @override
  String practiceScopeNotebookWords(int count) {
    return '$count words';
  }

  @override
  String get practiceScopeSelectNotebook => 'Select all';

  @override
  String get practiceScopeDeselectNotebook => 'Deselect all';

  @override
  String get practiceScopeExpandTooltip => 'Show or hide words';

  @override
  String practiceScopeSelectedCount(int count) {
    return '$count words selected';
  }

  @override
  String get practiceScopeApplyAction => 'Use selected words';

  @override
  String get practiceScopeClearAction => 'Clear';

  @override
  String get practiceScopeDefaultNotebookHint => 'Includes all words';

  @override
  String get practiceDirectionLabel => 'Practice mode';

  @override
  String get practiceDirectionKanaKanji => 'Kana ↔ Kanji';

  @override
  String get practiceDirectionMeaningKana => 'Meaning ↔ Kana';

  @override
  String get practiceDirectionKanaKanjiHint =>
      'See kanji and write kana, or see kana and write kanji (typing)';

  @override
  String get practiceDirectionMeaningKanaHint =>
      'See kana and choose the meaning, or see the meaning and choose kana (multiple choice)';

  @override
  String get practiceDirectionNeedsKanji =>
      'This mode needs at least one selected word with kanji';

  @override
  String get practiceCountLabel => 'Number of questions';

  @override
  String get practiceCountAll => 'All';

  @override
  String practiceCountAvailable(int count) {
    return '$count words available';
  }

  @override
  String get practiceNoEligibleWords =>
      'None of the selected words can be used in this mode';

  @override
  String get practiceExcludeNoKanjiTitle => 'Some words can\'t be used';

  @override
  String practiceExcludeNoKanjiMessage(int count) {
    return '$count selected words have no kanji and won\'t be used in Kana ↔ Kanji mode.';
  }

  @override
  String get practiceContinueAction => 'Continue';

  @override
  String get startPracticeAction => 'Start practice';

  @override
  String get practiceExitConfirmTitle => 'Leave practice';

  @override
  String get practiceExitConfirmMessage =>
      'Your current progress won\'t be saved. Leave anyway?';

  @override
  String practiceProgressLabel(int current, int total) {
    return 'Question $current of $total';
  }

  @override
  String get practicePromptKanjiToKana => 'Write the kana and pitch accent';

  @override
  String get practicePromptKanaToKanji => 'Write the kanji';

  @override
  String get practicePromptKanaToMeaning => 'Choose the correct meaning';

  @override
  String get practicePromptMeaningToKana =>
      'Choose the correct kana and pitch accent';

  @override
  String get practiceKanaLabel => 'Kana';

  @override
  String get practiceAccentLabel => 'Pitch accent';

  @override
  String get practiceAccentHint => 'Optional';

  @override
  String get practiceAccentTapHint => 'Tap to enter the pitch accent';

  @override
  String get practiceAccentKeyboardTitle => 'Enter pitch accent';

  @override
  String get practiceAccentInputHint => 'Enter a number, or leave it empty';

  @override
  String get practiceAccentClearAction => 'Clear';

  @override
  String get practiceKanjiLabel => 'Kanji';

  @override
  String get practiceInputModeKeyboard => 'Keyboard';

  @override
  String get practiceInputModeHandwriting => 'Handwriting';

  @override
  String get practiceKanaModeHiragana => 'あ';

  @override
  String get practiceKanaModeKatakana => 'ア';

  @override
  String get practiceSwitchKanaScriptTooltip =>
      'Switch between hiragana and katakana';

  @override
  String get practiceLongVowelKey => 'ー';

  @override
  String get practiceHandwritingHint => 'Write in the area below';

  @override
  String get practiceHandwritingOverlayTitle => 'Handwriting';

  @override
  String get practiceHandwritingCandidates => 'Results';

  @override
  String get practiceHandwritingNoCandidates =>
      'Nothing was recognized. Please try again.';

  @override
  String get practiceHandwritingClear => 'Clear strokes';

  @override
  String get practiceHandwritingRecognize => 'Recognize';

  @override
  String get practiceHandwritingModelDownload => 'Download handwriting model';

  @override
  String get practiceHandwritingModelDownloading => 'Downloading model…';

  @override
  String get practiceHandwritingModelHint =>
      'The first time you use handwriting, you need to download the Japanese recognition model.';

  @override
  String get practiceHandwritingUnavailable =>
      'Handwriting isn\'t available right now. Use the keyboard instead.';

  @override
  String get practiceHandwritingUseKeyboard => 'Use keyboard';

  @override
  String get practiceSubmitAction => 'Submit';

  @override
  String get practiceConfirmAction => 'Confirm';

  @override
  String get practiceNextAction => 'Next question';

  @override
  String get practiceCorrectLabel => 'Correct';

  @override
  String get practiceWrongLabel => 'Incorrect';

  @override
  String get practiceYourAnswerLabel => 'Your answer';

  @override
  String get practiceCorrectAnswerLabel => 'Correct answer';

  @override
  String get practiceResultTitle => 'Results';

  @override
  String get practiceResultTotal => 'Questions';

  @override
  String get practiceResultCorrect => 'Correct';

  @override
  String get practiceResultWrong => 'Incorrect';

  @override
  String get practiceResultAccuracy => 'Accuracy';

  @override
  String get practiceAgainAction => 'Practice again';

  @override
  String get practiceBackHomeAction => 'Back to practice home';

  @override
  String get practiceNoQuestions => 'No questions were generated';

  @override
  String get settingsAccountSectionTitle => 'Account';

  @override
  String get clearSavedCredentialsAction => 'Clear saved username and password';

  @override
  String get clearSavedCredentialsConfirmTitle =>
      'Clear saved username and password';

  @override
  String get clearSavedCredentialsConfirmMessage =>
      'The sign-in page will no longer fill in your username and password.';

  @override
  String get credentialsCleared => 'Saved username and password cleared';

  @override
  String get credentialsClearFailed =>
      'Couldn\'t clear the saved credentials. Please try again.';

  @override
  String get changePasswordAction => 'Change password';

  @override
  String get passwordChangeRowHint =>
      'You\'ll need to sign in again with the new password';

  @override
  String get clearSavedCredentialsHint =>
      'The sign-in page will no longer fill in your username and password';

  @override
  String get passwordChangePageTitle => 'Change password';

  @override
  String get passwordChangeInfo =>
      'After changing your password, sign in again with the new one. If auto-save password is on, the saved password will be updated.';

  @override
  String get autoSavePasswordLabel => 'Save password automatically';

  @override
  String get autoSavePasswordHint =>
      'Stored only in this device\'s secure storage; turning it off clears the saved password.';

  @override
  String get autoSavePasswordPreferenceFailed =>
      'Could not save the auto-save password setting. Please try again.';

  @override
  String get newPasswordLabel => 'New password';

  @override
  String get newPasswordHint => 'At least 8 characters';

  @override
  String get confirmNewPasswordLabel => 'Confirm new password';

  @override
  String get confirmNewPasswordHint => 'Enter the new password again';

  @override
  String get validationNewPasswordRequired => 'Enter a new password';

  @override
  String get validationPasswordMinLength =>
      'Password must be at least 8 characters';

  @override
  String get validationPasswordMismatch => 'Passwords don\'t match';

  @override
  String get validationPasswordSameAsOld =>
      'New password must be different from the current password';

  @override
  String get passwordChangeRejected =>
      'The new password doesn\'t meet the requirements. Check it and try again.';

  @override
  String get passwordChangedPleaseLogin =>
      'Password changed. Sign in again with your new password.';

  @override
  String get serverProtocolLabel => 'Connection';

  @override
  String get serverProtocolHttps => 'HTTPS';

  @override
  String get serverProtocolHttp => 'HTTP';

  @override
  String get serverHostSummaryLabel => 'Host';

  @override
  String get serverPortSummaryLabel => 'Port';

  @override
  String get serverProtocolSummaryLabel => 'Protocol';

  @override
  String get serverSettingsPageTitle => 'Server settings';

  @override
  String get serverSettingsPageDescription =>
      'Set the NihongoHub backend address, port, and connection protocol.';

  @override
  String get changeServerWarning =>
      'Changing the server clears the saved session (token). You will need to sign in again.';

  @override
  String get serverChangedRelogin =>
      'Server changed. Your session was cleared; please sign in again.';

  @override
  String get featureComingSoon =>
      'This feature will be available in a later version.';

  @override
  String get languageSectionTitle => 'Language';

  @override
  String get changeLanguageAction => 'Change language';

  @override
  String get languageCurrentHint => 'Current app language';

  @override
  String get languageChinese => '简体中文';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageJapanese => '日本語';

  @override
  String get languageSwitchHint => 'Changes take effect immediately.';

  @override
  String get storageSectionTitle => 'Storage';

  @override
  String get storageSectionHint => 'View and delete log files';

  @override
  String get storageSettingsTitle => 'Storage';

  @override
  String get storageLogsLabel => 'Log files';

  @override
  String storageTotalSummary(int count, String size) {
    return '$count files, $size';
  }

  @override
  String get storageEmptyTitle => 'No log files';

  @override
  String get storageEmptyDescription =>
      'Logs will appear here after an API or app error.';

  @override
  String get storageDeleteAllAction => 'Delete all';

  @override
  String get storageDeleteFileConfirmTitle => 'Delete log file';

  @override
  String get storageDeleteFileConfirmMessage => 'Delete this log file?';

  @override
  String get storageDeleteAllConfirmTitle => 'Delete all logs';

  @override
  String get storageDeleteAllConfirmMessage => 'Delete all local log files?';

  @override
  String get storageDeleted => 'Logs deleted';

  @override
  String get storageDeleteFailed =>
      'Couldn\'t delete the logs. Please try again.';

  @override
  String get storageScanFailed => 'Couldn\'t scan log files';

  @override
  String get storageRefreshAction => 'Refresh';

  @override
  String get storageExportAction => 'Export logs';

  @override
  String get storageExportAllAction => 'Export all';

  @override
  String get storageExported => 'Logs exported';

  @override
  String get storageExportDismissed => 'Export cancelled';

  @override
  String get storageExportFailed =>
      'Could not export the logs. Please try again.';

  @override
  String storageFileMeta(String size, String time) {
    return '$size · $time';
  }

  @override
  String get aboutSectionTitle => 'About';

  @override
  String get aboutSectionSummary =>
      'Version, copyright, licenses, and agreements';

  @override
  String get aboutTitle => 'About';

  @override
  String get aboutAppDescription => 'NihongoHub Japanese learning client';

  @override
  String aboutVersionLabel(String version) {
    return 'Version $version';
  }

  @override
  String get aboutVersionTapHint =>
      'Tap the version 7 times to enable developer mode';

  @override
  String aboutVersionTapProgress(int count) {
    return 'Tap $count more times to enable developer mode';
  }

  @override
  String get aboutCopyrightLabel => 'Copyright';

  @override
  String get aboutLegalSectionTitle => 'Legal and licenses';

  @override
  String get aboutOpenSourceLicenses => 'Open-source licenses';

  @override
  String get aboutOpenSourceLicensesHint =>
      'View third-party software licenses';

  @override
  String get aboutUserAgreement => 'User agreement';

  @override
  String get aboutPrivacyPolicy => 'Privacy policy';

  @override
  String get aboutDeveloperMode => 'Developer mode';

  @override
  String get aboutDeveloperModeEnabled => 'Developer mode enabled';

  @override
  String get aboutDeveloperModeDisabled => 'Developer mode disabled';

  @override
  String get aboutDisableDeveloperMode => 'Disable developer mode';

  @override
  String get aboutSelfTestAction => 'Test everything';

  @override
  String get aboutSelfTestHint =>
      'Run API and local self-tests and create an exportable standalone log';

  @override
  String get aboutDeveloperModeHint => 'Developer options';

  @override
  String get legalUserAgreementTitle => 'User agreement';

  @override
  String get legalPrivacyPolicyTitle => 'Privacy notice';

  @override
  String get legalDocumentLoadFailed => 'Could not read the agreement file';

  @override
  String get selfTestTitle => 'Test everything';

  @override
  String get selfTestDescription =>
      'Checks the server, sign-in, API, practice, and handwriting modules in order, then creates a standalone log.';

  @override
  String get selfTestWarning =>
      'The test temporarily creates and deletes test notebooks and words. Existing words and notebooks are not changed, and password changes are not tested. Do not export a log containing server information on a shared device.';

  @override
  String get selfTestStartAction => 'Start test';

  @override
  String get selfTestRunning => 'Testing…';

  @override
  String selfTestProgress(int count) {
    return '$count checks completed';
  }

  @override
  String get selfTestResultTitle => 'Test results';

  @override
  String selfTestSummary(int passed, int failed, int skipped) {
    return '$passed passed, $failed failed, $skipped skipped';
  }

  @override
  String get selfTestAllPassed => 'All checks passed';

  @override
  String get selfTestHasFailures => 'Some checks failed';

  @override
  String get selfTestExportAction => 'Export log';

  @override
  String get selfTestExportHint =>
      'The temporary log file is deleted after a successful export.';

  @override
  String get selfTestExported => 'Log exported and temporary file deleted';

  @override
  String get selfTestExportDismissed => 'Export cancelled; the log was kept';

  @override
  String get selfTestExportFailed =>
      'Could not export the log. Please try again.';

  @override
  String get selfTestNoReport => 'No log has been generated yet';

  @override
  String get selfTestCredentialsTitle => 'Sign-in required';

  @override
  String get selfTestCredentialsMessage =>
      'The current token is unavailable. Continue with your username and password. They are used only for this test and are not saved.';

  @override
  String get selfTestUsernameLabel => 'Username';

  @override
  String get selfTestUsernameHint => 'Enter your username';

  @override
  String get selfTestPasswordLabel => 'Password';

  @override
  String get selfTestPasswordHint => 'Enter your password';

  @override
  String get selfTestContinueAction => 'Continue test';

  @override
  String get selfTestCancelAction => 'Cancel';

  @override
  String get selfTestCheckPassed => 'Passed';

  @override
  String get selfTestCheckFailed => 'Failed';

  @override
  String get selfTestCheckSkipped => 'Skipped';

  @override
  String get selfTestAuthFailed =>
      'Could not obtain a valid sign-in, so API tests were skipped';

  @override
  String get selfTestStartFailed =>
      'Could not start the test. Please try again later.';

  @override
  String get selfTestCredentialsInvalid => 'Invalid username or password';

  @override
  String get selfTestReportFileLabel => 'Report file';

  @override
  String get selfTestRunAgainAction => 'Run test again';

  @override
  String get aboutDeveloperModeRequired =>
      'Enable developer mode on the About page first';
}
