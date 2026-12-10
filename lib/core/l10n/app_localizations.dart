// ignore_for_file: deprecated_member_use
// The generated `localizationsDelegates` list references the deprecated
// flutter_localizations Material/Cupertino delegates. The app uses
// `portfolioLocalizationsDelegates` instead.

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';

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
    Locale('ar'),
    Locale('en'),
  ];

  /// No description provided for @siteBrandName.
  ///
  /// In en, this message translates to:
  /// **'Sayed Saad'**
  String get siteBrandName;

  /// No description provided for @siteBrandRole.
  ///
  /// In en, this message translates to:
  /// **'Flutter Developer & Digital Product Builder'**
  String get siteBrandRole;

  /// No description provided for @siteLocationCairo.
  ///
  /// In en, this message translates to:
  /// **'Cairo, Egypt'**
  String get siteLocationCairo;

  /// No description provided for @metaHomeTitle.
  ///
  /// In en, this message translates to:
  /// **'Sayed Saad — Flutter Developer & Digital Product Builder'**
  String get metaHomeTitle;

  /// No description provided for @metaHomeDescription.
  ///
  /// In en, this message translates to:
  /// **'Personal portfolio of Sayed Saad, Cairo-based Flutter developer and digital product builder shipping bilingual mobile, desktop, and web software.'**
  String get metaHomeDescription;

  /// No description provided for @metaWorkTitle.
  ///
  /// In en, this message translates to:
  /// **'All Projects — Sayed Saad'**
  String get metaWorkTitle;

  /// No description provided for @metaWorkDescription.
  ///
  /// In en, this message translates to:
  /// **'Published Google Play applications and software in development by Sayed Saad.'**
  String get metaWorkDescription;

  /// No description provided for @metaCaseStudySuffix.
  ///
  /// In en, this message translates to:
  /// **'Sayed Saad'**
  String get metaCaseStudySuffix;

  /// No description provided for @metaNotFoundTitle.
  ///
  /// In en, this message translates to:
  /// **'Page Not Found — Sayed Saad'**
  String get metaNotFoundTitle;

  /// No description provided for @skipToContent.
  ///
  /// In en, this message translates to:
  /// **'Skip to main content'**
  String get skipToContent;

  /// No description provided for @navWork.
  ///
  /// In en, this message translates to:
  /// **'Work'**
  String get navWork;

  /// No description provided for @navServices.
  ///
  /// In en, this message translates to:
  /// **'Services'**
  String get navServices;

  /// No description provided for @navAbout.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get navAbout;

  /// No description provided for @navExpertise.
  ///
  /// In en, this message translates to:
  /// **'Expertise'**
  String get navExpertise;

  /// No description provided for @navProcess.
  ///
  /// In en, this message translates to:
  /// **'Process'**
  String get navProcess;

  /// No description provided for @navContact.
  ///
  /// In en, this message translates to:
  /// **'Contact'**
  String get navContact;

  /// No description provided for @navAllProjects.
  ///
  /// In en, this message translates to:
  /// **'All projects'**
  String get navAllProjects;

  /// No description provided for @navHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get navHome;

  /// No description provided for @menuOpenLabel.
  ///
  /// In en, this message translates to:
  /// **'Open navigation menu'**
  String get menuOpenLabel;

  /// No description provided for @menuCloseLabel.
  ///
  /// In en, this message translates to:
  /// **'Close navigation menu'**
  String get menuCloseLabel;

  /// No description provided for @languageToggleLabel.
  ///
  /// In en, this message translates to:
  /// **'العربية'**
  String get languageToggleLabel;

  /// No description provided for @languageToggleSemantic.
  ///
  /// In en, this message translates to:
  /// **'Switch site language to Arabic'**
  String get languageToggleSemantic;

  /// No description provided for @languageAutonymEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get languageAutonymEnglish;

  /// No description provided for @languageAutonymArabic.
  ///
  /// In en, this message translates to:
  /// **'العربية'**
  String get languageAutonymArabic;

  /// No description provided for @languageSwitchToEnglish.
  ///
  /// In en, this message translates to:
  /// **'Switch site language to English'**
  String get languageSwitchToEnglish;

  /// No description provided for @languageSwitchToArabic.
  ///
  /// In en, this message translates to:
  /// **'Switch site language to Arabic'**
  String get languageSwitchToArabic;

  /// No description provided for @cairoTimeLabel.
  ///
  /// In en, this message translates to:
  /// **'Cairo'**
  String get cairoTimeLabel;

  /// No description provided for @cairoTimeSemantic.
  ///
  /// In en, this message translates to:
  /// **'Current time in Cairo: {time}'**
  String cairoTimeSemantic(String time);

  /// No description provided for @heroEyebrow.
  ///
  /// In en, this message translates to:
  /// **'Independent Flutter Developer · Cairo'**
  String get heroEyebrow;

  /// No description provided for @heroHeadline.
  ///
  /// In en, this message translates to:
  /// **'Your idea. In your customers\' hands. Used every day.'**
  String get heroHeadline;

  /// No description provided for @heroBrandStatement.
  ///
  /// In en, this message translates to:
  /// **'Developer mindset. Business perspective.'**
  String get heroBrandStatement;

  /// No description provided for @heroSubheadline.
  ///
  /// In en, this message translates to:
  /// **'I build digital products that solve real business problems — bilingual Arabic and English apps, offline-first systems, and practical tools that hold up in daily use.'**
  String get heroSubheadline;

  /// No description provided for @heroCtaStartProject.
  ///
  /// In en, this message translates to:
  /// **'Let\'s Build Your Project'**
  String get heroCtaStartProject;

  /// No description provided for @heroCtaSeeWork.
  ///
  /// In en, this message translates to:
  /// **'Explore My Work'**
  String get heroCtaSeeWork;

  /// No description provided for @headerCtaStartProject.
  ///
  /// In en, this message translates to:
  /// **'Start a project'**
  String get headerCtaStartProject;

  /// No description provided for @heroProofLine.
  ///
  /// In en, this message translates to:
  /// **'Developer of 4 apps on Google Play'**
  String get heroProofLine;

  /// No description provided for @heroProofLink.
  ///
  /// In en, this message translates to:
  /// **'Google Play profile'**
  String get heroProofLink;

  /// No description provided for @heroPhoneCaption.
  ///
  /// In en, this message translates to:
  /// **'Talia Quran — Google Play'**
  String get heroPhoneCaption;

  /// No description provided for @sectionWorkEyebrow.
  ///
  /// In en, this message translates to:
  /// **'Selected work'**
  String get sectionWorkEyebrow;

  /// No description provided for @sectionWorkTitle.
  ///
  /// In en, this message translates to:
  /// **'Products built for daily use.'**
  String get sectionWorkTitle;

  /// No description provided for @sectionWorkLead.
  ///
  /// In en, this message translates to:
  /// **'Real applications shipped to Google Play and active cross-platform tools built around clear domain workflows.'**
  String get sectionWorkLead;

  /// No description provided for @workAllProjectsLink.
  ///
  /// In en, this message translates to:
  /// **'All projects'**
  String get workAllProjectsLink;

  /// No description provided for @workEarlierLabel.
  ///
  /// In en, this message translates to:
  /// **'Earlier work · 2020'**
  String get workEarlierLabel;

  /// No description provided for @workInDevelopmentLabel.
  ///
  /// In en, this message translates to:
  /// **'In development'**
  String get workInDevelopmentLabel;

  /// No description provided for @workPublishedLabel.
  ///
  /// In en, this message translates to:
  /// **'Published'**
  String get workPublishedLabel;

  /// No description provided for @workIndexTitle.
  ///
  /// In en, this message translates to:
  /// **'All projects'**
  String get workIndexTitle;

  /// No description provided for @workIndexLead.
  ///
  /// In en, this message translates to:
  /// **'Verified published applications on Google Play and software currently in active development.'**
  String get workIndexLead;

  /// No description provided for @workGroupPublished.
  ///
  /// In en, this message translates to:
  /// **'Published on Google Play'**
  String get workGroupPublished;

  /// No description provided for @workGroupInDevelopment.
  ///
  /// In en, this message translates to:
  /// **'In development'**
  String get workGroupInDevelopment;

  /// No description provided for @caseStudyBackToWork.
  ///
  /// In en, this message translates to:
  /// **'All projects'**
  String get caseStudyBackToWork;

  /// No description provided for @caseStudyOverviewHeading.
  ///
  /// In en, this message translates to:
  /// **'Overview'**
  String get caseStudyOverviewHeading;

  /// No description provided for @caseStudyProblemHeading.
  ///
  /// In en, this message translates to:
  /// **'The problem'**
  String get caseStudyProblemHeading;

  /// No description provided for @caseStudyUsersHeading.
  ///
  /// In en, this message translates to:
  /// **'Who it is for'**
  String get caseStudyUsersHeading;

  /// No description provided for @caseStudyObjectivesHeading.
  ///
  /// In en, this message translates to:
  /// **'Objectives'**
  String get caseStudyObjectivesHeading;

  /// No description provided for @caseStudyWhatItDoesHeading.
  ///
  /// In en, this message translates to:
  /// **'What it does'**
  String get caseStudyWhatItDoesHeading;

  /// No description provided for @caseStudyHowItIsBuiltHeading.
  ///
  /// In en, this message translates to:
  /// **'How it is built'**
  String get caseStudyHowItIsBuiltHeading;

  /// No description provided for @caseStudyDecisionsHeading.
  ///
  /// In en, this message translates to:
  /// **'Engineering decisions'**
  String get caseStudyDecisionsHeading;

  /// No description provided for @caseStudyOutcomeHeading.
  ///
  /// In en, this message translates to:
  /// **'Verified outcome'**
  String get caseStudyOutcomeHeading;

  /// No description provided for @caseStudyCtaTitle.
  ///
  /// In en, this message translates to:
  /// **'Have a similar problem?'**
  String get caseStudyCtaTitle;

  /// No description provided for @caseStudyCtaBody.
  ///
  /// In en, this message translates to:
  /// **'Tell me what you are building, who it serves, and what has to work offline or bilingually. I will reply with the next practical step.'**
  String get caseStudyCtaBody;

  /// No description provided for @caseStudyCtaButton.
  ///
  /// In en, this message translates to:
  /// **'Discuss a similar project'**
  String get caseStudyCtaButton;

  /// No description provided for @caseStudyFactsStatus.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get caseStudyFactsStatus;

  /// No description provided for @caseStudyFactsPlatforms.
  ///
  /// In en, this message translates to:
  /// **'Platforms'**
  String get caseStudyFactsPlatforms;

  /// No description provided for @caseStudyFactsUpdated.
  ///
  /// In en, this message translates to:
  /// **'Updated'**
  String get caseStudyFactsUpdated;

  /// No description provided for @caseStudyFactsRole.
  ///
  /// In en, this message translates to:
  /// **'Role'**
  String get caseStudyFactsRole;

  /// No description provided for @caseStudyFactsStack.
  ///
  /// In en, this message translates to:
  /// **'Stack'**
  String get caseStudyFactsStack;

  /// No description provided for @caseStudyLinksHeading.
  ///
  /// In en, this message translates to:
  /// **'Links'**
  String get caseStudyLinksHeading;

  /// No description provided for @caseStudyPrevProject.
  ///
  /// In en, this message translates to:
  /// **'Previous project'**
  String get caseStudyPrevProject;

  /// No description provided for @caseStudyNextProject.
  ///
  /// In en, this message translates to:
  /// **'Next project'**
  String get caseStudyNextProject;

  /// No description provided for @shelfPrevLabel.
  ///
  /// In en, this message translates to:
  /// **'Previous screenshot'**
  String get shelfPrevLabel;

  /// No description provided for @shelfNextLabel.
  ///
  /// In en, this message translates to:
  /// **'Next screenshot'**
  String get shelfNextLabel;

  /// No description provided for @shelfCounter.
  ///
  /// In en, this message translates to:
  /// **'Screenshot {current} of {total}'**
  String shelfCounter(int current, int total);

  /// No description provided for @linkGooglePlay.
  ///
  /// In en, this message translates to:
  /// **'Google Play'**
  String get linkGooglePlay;

  /// No description provided for @linkGitHub.
  ///
  /// In en, this message translates to:
  /// **'GitHub'**
  String get linkGitHub;

  /// No description provided for @linkPrivacyPolicy.
  ///
  /// In en, this message translates to:
  /// **'Privacy policy'**
  String get linkPrivacyPolicy;

  /// No description provided for @linkLinkedIn.
  ///
  /// In en, this message translates to:
  /// **'LinkedIn'**
  String get linkLinkedIn;

  /// No description provided for @linkDownloadCv.
  ///
  /// In en, this message translates to:
  /// **'CV'**
  String get linkDownloadCv;

  /// No description provided for @linkWhatsApp.
  ///
  /// In en, this message translates to:
  /// **'WhatsApp'**
  String get linkWhatsApp;

  /// No description provided for @sectionServicesEyebrow.
  ///
  /// In en, this message translates to:
  /// **'Services'**
  String get sectionServicesEyebrow;

  /// No description provided for @sectionServicesTitle.
  ///
  /// In en, this message translates to:
  /// **'How I help teams and founders ship.'**
  String get sectionServicesTitle;

  /// No description provided for @sectionServicesLead.
  ///
  /// In en, this message translates to:
  /// **'Six focused ways I help teams ship: mobile, web, cross-platform, MVP, business systems, and offline-first backends.'**
  String get sectionServicesLead;

  /// No description provided for @serviceActionPrefix.
  ///
  /// In en, this message translates to:
  /// **'Start with this'**
  String get serviceActionPrefix;

  /// No description provided for @serviceWhoItSuitsLabel.
  ///
  /// In en, this message translates to:
  /// **'Best suited for'**
  String get serviceWhoItSuitsLabel;

  /// No description provided for @serviceDeliverableLabel.
  ///
  /// In en, this message translates to:
  /// **'What you get'**
  String get serviceDeliverableLabel;

  /// No description provided for @sectionAboutEyebrow.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get sectionAboutEyebrow;

  /// No description provided for @sectionAboutTitle.
  ///
  /// In en, this message translates to:
  /// **'Grounded in business operations and engineering.'**
  String get sectionAboutTitle;

  /// No description provided for @aboutPortraitSemantic.
  ///
  /// In en, this message translates to:
  /// **'Portrait of Sayed Saad'**
  String get aboutPortraitSemantic;

  /// No description provided for @sectionExpertiseEyebrow.
  ///
  /// In en, this message translates to:
  /// **'Technical expertise'**
  String get sectionExpertiseEyebrow;

  /// No description provided for @sectionExpertiseTitle.
  ///
  /// In en, this message translates to:
  /// **'Capabilities proven in shipped code.'**
  String get sectionExpertiseTitle;

  /// No description provided for @sectionExpertiseLead.
  ///
  /// In en, this message translates to:
  /// **'Packages and engineering patterns drawn directly from production and active repositories.'**
  String get sectionExpertiseLead;

  /// No description provided for @expertiseDemonstratedIn.
  ///
  /// In en, this message translates to:
  /// **'Demonstrated in'**
  String get expertiseDemonstratedIn;

  /// No description provided for @sectionProcessEyebrow.
  ///
  /// In en, this message translates to:
  /// **'Working process'**
  String get sectionProcessEyebrow;

  /// No description provided for @sectionProcessTitle.
  ///
  /// In en, this message translates to:
  /// **'Proposed workflow for new engagements.'**
  String get sectionProcessTitle;

  /// No description provided for @sectionProcessLead.
  ///
  /// In en, this message translates to:
  /// **'Clear scope, short build cycles, and steady iteration from discovery through release.'**
  String get sectionProcessLead;

  /// No description provided for @sectionContactEyebrow.
  ///
  /// In en, this message translates to:
  /// **'Contact'**
  String get sectionContactEyebrow;

  /// No description provided for @sectionContactTitle.
  ///
  /// In en, this message translates to:
  /// **'Let\'s discuss your product.'**
  String get sectionContactTitle;

  /// No description provided for @sectionContactLead.
  ///
  /// In en, this message translates to:
  /// **'Share what you are building, who it serves, and what has to work offline or bilingually.'**
  String get sectionContactLead;

  /// No description provided for @contactChannelsHeading.
  ///
  /// In en, this message translates to:
  /// **'Direct channels'**
  String get contactChannelsHeading;

  /// No description provided for @contactEmailLabel.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get contactEmailLabel;

  /// No description provided for @contactCopyEmailButton.
  ///
  /// In en, this message translates to:
  /// **'Copy email'**
  String get contactCopyEmailButton;

  /// No description provided for @contactEmailCopied.
  ///
  /// In en, this message translates to:
  /// **'Email copied to clipboard'**
  String get contactEmailCopied;

  /// No description provided for @contactWhatsappLabel.
  ///
  /// In en, this message translates to:
  /// **'WhatsApp'**
  String get contactWhatsappLabel;

  /// No description provided for @contactCopyWhatsappButton.
  ///
  /// In en, this message translates to:
  /// **'Copy number'**
  String get contactCopyWhatsappButton;

  /// No description provided for @contactWhatsappCopied.
  ///
  /// In en, this message translates to:
  /// **'Number copied to clipboard'**
  String get contactWhatsappCopied;

  /// No description provided for @contactFormTitle.
  ///
  /// In en, this message translates to:
  /// **'Project inquiry'**
  String get contactFormTitle;

  /// No description provided for @contactTrustNote.
  ///
  /// In en, this message translates to:
  /// **'Your message goes directly to me — no mailing list, no automated sales sequence.'**
  String get contactTrustNote;

  /// No description provided for @contactNextStepsHeading.
  ///
  /// In en, this message translates to:
  /// **'What happens next'**
  String get contactNextStepsHeading;

  /// No description provided for @contactNextStepOne.
  ///
  /// In en, this message translates to:
  /// **'You share the problem, constraints, and timeline.'**
  String get contactNextStepOne;

  /// No description provided for @contactNextStepTwo.
  ///
  /// In en, this message translates to:
  /// **'I reply with questions and a scoped plan.'**
  String get contactNextStepTwo;

  /// No description provided for @contactNextStepThree.
  ///
  /// In en, this message translates to:
  /// **'We agree on milestones before the build starts.'**
  String get contactNextStepThree;

  /// No description provided for @contactFormDisabledNotice.
  ///
  /// In en, this message translates to:
  /// **'The online inquiry form is disabled on this build because no submission endpoint is configured. Please reach out directly by email, WhatsApp, or LinkedIn.'**
  String get contactFormDisabledNotice;

  /// No description provided for @contactFieldNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Your name'**
  String get contactFieldNameLabel;

  /// No description provided for @contactFieldNameHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Nadia Mansour'**
  String get contactFieldNameHint;

  /// No description provided for @contactFieldEmailLabel.
  ///
  /// In en, this message translates to:
  /// **'Email address'**
  String get contactFieldEmailLabel;

  /// No description provided for @contactFieldEmailHint.
  ///
  /// In en, this message translates to:
  /// **'name@company.com'**
  String get contactFieldEmailHint;

  /// No description provided for @contactFieldTypeLabel.
  ///
  /// In en, this message translates to:
  /// **'Project type'**
  String get contactFieldTypeLabel;

  /// No description provided for @contactFieldMessageLabel.
  ///
  /// In en, this message translates to:
  /// **'Project brief'**
  String get contactFieldMessageLabel;

  /// No description provided for @contactFieldMessageHint.
  ///
  /// In en, this message translates to:
  /// **'What problem are you solving, which platforms do you need, and what is your target timeline?'**
  String get contactFieldMessageHint;

  /// No description provided for @contactSubmitButton.
  ///
  /// In en, this message translates to:
  /// **'Send inquiry'**
  String get contactSubmitButton;

  /// No description provided for @contactSubmittingButton.
  ///
  /// In en, this message translates to:
  /// **'Sending...'**
  String get contactSubmittingButton;

  /// No description provided for @contactValidationNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Please enter your name.'**
  String get contactValidationNameRequired;

  /// No description provided for @contactValidationEmailRequired.
  ///
  /// In en, this message translates to:
  /// **'Please enter your email address.'**
  String get contactValidationEmailRequired;

  /// No description provided for @contactValidationEmailInvalid.
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid email address.'**
  String get contactValidationEmailInvalid;

  /// No description provided for @contactValidationMessageRequired.
  ///
  /// In en, this message translates to:
  /// **'Please describe your project briefly.'**
  String get contactValidationMessageRequired;

  /// No description provided for @contactValidationMessageShort.
  ///
  /// In en, this message translates to:
  /// **'Please add a bit more detail (at least 20 characters).'**
  String get contactValidationMessageShort;

  /// No description provided for @contactSuccessTitle.
  ///
  /// In en, this message translates to:
  /// **'Inquiry sent'**
  String get contactSuccessTitle;

  /// No description provided for @contactSuccessBody.
  ///
  /// In en, this message translates to:
  /// **'Thank you — your message was delivered. You can send another inquiry or write directly by email.'**
  String get contactSuccessBody;

  /// No description provided for @contactResetButton.
  ///
  /// In en, this message translates to:
  /// **'Send another message'**
  String get contactResetButton;

  /// No description provided for @contactErrorTitle.
  ///
  /// In en, this message translates to:
  /// **'Could not send inquiry'**
  String get contactErrorTitle;

  /// No description provided for @contactErrorBody.
  ///
  /// In en, this message translates to:
  /// **'Something prevented the submission from completing. Please retry or reach out directly by email or WhatsApp instead.'**
  String get contactErrorBody;

  /// No description provided for @contactRetryButton.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get contactRetryButton;

  /// No description provided for @contactEmailInsteadButton.
  ///
  /// In en, this message translates to:
  /// **'Send by email instead'**
  String get contactEmailInsteadButton;

  /// No description provided for @contactWhatsappInsteadButton.
  ///
  /// In en, this message translates to:
  /// **'Send via WhatsApp instead'**
  String get contactWhatsappInsteadButton;

  /// No description provided for @projectTypeMobile.
  ///
  /// In en, this message translates to:
  /// **'Mobile app'**
  String get projectTypeMobile;

  /// No description provided for @projectTypeWeb.
  ///
  /// In en, this message translates to:
  /// **'Web product'**
  String get projectTypeWeb;

  /// No description provided for @projectTypeMvp.
  ///
  /// In en, this message translates to:
  /// **'MVP'**
  String get projectTypeMvp;

  /// No description provided for @projectTypeBusiness.
  ///
  /// In en, this message translates to:
  /// **'Business solution'**
  String get projectTypeBusiness;

  /// No description provided for @projectTypeOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get projectTypeOther;

  /// No description provided for @notFoundCode.
  ///
  /// In en, this message translates to:
  /// **'404'**
  String get notFoundCode;

  /// No description provided for @notFoundTitle.
  ///
  /// In en, this message translates to:
  /// **'This page could not be found.'**
  String get notFoundTitle;

  /// No description provided for @notFoundBody.
  ///
  /// In en, this message translates to:
  /// **'The URL may have changed or the project slug does not exist.'**
  String get notFoundBody;

  /// No description provided for @notFoundGoHome.
  ///
  /// In en, this message translates to:
  /// **'Back to home'**
  String get notFoundGoHome;

  /// No description provided for @notFoundViewWork.
  ///
  /// In en, this message translates to:
  /// **'All projects'**
  String get notFoundViewWork;

  /// No description provided for @footerCopyright.
  ///
  /// In en, this message translates to:
  /// **'© {year} Sayed Saad'**
  String footerCopyright(int year);

  /// No description provided for @footerNavigateHeading.
  ///
  /// In en, this message translates to:
  /// **'Navigate'**
  String get footerNavigateHeading;

  /// No description provided for @footerProfilesHeading.
  ///
  /// In en, this message translates to:
  /// **'Profiles'**
  String get footerProfilesHeading;

  /// No description provided for @footerBackToTop.
  ///
  /// In en, this message translates to:
  /// **'Back to top'**
  String get footerBackToTop;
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
      <String>['ar', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
