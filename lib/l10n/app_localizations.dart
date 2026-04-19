import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_es.dart';
import 'app_localizations_ur.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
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
  AppLocalizations(String locale) : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate = _AppLocalizationsDelegate();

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
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates = <LocalizationsDelegate<dynamic>>[
    delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('es'),
    Locale('ur')
  ];

  /// App name
  ///
  /// In en, this message translates to:
  /// **'Bita'**
  String get appTitle;

  /// No description provided for @navHome.
  ///
  /// In en, this message translates to:
  /// **'HOME'**
  String get navHome;

  /// No description provided for @navScript.
  ///
  /// In en, this message translates to:
  /// **'SCRIPT'**
  String get navScript;

  /// No description provided for @navRehearsal.
  ///
  /// In en, this message translates to:
  /// **'REHEARSAL'**
  String get navRehearsal;

  /// No description provided for @navScene.
  ///
  /// In en, this message translates to:
  /// **'SCENE'**
  String get navScene;

  /// No description provided for @navBita.
  ///
  /// In en, this message translates to:
  /// **'BITA'**
  String get navBita;

  /// No description provided for @btnStartShow.
  ///
  /// In en, this message translates to:
  /// **'START PERFORMANCE'**
  String get btnStartShow;

  /// No description provided for @btnEndShow.
  ///
  /// In en, this message translates to:
  /// **'END PERFORMANCE'**
  String get btnEndShow;

  /// No description provided for @btnRehearsal.
  ///
  /// In en, this message translates to:
  /// **'REHEARSAL'**
  String get btnRehearsal;

  /// No description provided for @warningNoApiKey.
  String get warningNoApiKey;

  /// No description provided for @labelRoutines.
  ///
  /// In en, this message translates to:
  /// **'ROUTINES'**
  String get labelRoutines;

  /// No description provided for @labelActivations.
  ///
  /// In en, this message translates to:
  /// **'ACTIVATIONS'**
  String get labelActivations;

  /// No description provided for @labelErrors.
  ///
  /// In en, this message translates to:
  /// **'ERRORS'**
  String get labelErrors;

  /// No description provided for @scriptTitle.
  ///
  /// In en, this message translates to:
  /// **'SCRIPT'**
  String get scriptTitle;

  /// No description provided for @btnNewRoutine.
  ///
  /// In en, this message translates to:
  /// **'+ NEW'**
  String get btnNewRoutine;

  /// No description provided for @labelExact.
  ///
  /// In en, this message translates to:
  /// **'EXACT'**
  String get labelExact;

  /// No description provided for @labelFree.
  ///
  /// In en, this message translates to:
  /// **'FREE'**
  String get labelFree;

  /// No description provided for @labelRoutineName.
  ///
  /// In en, this message translates to:
  /// **'NAME'**
  String get labelRoutineName;

  /// No description provided for @labelExactResponse.
  ///
  /// In en, this message translates to:
  /// **'EXACT RESPONSE'**
  String get labelExactResponse;

  /// No description provided for @labelAddVariant.
  ///
  /// In en, this message translates to:
  /// **'ADD VARIANT'**
  String get labelAddVariant;

  /// No description provided for @labelPhrasingVariants.
  ///
  /// In en, this message translates to:
  /// **'PHRASING VARIANTS'**
  String get labelPhrasingVariants;

  /// No description provided for @btnCreateRoutine.
  ///
  /// In en, this message translates to:
  /// **'CREATE ROUTINE'**
  String get btnCreateRoutine;

  /// No description provided for @btnSaveRoutine.
  ///
  /// In en, this message translates to:
  /// **'SAVE ROUTINE'**
  String get btnSaveRoutine;

  /// No description provided for @btnEditRoutine.
  ///
  /// In en, this message translates to:
  /// **'EDIT ROUTINE'**
  String get btnEditRoutine;

  /// No description provided for @routineSaved.
  ///
  /// In en, this message translates to:
  /// **'Routine saved'**
  String get routineSaved;

  /// No description provided for @labelType.
  ///
  /// In en, this message translates to:
  /// **'TYPE: '**
  String get labelType;

  /// No description provided for @labelNewVariant.
  ///
  /// In en, this message translates to:
  /// **'new variant…'**
  String get labelNewVariant;

  /// No description provided for @labelImprovAI.
  ///
  /// In en, this message translates to:
  /// **'→ AI improvisation'**
  String get labelImprovAI;

  /// No description provided for @rehearsalTitle.
  ///
  /// In en, this message translates to:
  /// **'REHEARSAL'**
  String get rehearsalTitle;

  /// No description provided for @labelExactas.
  ///
  /// In en, this message translates to:
  /// **'EXACT'**
  String get labelExactas;

  /// No description provided for @labelLibres.
  ///
  /// In en, this message translates to:
  /// **'FREE'**
  String get labelLibres;

  /// No description provided for @labelGlobalConfidence.
  ///
  /// In en, this message translates to:
  /// **'GLOBAL CONFIDENCE'**
  String get labelGlobalConfidence;

  /// No description provided for @btnTestVoice.
  ///
  /// In en, this message translates to:
  /// **'● TEST BY VOICE'**
  String get btnTestVoice;

  /// No description provided for @btnListening.
  ///
  /// In en, this message translates to:
  /// **'● LISTENING…'**
  String get btnListening;

  /// No description provided for @labelTranscript.
  ///
  /// In en, this message translates to:
  /// **'TRANSCRIPT'**
  String get labelTranscript;

  /// No description provided for @labelActivationHistory.
  ///
  /// In en, this message translates to:
  /// **'ACTIVATION HISTORY'**
  String get labelActivationHistory;

  /// No description provided for @noActivationsYet.
  ///
  /// In en, this message translates to:
  /// **'No activations yet.\nTest the voice above.'**
  String get noActivationsYet;

  /// No description provided for @btnClearHistory.
  ///
  /// In en, this message translates to:
  /// **'CLEAR HISTORY'**
  String get btnClearHistory;

  /// No description provided for @micNotAvailable.
  ///
  /// In en, this message translates to:
  /// **'Microphone not available'**
  String get micNotAvailable;

  /// No description provided for @performanceLive.
  ///
  /// In en, this message translates to:
  /// **'LIVE'**
  String get performanceLive;

  /// No description provided for @performanceWaiting.
  ///
  /// In en, this message translates to:
  /// **'ON STANDBY'**
  String get performanceWaiting;

  /// No description provided for @statusListening.
  ///
  /// In en, this message translates to:
  /// **'LISTENING'**
  String get statusListening;

  /// No description provided for @statusWaiting.
  ///
  /// In en, this message translates to:
  /// **'WAITING'**
  String get statusWaiting;

  /// No description provided for @personaTitle.
  ///
  /// In en, this message translates to:
  /// **'CHARACTER'**
  String get personaTitle;

  /// No description provided for @labelConfiguration.
  ///
  /// In en, this message translates to:
  /// **'CONFIGURATION'**
  String get labelConfiguration;

  /// No description provided for @labelCharacterName.
  ///
  /// In en, this message translates to:
  /// **'CHARACTER NAME'**
  String get labelCharacterName;

  /// No description provided for @labelToneAI.
  ///
  /// In en, this message translates to:
  /// **'TONE (for AI)'**
  String get labelToneAI;

  /// No description provided for @labelInvocationWord.
  ///
  /// In en, this message translates to:
  /// **'INVOCATION WORD'**
  String get labelInvocationWord;

  /// No description provided for @labelMaxResponseLength.
  ///
  /// In en, this message translates to:
  /// **'MAXIMUM RESPONSE LENGTH'**
  String get labelMaxResponseLength;

  /// No description provided for @labelVoiceTTS.
  ///
  /// In en, this message translates to:
  /// **'TTS VOICE'**
  String get labelVoiceTTS;

  /// No description provided for @labelForbiddenPhrases.
  ///
  /// In en, this message translates to:
  /// **'FORBIDDEN PHRASES'**
  String get labelForbiddenPhrases;

  /// No description provided for @btnAddPhrase.
  ///
  /// In en, this message translates to:
  /// **'+ ADD'**
  String get btnAddPhrase;

  /// No description provided for @btnSaveCharacter.
  ///
  /// In en, this message translates to:
  /// **'SAVE CHARACTER'**
  String get btnSaveCharacter;

  /// No description provided for @btnResetDefault.
  ///
  /// In en, this message translates to:
  /// **'RESET TO DEFAULT'**
  String get btnResetDefault;

  /// No description provided for @characterSaved.
  ///
  /// In en, this message translates to:
  /// **'Character saved'**
  String get characterSaved;

  /// No description provided for @lenVeryShort.
  ///
  /// In en, this message translates to:
  /// **'VERY SHORT'**
  String get lenVeryShort;

  /// No description provided for @lenShort.
  ///
  /// In en, this message translates to:
  /// **'SHORT'**
  String get lenShort;

  /// No description provided for @lenMedium.
  ///
  /// In en, this message translates to:
  /// **'MEDIUM'**
  String get lenMedium;

  /// No description provided for @lenLong.
  ///
  /// In en, this message translates to:
  /// **'LONG'**
  String get lenLong;

  /// No description provided for @voiceDeep.
  ///
  /// In en, this message translates to:
  /// **'DEEP'**
  String get voiceDeep;

  /// No description provided for @voiceMedium.
  ///
  /// In en, this message translates to:
  /// **'MEDIUM'**
  String get voiceMedium;

  /// No description provided for @voiceHigh.
  ///
  /// In en, this message translates to:
  /// **'HIGH'**
  String get voiceHigh;

  /// No description provided for @dialogAddPhrase.
  ///
  /// In en, this message translates to:
  /// **'ADD PHRASE'**
  String get dialogAddPhrase;

  /// No description provided for @dialogForbiddenHint.
  ///
  /// In en, this message translates to:
  /// **'forbidden phrase'**
  String get dialogForbiddenHint;

  /// No description provided for @btnCancel.
  ///
  /// In en, this message translates to:
  /// **'CANCEL'**
  String get btnCancel;

  /// No description provided for @btnAdd.
  ///
  /// In en, this message translates to:
  /// **'ADD'**
  String get btnAdd;

  /// No description provided for @tagExact.
  ///
  /// In en, this message translates to:
  /// **'EXACT'**
  String get tagExact;

  /// No description provided for @tagFree.
  ///
  /// In en, this message translates to:
  /// **'FREE'**
  String get tagFree;

  /// No description provided for @tagIAFree.
  ///
  /// In en, this message translates to:
  /// **'FREE AI'**
  String get tagIAFree;

  /// No description provided for @tagOk.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get tagOk;

  /// No description provided for @tagLowConfidence.
  ///
  /// In en, this message translates to:
  /// **'LOW CONFIDENCE'**
  String get tagLowConfidence;
}

class _AppLocalizationsDelegate extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>['en', 'es', 'ur'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {


  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en': return AppLocalizationsEn();
    case 'es': return AppLocalizationsEs();
    case 'ur': return AppLocalizationsUr();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.'
  );
}
