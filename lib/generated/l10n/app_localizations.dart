import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';
import 'app_localizations_fr.dart';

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

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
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
    Locale('fr'),
  ];

  /// No description provided for @onboardingTitle1.
  ///
  /// In fr, this message translates to:
  /// **'Analyse ton terrain\nen une photo'**
  String get onboardingTitle1;

  /// No description provided for @onboardingDesc1.
  ///
  /// In fr, this message translates to:
  /// **'Prends une photo de ton site : l\'app détecte l\'orientation, la végétation, la pente et les bâtiments voisins pour toi.'**
  String get onboardingDesc1;

  /// No description provided for @onboardingTitle2.
  ///
  /// In fr, this message translates to:
  /// **'Des conseils climat\n100% locaux'**
  String get onboardingTitle2;

  /// No description provided for @onboardingDesc2.
  ///
  /// In fr, this message translates to:
  /// **'Entre ta localisation et reçois 3 à 5 conseils concrets : pluie, vents dominants, chaleur, nature du sol.'**
  String get onboardingDesc2;

  /// No description provided for @onboardingTitle3.
  ///
  /// In fr, this message translates to:
  /// **'Des idées de projets\nadaptées à TON site'**
  String get onboardingTitle3;

  /// No description provided for @onboardingDesc3.
  ///
  /// In fr, this message translates to:
  /// **'Maison, extension, abri de jardin ou espace public : reçois 3 idées pensées spécialement pour ton terrain.'**
  String get onboardingDesc3;

  /// No description provided for @skip.
  ///
  /// In fr, this message translates to:
  /// **'Passer'**
  String get skip;

  /// No description provided for @start.
  ///
  /// In fr, this message translates to:
  /// **'Commencer'**
  String get start;

  /// No description provided for @next.
  ///
  /// In fr, this message translates to:
  /// **'Suivant'**
  String get next;

  /// No description provided for @imageMissing.
  ///
  /// In fr, this message translates to:
  /// **'Image introuvable :'**
  String get imageMissing;

  /// No description provided for @welcomeHome.
  ///
  /// In fr, this message translates to:
  /// **'Bienvenue sur Eco-Build'**
  String get welcomeHome;

  /// No description provided for @homeSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Construisons quelque chose ensemble.'**
  String get homeSubtitle;

  /// No description provided for @discoverLand.
  ///
  /// In fr, this message translates to:
  /// **'Découvrez votre terrain\navant de construire.'**
  String get discoverLand;

  /// No description provided for @heroDescription.
  ///
  /// In fr, this message translates to:
  /// **'Importez une photo, indiquez un emplacement et votre objectif. Nous nous occupons de l’analyse.'**
  String get heroDescription;

  /// No description provided for @startAnalysis.
  ///
  /// In fr, this message translates to:
  /// **'Commencer l’analyse'**
  String get startAnalysis;

  /// No description provided for @getStarted.
  ///
  /// In fr, this message translates to:
  /// **'Commencer'**
  String get getStarted;

  /// No description provided for @goodToKnow.
  ///
  /// In fr, this message translates to:
  /// **'Bon à savoir'**
  String get goodToKnow;

  /// No description provided for @takeLandPhoto.
  ///
  /// In fr, this message translates to:
  /// **'Prenez une photo de votre terrain'**
  String get takeLandPhoto;

  /// No description provided for @photoTip.
  ///
  /// In fr, this message translates to:
  /// **'Une photo claire prise à la lumière du jour est idéale.'**
  String get photoTip;

  /// No description provided for @enterLocation.
  ///
  /// In fr, this message translates to:
  /// **'Indiquez sa localisation'**
  String get enterLocation;

  /// No description provided for @locationTip.
  ///
  /// In fr, this message translates to:
  /// **'Le climat et les caractéristiques du sol dépendent de la localisation.'**
  String get locationTip;

  /// No description provided for @chooseBuildingType.
  ///
  /// In fr, this message translates to:
  /// **'Choisissez votre type de construction'**
  String get chooseBuildingType;

  /// No description provided for @buildingTypeTip.
  ///
  /// In fr, this message translates to:
  /// **'Villas, appartements, immeubles résidentiels et bâtiments commerciaux.'**
  String get buildingTypeTip;

  /// No description provided for @tipUrbanTitle.
  ///
  /// In fr, this message translates to:
  /// **'Planification urbaine intelligente'**
  String get tipUrbanTitle;

  /// No description provided for @tipUrbanDesc.
  ///
  /// In fr, this message translates to:
  /// **'Découvrez les règles locales de zonage, les hauteurs autorisées des bâtiments et les restrictions de construction avant de choisir votre projet.'**
  String get tipUrbanDesc;

  /// No description provided for @tipSoilTitle.
  ///
  /// In fr, this message translates to:
  /// **'Analyse du sol et des risques'**
  String get tipSoilTitle;

  /// No description provided for @tipSoilDesc.
  ///
  /// In fr, this message translates to:
  /// **'Comprenez les caractéristiques du sol et identifiez les risques potentiels tels que les inondations, l’activité sismique et l’instabilité du terrain.'**
  String get tipSoilDesc;

  /// No description provided for @tipArchitectureTitle.
  ///
  /// In fr, this message translates to:
  /// **'Architecture durable'**
  String get tipArchitectureTitle;

  /// No description provided for @tipArchitectureDesc.
  ///
  /// In fr, this message translates to:
  /// **'Découvrez des solutions architecturales adaptées au climat, qui améliorent l’efficacité énergétique, réduisent la consommation des ressources et favorisent une construction durable.'**
  String get tipArchitectureDesc;

  /// No description provided for @myRecommendations.
  ///
  /// In fr, this message translates to:
  /// **'Mes recommandations ({count})'**
  String myRecommendations(int count);

  /// No description provided for @parcelNotFound.
  ///
  /// In fr, this message translates to:
  /// **'Parcelle introuvable dans le dataset.'**
  String get parcelNotFound;

  /// No description provided for @deleteRecommendationTitle.
  ///
  /// In fr, this message translates to:
  /// **'Supprimer la recommandation ?'**
  String get deleteRecommendationTitle;

  /// No description provided for @cancel.
  ///
  /// In fr, this message translates to:
  /// **'Annuler'**
  String get cancel;

  /// No description provided for @delete.
  ///
  /// In fr, this message translates to:
  /// **'Supprimer'**
  String get delete;

  /// No description provided for @analysis.
  ///
  /// In fr, this message translates to:
  /// **'Analyse'**
  String get analysis;

  /// No description provided for @withPhoto.
  ///
  /// In fr, this message translates to:
  /// **'Avec photo'**
  String get withPhoto;

  /// No description provided for @viewRecommendation.
  ///
  /// In fr, this message translates to:
  /// **'Voir la recommandation'**
  String get viewRecommendation;

  /// No description provided for @signInTitle.
  ///
  /// In fr, this message translates to:
  /// **'Content de te revoir'**
  String get signInTitle;

  /// No description provided for @signInSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Reprends là où tu t\'es arrêté'**
  String get signInSubtitle;

  /// No description provided for @emailHint.
  ///
  /// In fr, this message translates to:
  /// **'Adresse e-mail'**
  String get emailHint;

  /// No description provided for @passwordHint.
  ///
  /// In fr, this message translates to:
  /// **'Mot de passe'**
  String get passwordHint;

  /// No description provided for @emailRequired.
  ///
  /// In fr, this message translates to:
  /// **'E-mail requis'**
  String get emailRequired;

  /// No description provided for @emailInvalid.
  ///
  /// In fr, this message translates to:
  /// **'E-mail invalide'**
  String get emailInvalid;

  /// No description provided for @passwordRequired.
  ///
  /// In fr, this message translates to:
  /// **'Mot de passe requis'**
  String get passwordRequired;

  /// No description provided for @signIn.
  ///
  /// In fr, this message translates to:
  /// **'Se connecter'**
  String get signIn;

  /// No description provided for @or.
  ///
  /// In fr, this message translates to:
  /// **'ou'**
  String get or;

  /// No description provided for @noAccount.
  ///
  /// In fr, this message translates to:
  /// **'Vous n\'avez pas de compte ?  '**
  String get noAccount;

  /// No description provided for @signUp.
  ///
  /// In fr, this message translates to:
  /// **'S\'inscrire'**
  String get signUp;

  /// No description provided for @errorPrefix.
  ///
  /// In fr, this message translates to:
  /// **'Erreur'**
  String get errorPrefix;

  /// No description provided for @loginImpossible.
  ///
  /// In fr, this message translates to:
  /// **'Impossible de se connecter.'**
  String get loginImpossible;

  /// No description provided for @googleLoginImpossible.
  ///
  /// In fr, this message translates to:
  /// **'Impossible de se connecter avec Google.'**
  String get googleLoginImpossible;

  /// No description provided for @userNotFound.
  ///
  /// In fr, this message translates to:
  /// **'Aucun compte trouvé avec cet e-mail.'**
  String get userNotFound;

  /// No description provided for @wrongPassword.
  ///
  /// In fr, this message translates to:
  /// **'Mot de passe incorrect.'**
  String get wrongPassword;

  /// No description provided for @invalidCredential.
  ///
  /// In fr, this message translates to:
  /// **'E-mail ou mot de passe incorrect.'**
  String get invalidCredential;

  /// No description provided for @invalidEmail.
  ///
  /// In fr, this message translates to:
  /// **'Adresse e-mail invalide.'**
  String get invalidEmail;

  /// No description provided for @userDisabled.
  ///
  /// In fr, this message translates to:
  /// **'Ce compte a été désactivé.'**
  String get userDisabled;

  /// No description provided for @tooManyRequests.
  ///
  /// In fr, this message translates to:
  /// **'Trop de tentatives. Réessayez plus tard.'**
  String get tooManyRequests;

  /// No description provided for @generalError.
  ///
  /// In fr, this message translates to:
  /// **'Une erreur inattendue est survenue.'**
  String get generalError;

  /// No description provided for @googleSignInError.
  ///
  /// In fr, this message translates to:
  /// **'Erreur lors de la connexion avec Google.'**
  String get googleSignInError;

  /// No description provided for @signupTitle.
  ///
  /// In fr, this message translates to:
  /// **'Ton projet commence ici'**
  String get signupTitle;

  /// No description provided for @signupSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Fais le premier pas'**
  String get signupSubtitle;

  /// No description provided for @signupEmailHint.
  ///
  /// In fr, this message translates to:
  /// **'E-mail'**
  String get signupEmailHint;

  /// No description provided for @signupUsernameHint.
  ///
  /// In fr, this message translates to:
  /// **'Nom d\'utilisateur'**
  String get signupUsernameHint;

  /// No description provided for @signupPasswordHint.
  ///
  /// In fr, this message translates to:
  /// **'Mot de passe'**
  String get signupPasswordHint;

  /// No description provided for @signupConfirmPasswordHint.
  ///
  /// In fr, this message translates to:
  /// **'Confirmer le mot de passe'**
  String get signupConfirmPasswordHint;

  /// No description provided for @signupEmailRequired.
  ///
  /// In fr, this message translates to:
  /// **'L\'adresse e-mail est obligatoire'**
  String get signupEmailRequired;

  /// No description provided for @signupEmailInvalid.
  ///
  /// In fr, this message translates to:
  /// **'Adresse e-mail invalide'**
  String get signupEmailInvalid;

  /// No description provided for @signupUsernameRequired.
  ///
  /// In fr, this message translates to:
  /// **'Le nom d\'utilisateur est obligatoire'**
  String get signupUsernameRequired;

  /// No description provided for @signupPasswordMinLength.
  ///
  /// In fr, this message translates to:
  /// **'6 caractères minimum'**
  String get signupPasswordMinLength;

  /// No description provided for @signupPasswordsDoNotMatch.
  ///
  /// In fr, this message translates to:
  /// **'Les mots de passe ne correspondent pas'**
  String get signupPasswordsDoNotMatch;

  /// No description provided for @signupButton.
  ///
  /// In fr, this message translates to:
  /// **'S\'inscrire'**
  String get signupButton;

  /// No description provided for @signupOr.
  ///
  /// In fr, this message translates to:
  /// **'ou'**
  String get signupOr;

  /// No description provided for @signupGoogleLabel.
  ///
  /// In fr, this message translates to:
  /// **'S\'inscrire avec Google'**
  String get signupGoogleLabel;

  /// No description provided for @signupAlreadyHaveAccount.
  ///
  /// In fr, this message translates to:
  /// **'Vous avez déjà un compte ?  '**
  String get signupAlreadyHaveAccount;

  /// No description provided for @signupSignIn.
  ///
  /// In fr, this message translates to:
  /// **'Se connecter'**
  String get signupSignIn;

  /// No description provided for @signupCreateAccountError.
  ///
  /// In fr, this message translates to:
  /// **'Impossible de créer le compte.'**
  String get signupCreateAccountError;

  /// No description provided for @signupCreateGoogleError.
  ///
  /// In fr, this message translates to:
  /// **'Impossible de créer le compte Google.'**
  String get signupCreateGoogleError;

  /// No description provided for @signupEmailAlreadyInUse.
  ///
  /// In fr, this message translates to:
  /// **'Cet e-mail est déjà utilisé.'**
  String get signupEmailAlreadyInUse;

  /// No description provided for @signupInvalidEmail.
  ///
  /// In fr, this message translates to:
  /// **'Adresse e-mail invalide.'**
  String get signupInvalidEmail;

  /// No description provided for @signupWeakPassword.
  ///
  /// In fr, this message translates to:
  /// **'Le mot de passe est trop faible.'**
  String get signupWeakPassword;

  /// No description provided for @signupOperationNotAllowed.
  ///
  /// In fr, this message translates to:
  /// **'La création de compte par e-mail n\'est pas activée.'**
  String get signupOperationNotAllowed;

  /// No description provided for @signupGenericError.
  ///
  /// In fr, this message translates to:
  /// **'Une erreur inattendue est survenue.'**
  String get signupGenericError;

  /// No description provided for @signupGoogleError.
  ///
  /// In fr, this message translates to:
  /// **'Une erreur est survenue lors de l\'inscription avec Google.'**
  String get signupGoogleError;

  /// No description provided for @signupFirebaseError.
  ///
  /// In fr, this message translates to:
  /// **'Erreur Firebase : {message}'**
  String signupFirebaseError(String message);

  /// No description provided for @pricingTitle.
  ///
  /// In fr, this message translates to:
  /// **'Abonnements'**
  String get pricingTitle;

  /// No description provided for @pricingIndividuals.
  ///
  /// In fr, this message translates to:
  /// **'Particuliers'**
  String get pricingIndividuals;

  /// No description provided for @pricingProfessionals.
  ///
  /// In fr, this message translates to:
  /// **'Professionnels'**
  String get pricingProfessionals;

  /// No description provided for @pricingInstitutions.
  ///
  /// In fr, this message translates to:
  /// **'Institutions'**
  String get pricingInstitutions;

  /// No description provided for @pricingPartners.
  ///
  /// In fr, this message translates to:
  /// **'Partenaires'**
  String get pricingPartners;

  /// No description provided for @pricingChoosePlan.
  ///
  /// In fr, this message translates to:
  /// **'Choisissez le plan qui vous convient'**
  String get pricingChoosePlan;

  /// No description provided for @pricingFreePlan.
  ///
  /// In fr, this message translates to:
  /// **'Plan Gratuit'**
  String get pricingFreePlan;

  /// No description provided for @pricingFreeDescription.
  ///
  /// In fr, this message translates to:
  /// **'Fonctionnalités limitées pour découvrir l\'application'**
  String get pricingFreeDescription;

  /// No description provided for @pricingBasicEstimate.
  ///
  /// In fr, this message translates to:
  /// **'Estimation de base d\'un projet'**
  String get pricingBasicEstimate;

  /// No description provided for @pricingLimitedMaterials.
  ///
  /// In fr, this message translates to:
  /// **'Recommandations de matériaux limitées'**
  String get pricingLimitedMaterials;

  /// No description provided for @pricingPremium.
  ///
  /// In fr, this message translates to:
  /// **'Premium'**
  String get pricingPremium;

  /// No description provided for @pricingPremiumDescription.
  ///
  /// In fr, this message translates to:
  /// **'Idéal pour les constructeurs et rénovateurs actifs'**
  String get pricingPremiumDescription;

  /// No description provided for @pricingUnlimitedProjects.
  ///
  /// In fr, this message translates to:
  /// **'Projets illimités'**
  String get pricingUnlimitedProjects;

  /// No description provided for @pricingAdvancedAnalysis.
  ///
  /// In fr, this message translates to:
  /// **'Analyses et comparaisons avancées'**
  String get pricingAdvancedAnalysis;

  /// No description provided for @pricingProjectHistory.
  ///
  /// In fr, this message translates to:
  /// **'Historique complet de vos projets'**
  String get pricingProjectHistory;

  /// No description provided for @pricingPerMonth.
  ///
  /// In fr, this message translates to:
  /// **'/mois'**
  String get pricingPerMonth;

  /// No description provided for @pricingSubscribeNow.
  ///
  /// In fr, this message translates to:
  /// **'S\'abonner maintenant'**
  String get pricingSubscribeNow;

  /// No description provided for @pricingDetailedReport.
  ///
  /// In fr, this message translates to:
  /// **'Rapport détaillé'**
  String get pricingDetailedReport;

  /// No description provided for @pricingOneProject.
  ///
  /// In fr, this message translates to:
  /// **'Pour un seul projet, sans abonnement'**
  String get pricingOneProject;

  /// No description provided for @pricingBuyReport.
  ///
  /// In fr, this message translates to:
  /// **'Acheter ce rapport'**
  String get pricingBuyReport;

  /// No description provided for @pricingForProfessionals.
  ///
  /// In fr, this message translates to:
  /// **'Solutions pour les professionnels'**
  String get pricingForProfessionals;

  /// No description provided for @pricingProfessional.
  ///
  /// In fr, this message translates to:
  /// **'Professionnel'**
  String get pricingProfessional;

  /// No description provided for @pricingArchitects.
  ///
  /// In fr, this message translates to:
  /// **'Architectes et bureaux d\'ingénierie'**
  String get pricingArchitects;

  /// No description provided for @pricingSoilClimate.
  ///
  /// In fr, this message translates to:
  /// **'Analyses avancées du sol et du climat'**
  String get pricingSoilClimate;

  /// No description provided for @pricingExportReports.
  ///
  /// In fr, this message translates to:
  /// **'Export de plans et rapports professionnels'**
  String get pricingExportReports;

  /// No description provided for @pricingPrioritySupport.
  ///
  /// In fr, this message translates to:
  /// **'Support prioritaire'**
  String get pricingPrioritySupport;

  /// No description provided for @pricingSubscribe.
  ///
  /// In fr, this message translates to:
  /// **'S\'abonner'**
  String get pricingSubscribe;

  /// No description provided for @pricingInstitutionLicences.
  ///
  /// In fr, this message translates to:
  /// **'Licences institutionnelles et promoteurs immobiliers'**
  String get pricingInstitutionLicences;

  /// No description provided for @pricingInstitutionLicence.
  ///
  /// In fr, this message translates to:
  /// **'Licence Institution / Promoteur'**
  String get pricingInstitutionLicence;

  /// No description provided for @pricingLargeProjects.
  ///
  /// In fr, this message translates to:
  /// **'Pour les grands projets'**
  String get pricingLargeProjects;

  /// No description provided for @pricingUnlimitedData.
  ///
  /// In fr, this message translates to:
  /// **'Accès illimité à toutes les données'**
  String get pricingUnlimitedData;

  /// No description provided for @pricingDedicatedApi.
  ///
  /// In fr, this message translates to:
  /// **'API dédiée pour intégrer les données'**
  String get pricingDedicatedApi;

  /// No description provided for @pricingAccountManager.
  ///
  /// In fr, this message translates to:
  /// **'Gestionnaire de compte dédié'**
  String get pricingAccountManager;

  /// No description provided for @pricingPerContractYear.
  ///
  /// In fr, this message translates to:
  /// **'/contrat/an'**
  String get pricingPerContractYear;

  /// No description provided for @pricingRequestQuote.
  ///
  /// In fr, this message translates to:
  /// **'Demander un devis'**
  String get pricingRequestQuote;

  /// No description provided for @pricingQuoteEmailSubject.
  ///
  /// In fr, this message translates to:
  /// **'Demande de devis - Contrat Institutionnel'**
  String get pricingQuoteEmailSubject;

  /// No description provided for @pricingQuoteEmailBody.
  ///
  /// In fr, this message translates to:
  /// **'Bonjour,\n\nJe souhaite demander un devis pour une licence institutionnelle / promoteur.\nMerci de me recontacter avec les détails et les conditions.\n\nCordialement,'**
  String get pricingQuoteEmailBody;

  /// No description provided for @pricingPartnerProgram.
  ///
  /// In fr, this message translates to:
  /// **'Programme partenaires'**
  String get pricingPartnerProgram;

  /// No description provided for @pricingPartner.
  ///
  /// In fr, this message translates to:
  /// **'Partenaire'**
  String get pricingPartner;

  /// No description provided for @pricingPartnerDescription.
  ///
  /// In fr, this message translates to:
  /// **'Fournisseurs de matériaux, pépinières et prestataires'**
  String get pricingPartnerDescription;

  /// No description provided for @pricingQualifiedLeads.
  ///
  /// In fr, this message translates to:
  /// **'Recommandations qualifiées (leads)'**
  String get pricingQualifiedLeads;

  /// No description provided for @pricingSponsoredAds.
  ///
  /// In fr, this message translates to:
  /// **'Annonces sponsorisées dans les résultats'**
  String get pricingSponsoredAds;

  /// No description provided for @pricingSponsoredLabel.
  ///
  /// In fr, this message translates to:
  /// **'Toujours étiquetées « Sponsorisé »'**
  String get pricingSponsoredLabel;

  /// No description provided for @pricingSponsoredNotice.
  ///
  /// In fr, this message translates to:
  /// **'Les contenus sponsorisés sont clairement signalés afin de garantir l\'impartialité des recommandations.'**
  String get pricingSponsoredNotice;

  /// No description provided for @pricingBecomePartner.
  ///
  /// In fr, this message translates to:
  /// **'Devenir partenaire'**
  String get pricingBecomePartner;

  /// No description provided for @pricingPartnerEmailSubject.
  ///
  /// In fr, this message translates to:
  /// **'Demande de partenariat'**
  String get pricingPartnerEmailSubject;

  /// No description provided for @pricingPartnerEmailBody.
  ///
  /// In fr, this message translates to:
  /// **'Bonjour,\n\nJe souhaite rejoindre votre programme de partenaires (fournisseur, pépinière ou prestataire).\nMerci de me recontacter pour discuter des modalités.\n\nCordialement,'**
  String get pricingPartnerEmailBody;

  /// No description provided for @pricingEmailAppError.
  ///
  /// In fr, this message translates to:
  /// **'Impossible d\'ouvrir l\'application de messagerie.'**
  String get pricingEmailAppError;

  /// No description provided for @paymentTitle.
  ///
  /// In fr, this message translates to:
  /// **'Paiement'**
  String get paymentTitle;

  /// No description provided for @paymentCardHolder.
  ///
  /// In fr, this message translates to:
  /// **'Nom du titulaire'**
  String get paymentCardHolder;

  /// No description provided for @paymentCardHolderHint.
  ///
  /// In fr, this message translates to:
  /// **'NOM DU TITULAIRE'**
  String get paymentCardHolderHint;

  /// No description provided for @paymentCardNumber.
  ///
  /// In fr, this message translates to:
  /// **'Numéro de carte'**
  String get paymentCardNumber;

  /// No description provided for @paymentCardNumberHint.
  ///
  /// In fr, this message translates to:
  /// **'0000 0000 0000 0000'**
  String get paymentCardNumberHint;

  /// No description provided for @paymentExpiry.
  ///
  /// In fr, this message translates to:
  /// **'Expiration'**
  String get paymentExpiry;

  /// No description provided for @paymentExpiryHint.
  ///
  /// In fr, this message translates to:
  /// **'MM/AA'**
  String get paymentExpiryHint;

  /// No description provided for @paymentCvv.
  ///
  /// In fr, this message translates to:
  /// **'CVV'**
  String get paymentCvv;

  /// No description provided for @paymentCvvHint.
  ///
  /// In fr, this message translates to:
  /// **'•••'**
  String get paymentCvvHint;

  /// No description provided for @paymentEnterCardHolder.
  ///
  /// In fr, this message translates to:
  /// **'Entrez le nom figurant sur la carte'**
  String get paymentEnterCardHolder;

  /// No description provided for @paymentCardNumberLength.
  ///
  /// In fr, this message translates to:
  /// **'Le numéro doit contenir 16 chiffres'**
  String get paymentCardNumberLength;

  /// No description provided for @paymentCvvLength.
  ///
  /// In fr, this message translates to:
  /// **'3 chiffres'**
  String get paymentCvvLength;

  /// No description provided for @paymentExpiryFormat.
  ///
  /// In fr, this message translates to:
  /// **'Format MM/AA'**
  String get paymentExpiryFormat;

  /// No description provided for @paymentInvalidMonth.
  ///
  /// In fr, this message translates to:
  /// **'Mois invalide'**
  String get paymentInvalidMonth;

  /// No description provided for @paymentCardExpired.
  ///
  /// In fr, this message translates to:
  /// **'Carte expirée'**
  String get paymentCardExpired;

  /// No description provided for @paymentButton.
  ///
  /// In fr, this message translates to:
  /// **'Payer {amount} DZD'**
  String paymentButton(String amount);

  /// No description provided for @paymentSecureNotice.
  ///
  /// In fr, this message translates to:
  /// **'Paiement sécurisé par carte Edahabia'**
  String get paymentSecureNotice;

  /// No description provided for @paymentSimulatedTitle.
  ///
  /// In fr, this message translates to:
  /// **'Paiement simulé'**
  String get paymentSimulatedTitle;

  /// No description provided for @paymentSimulatedMessage.
  ///
  /// In fr, this message translates to:
  /// **'Le formulaire est valide. Le paiement de {amount} DZD pour « {plan} » sera effectif une fois la passerelle de paiement connectée.'**
  String paymentSimulatedMessage(String amount, String plan);

  /// No description provided for @paymentOk.
  ///
  /// In fr, this message translates to:
  /// **'OK'**
  String get paymentOk;

  /// No description provided for @paymentOneTime.
  ///
  /// In fr, this message translates to:
  /// **'paiement unique'**
  String get paymentOneTime;

  /// No description provided for @paymentMonth.
  ///
  /// In fr, this message translates to:
  /// **'par mois'**
  String get paymentMonth;

  /// No description provided for @paymentCardNamePlaceholder.
  ///
  /// In fr, this message translates to:
  /// **'NOM DU TITULAIRE'**
  String get paymentCardNamePlaceholder;

  /// No description provided for @settings.
  ///
  /// In fr, this message translates to:
  /// **'Paramètres'**
  String get settings;

  /// No description provided for @preferences.
  ///
  /// In fr, this message translates to:
  /// **'Préférences'**
  String get preferences;

  /// No description provided for @language.
  ///
  /// In fr, this message translates to:
  /// **'Langue'**
  String get language;

  /// No description provided for @chooseLanguage.
  ///
  /// In fr, this message translates to:
  /// **'Choisir la langue'**
  String get chooseLanguage;

  /// No description provided for @notifications.
  ///
  /// In fr, this message translates to:
  /// **'Notifications'**
  String get notifications;

  /// No description provided for @subscription.
  ///
  /// In fr, this message translates to:
  /// **'Abonnement'**
  String get subscription;

  /// No description provided for @goPremium.
  ///
  /// In fr, this message translates to:
  /// **'Passer à Premium'**
  String get goPremium;

  /// No description provided for @viewPricing.
  ///
  /// In fr, this message translates to:
  /// **'Voir les tarifs'**
  String get viewPricing;

  /// No description provided for @support.
  ///
  /// In fr, this message translates to:
  /// **'Assistance'**
  String get support;

  /// No description provided for @helpSupport.
  ///
  /// In fr, this message translates to:
  /// **'Aide et assistance'**
  String get helpSupport;

  /// No description provided for @aboutEcoBuild.
  ///
  /// In fr, this message translates to:
  /// **'À propos d\'Eco-Build'**
  String get aboutEcoBuild;

  /// No description provided for @logout.
  ///
  /// In fr, this message translates to:
  /// **'Se déconnecter'**
  String get logout;

  /// No description provided for @logoutTitle.
  ///
  /// In fr, this message translates to:
  /// **'Voulez-vous vous déconnecter ?'**
  String get logoutTitle;

  /// No description provided for @logoutMessage.
  ///
  /// In fr, this message translates to:
  /// **'Vous devrez vous reconnecter pour consulter vos projets.'**
  String get logoutMessage;

  /// No description provided for @allowNotifications.
  ///
  /// In fr, this message translates to:
  /// **'Autoriser les notifications'**
  String get allowNotifications;

  /// No description provided for @allowNotificationsDesc.
  ///
  /// In fr, this message translates to:
  /// **'Activer ou désactiver toutes les notifications.'**
  String get allowNotificationsDesc;

  /// No description provided for @notificationTypes.
  ///
  /// In fr, this message translates to:
  /// **'Types de notifications'**
  String get notificationTypes;

  /// No description provided for @analysisResults.
  ///
  /// In fr, this message translates to:
  /// **'Résultats de l\'analyse'**
  String get analysisResults;

  /// No description provided for @analysisResultsDesc.
  ///
  /// In fr, this message translates to:
  /// **'Lorsque l’analyse de votre terrain est terminée.'**
  String get analysisResultsDesc;

  /// No description provided for @maintenanceReminders.
  ///
  /// In fr, this message translates to:
  /// **'Rappels d’entretien'**
  String get maintenanceReminders;

  /// No description provided for @maintenanceRemindersDesc.
  ///
  /// In fr, this message translates to:
  /// **'Arrosage et tâches saisonnières.'**
  String get maintenanceRemindersDesc;

  /// No description provided for @tipsAndNews.
  ///
  /// In fr, this message translates to:
  /// **'Conseils et actualités'**
  String get tipsAndNews;

  /// No description provided for @tipsAndNewsDesc.
  ///
  /// In fr, this message translates to:
  /// **'Des conseils ponctuels pour votre projet.'**
  String get tipsAndNewsDesc;

  /// No description provided for @faqPhotoQuestion.
  ///
  /// In fr, this message translates to:
  /// **'Quelle photo convient le mieux pour une analyse ?'**
  String get faqPhotoQuestion;

  /// No description provided for @faqPhotoAnswer.
  ///
  /// In fr, this message translates to:
  /// **'Une photo nette, prise à la lumière du jour, montrant toute la zone. Évitez les ombres prononcées et veillez, si possible, à inclure l’horizon dans le cadre.'**
  String get faqPhotoAnswer;

  /// No description provided for @faqLocationQuestion.
  ///
  /// In fr, this message translates to:
  /// **'Pourquoi avez-vous besoin de ma localisation ?'**
  String get faqLocationQuestion;

  /// No description provided for @faqLocationAnswer.
  ///
  /// In fr, this message translates to:
  /// **'Le climat, les précipitations et le type de sol varient selon les endroits. Votre localisation nous permet donc de vous fournir des recommandations adaptées à votre terrain.'**
  String get faqLocationAnswer;

  /// No description provided for @faqUsernameQuestion.
  ///
  /// In fr, this message translates to:
  /// **'Puis-je modifier mon nom d’utilisateur ?'**
  String get faqUsernameQuestion;

  /// No description provided for @faqUsernameAnswer.
  ///
  /// In fr, this message translates to:
  /// **'Oui. Ouvrez les paramètres, appuyez sur votre profil, puis choisissez « Modifier le nom d’utilisateur ».'**
  String get faqUsernameAnswer;

  /// No description provided for @faqLogoutQuestion.
  ///
  /// In fr, this message translates to:
  /// **'Comment puis-je me déconnecter ?'**
  String get faqLogoutQuestion;

  /// No description provided for @faqLogoutAnswer.
  ///
  /// In fr, this message translates to:
  /// **'Accédez aux paramètres, puis appuyez sur « Se déconnecter » en bas de la page.'**
  String get faqLogoutAnswer;

  /// No description provided for @frequentlyAskedQuestions.
  ///
  /// In fr, this message translates to:
  /// **'Questions fréquentes'**
  String get frequentlyAskedQuestions;

  /// No description provided for @needMoreHelp.
  ///
  /// In fr, this message translates to:
  /// **'Vous avez encore besoin d’aide ?'**
  String get needMoreHelp;

  /// No description provided for @contactOurTeam.
  ///
  /// In fr, this message translates to:
  /// **'Contactez notre équipe'**
  String get contactOurTeam;

  /// No description provided for @contactTeamDesc.
  ///
  /// In fr, this message translates to:
  /// **'Envoyez-nous un message et nous vous répondrons par e-mail.'**
  String get contactTeamDesc;

  /// No description provided for @supportEmailCopied.
  ///
  /// In fr, this message translates to:
  /// **'Adresse e-mail de l’assistance copiée'**
  String get supportEmailCopied;

  /// No description provided for @aboutEcoBuildDescription.
  ///
  /// In fr, this message translates to:
  /// **'Eco-Build vous aide à mieux comprendre votre terrain et à le transformer en un jardin, verger ou une exploitation agricole durable. Partagez une photo, un emplacement et un objectif, puis recevez des recommandations claires et pratiques, faciles à comprendre.'**
  String get aboutEcoBuildDescription;

  /// No description provided for @profile.
  ///
  /// In fr, this message translates to:
  /// **'Profil'**
  String get profile;

  /// No description provided for @defaultUsername.
  ///
  /// In fr, this message translates to:
  /// **'Utilisateur'**
  String get defaultUsername;

  /// No description provided for @connectedWithGoogle.
  ///
  /// In fr, this message translates to:
  /// **'Connecté avec Google'**
  String get connectedWithGoogle;

  /// No description provided for @emailAccount.
  ///
  /// In fr, this message translates to:
  /// **'Compte e-mail'**
  String get emailAccount;

  /// No description provided for @accountInformation.
  ///
  /// In fr, this message translates to:
  /// **'Informations du compte'**
  String get accountInformation;

  /// No description provided for @username.
  ///
  /// In fr, this message translates to:
  /// **'Nom d’utilisateur'**
  String get username;

  /// No description provided for @email.
  ///
  /// In fr, this message translates to:
  /// **'E-mail'**
  String get email;

  /// No description provided for @loginMethod.
  ///
  /// In fr, this message translates to:
  /// **'Méthode de connexion'**
  String get loginMethod;

  /// No description provided for @emailAndPassword.
  ///
  /// In fr, this message translates to:
  /// **'E-mail et mot de passe'**
  String get emailAndPassword;

  /// No description provided for @memberSince.
  ///
  /// In fr, this message translates to:
  /// **'Membre depuis'**
  String get memberSince;

  /// No description provided for @editUsername.
  ///
  /// In fr, this message translates to:
  /// **'Modifier le nom d’utilisateur'**
  String get editUsername;

  /// No description provided for @usernameRequired.
  ///
  /// In fr, this message translates to:
  /// **'Nom d’utilisateur requis'**
  String get usernameRequired;

  /// No description provided for @usernameSaved.
  ///
  /// In fr, this message translates to:
  /// **'Nom d’utilisateur enregistré'**
  String get usernameSaved;

  /// No description provided for @usernameSaveError.
  ///
  /// In fr, this message translates to:
  /// **'Impossible d\'enregistrer votre nom d\'utilisateur. Vérifiez votre connexion et réessayez.'**
  String get usernameSaveError;

  /// No description provided for @saveChanges.
  ///
  /// In fr, this message translates to:
  /// **'Enregistrer les modifications'**
  String get saveChanges;

  /// No description provided for @monthJan.
  ///
  /// In fr, this message translates to:
  /// **'janv.'**
  String get monthJan;

  /// No description provided for @monthFeb.
  ///
  /// In fr, this message translates to:
  /// **'févr.'**
  String get monthFeb;

  /// No description provided for @monthMar.
  ///
  /// In fr, this message translates to:
  /// **'mars'**
  String get monthMar;

  /// No description provided for @monthApr.
  ///
  /// In fr, this message translates to:
  /// **'avr.'**
  String get monthApr;

  /// No description provided for @monthMay.
  ///
  /// In fr, this message translates to:
  /// **'mai'**
  String get monthMay;

  /// No description provided for @monthJun.
  ///
  /// In fr, this message translates to:
  /// **'juin'**
  String get monthJun;

  /// No description provided for @monthJul.
  ///
  /// In fr, this message translates to:
  /// **'juil.'**
  String get monthJul;

  /// No description provided for @monthAug.
  ///
  /// In fr, this message translates to:
  /// **'août'**
  String get monthAug;

  /// No description provided for @monthSep.
  ///
  /// In fr, this message translates to:
  /// **'sept.'**
  String get monthSep;

  /// No description provided for @monthOct.
  ///
  /// In fr, this message translates to:
  /// **'oct.'**
  String get monthOct;

  /// No description provided for @monthNov.
  ///
  /// In fr, this message translates to:
  /// **'nov.'**
  String get monthNov;

  /// No description provided for @monthDec.
  ///
  /// In fr, this message translates to:
  /// **'déc.'**
  String get monthDec;

  /// No description provided for @store.
  ///
  /// In fr, this message translates to:
  /// **'Boutique'**
  String get store;

  /// No description provided for @noMaterials.
  ///
  /// In fr, this message translates to:
  /// **'Aucun matériau pour le moment.'**
  String get noMaterials;

  /// No description provided for @searchMaterial.
  ///
  /// In fr, this message translates to:
  /// **'Rechercher un matériau'**
  String get searchMaterial;

  /// No description provided for @allMaterials.
  ///
  /// In fr, this message translates to:
  /// **'Tous'**
  String get allMaterials;

  /// No description provided for @recommended.
  ///
  /// In fr, this message translates to:
  /// **'Recommandés'**
  String get recommended;

  /// No description provided for @noResults.
  ///
  /// In fr, this message translates to:
  /// **'Aucun résultat.'**
  String get noResults;

  /// No description provided for @priceNotPublished.
  ///
  /// In fr, this message translates to:
  /// **'Prix non publié'**
  String get priceNotPublished;

  /// No description provided for @ecoAffordable.
  ///
  /// In fr, this message translates to:
  /// **'Écologique et abordable'**
  String get ecoAffordable;

  /// No description provided for @sustainability.
  ///
  /// In fr, this message translates to:
  /// **'Durabilité'**
  String get sustainability;

  /// No description provided for @unit.
  ///
  /// In fr, this message translates to:
  /// **'unité'**
  String get unit;

  /// No description provided for @usage.
  ///
  /// In fr, this message translates to:
  /// **'Usage'**
  String get usage;

  /// No description provided for @origin.
  ///
  /// In fr, this message translates to:
  /// **'Origine'**
  String get origin;

  /// No description provided for @priceRange.
  ///
  /// In fr, this message translates to:
  /// **'Fourchette de prix'**
  String get priceRange;

  /// No description provided for @priceStatus.
  ///
  /// In fr, this message translates to:
  /// **'Statut du prix'**
  String get priceStatus;

  /// No description provided for @confidence.
  ///
  /// In fr, this message translates to:
  /// **'Confiance'**
  String get confidence;

  /// No description provided for @thermalConductivity.
  ///
  /// In fr, this message translates to:
  /// **'Conductivité thermique λ'**
  String get thermalConductivity;

  /// No description provided for @embodiedCO2.
  ///
  /// In fr, this message translates to:
  /// **'CO₂ incorporé'**
  String get embodiedCO2;

  /// No description provided for @annabaNotes.
  ///
  /// In fr, this message translates to:
  /// **'Notes pour Annaba'**
  String get annabaNotes;

  /// No description provided for @conversations.
  ///
  /// In fr, this message translates to:
  /// **'Conversations'**
  String get conversations;

  /// No description provided for @assistantEcoBuild.
  ///
  /// In fr, this message translates to:
  /// **'Assistant EcoBuild'**
  String get assistantEcoBuild;

  /// No description provided for @parcels.
  ///
  /// In fr, this message translates to:
  /// **'parcelles'**
  String get parcels;

  /// No description provided for @loadingData.
  ///
  /// In fr, this message translates to:
  /// **'Chargement des données…'**
  String get loadingData;

  /// No description provided for @newConversation.
  ///
  /// In fr, this message translates to:
  /// **'Nouvelle conversation'**
  String get newConversation;

  /// No description provided for @suggestionAnalyzeParcel.
  ///
  /// In fr, this message translates to:
  /// **'Analyser l’îlot 1, la parcelle 25, référence cadastrale 77'**
  String get suggestionAnalyzeParcel;

  /// No description provided for @suggestionFoundations.
  ///
  /// In fr, this message translates to:
  /// **'Quelles fondations conviennent à un sol argileux ?'**
  String get suggestionFoundations;

  /// No description provided for @apiKeyMissing.
  ///
  /// In fr, this message translates to:
  /// **'Clé API absente. Ajoutez ECOBUILD_CHAT_KEY dans env.json, puis relancez avec --dart-define-from-file=env.json.'**
  String get apiKeyMissing;

  /// No description provided for @serviceUnavailable.
  ///
  /// In fr, this message translates to:
  /// **'Le service ne répond pas pour le moment. Réessayez dans un instant.'**
  String get serviceUnavailable;

  /// No description provided for @connectionError.
  ///
  /// In fr, this message translates to:
  /// **'Connexion impossible. Vérifiez votre accès Internet et réessayez.'**
  String get connectionError;

  /// No description provided for @askAboutParcel.
  ///
  /// In fr, this message translates to:
  /// **'Posez une question sur une parcelle'**
  String get askAboutParcel;

  /// No description provided for @emptyChatDescription.
  ///
  /// In fr, this message translates to:
  /// **'Saisissez l’îlot, la parcelle et la référence cadastrale (ex. : 1 25 77), ou le nom d’une rue. Je m’appuie sur le dataset et complète avec mes connaissances en construction lorsque les données ne suffisent pas.'**
  String get emptyChatDescription;

  /// No description provided for @chatInputHint.
  ///
  /// In fr, this message translates to:
  /// **'Îlot, parcelle et référence cadastrale (1 25 77), rue ou question…'**
  String get chatInputHint;

  /// No description provided for @loading.
  ///
  /// In fr, this message translates to:
  /// **'Chargement…'**
  String get loading;

  /// No description provided for @noPastConversations.
  ///
  /// In fr, this message translates to:
  /// **'Vos anciennes conversations apparaîtront ici.'**
  String get noPastConversations;

  /// No description provided for @islet.
  ///
  /// In fr, this message translates to:
  /// **'Îlot'**
  String get islet;

  /// No description provided for @takePhoto.
  ///
  /// In fr, this message translates to:
  /// **'Prendre une photo'**
  String get takePhoto;

  /// No description provided for @chooseFromGallery.
  ///
  /// In fr, this message translates to:
  /// **'Choisir dans la galerie'**
  String get chooseFromGallery;

  /// No description provided for @removePhoto.
  ///
  /// In fr, this message translates to:
  /// **'Supprimer la photo'**
  String get removePhoto;

  /// No description provided for @whatWouldYouLikeToBuild.
  ///
  /// In fr, this message translates to:
  /// **'Que souhaitez-vous construire ?'**
  String get whatWouldYouLikeToBuild;

  /// No description provided for @alreadyBuiltParcel.
  ///
  /// In fr, this message translates to:
  /// **'Parcelle déjà bâtie'**
  String get alreadyBuiltParcel;

  /// No description provided for @levelsNotSpecified.
  ///
  /// In fr, this message translates to:
  /// **'niveaux non renseignés'**
  String get levelsNotSpecified;

  /// No description provided for @alreadyBuiltParcelMessage.
  ///
  /// In fr, this message translates to:
  /// **'Cette parcelle porte déjà un bâtiment ({levels}). Voulez-vous le démolir et reconstruire, ou le conserver et l\'étendre ?'**
  String alreadyBuiltParcelMessage(String levels);

  /// No description provided for @demolish.
  ///
  /// In fr, this message translates to:
  /// **'Démolir'**
  String get demolish;

  /// No description provided for @keepAndExtend.
  ///
  /// In fr, this message translates to:
  /// **'Conserver / étendre'**
  String get keepAndExtend;

  /// No description provided for @presentYourLand.
  ///
  /// In fr, this message translates to:
  /// **'Présentez-nous votre terrain'**
  String get presentYourLand;

  /// No description provided for @analysePageDescription.
  ///
  /// In fr, this message translates to:
  /// **'Sélectionnez votre parcelle (îlot + numéro), votre projet et, si vous le souhaitez, une photo.'**
  String get analysePageDescription;

  /// No description provided for @chooseYourParcel.
  ///
  /// In fr, this message translates to:
  /// **'Choisir votre parcelle (îlot + numéro)'**
  String get chooseYourParcel;

  /// No description provided for @soilLabel.
  ///
  /// In fr, this message translates to:
  /// **'Sol'**
  String get soilLabel;

  /// No description provided for @chooseConstructionType.
  ///
  /// In fr, this message translates to:
  /// **'Choisir le type de construction souhaité'**
  String get chooseConstructionType;

  /// No description provided for @addLandPhoto.
  ///
  /// In fr, this message translates to:
  /// **'Ajouter une photo de votre terrain (facultatif)'**
  String get addLandPhoto;

  /// No description provided for @landPhotoDescription.
  ///
  /// In fr, this message translates to:
  /// **'Vue depuis la rue montrant toute la largeur du terrain'**
  String get landPhotoDescription;

  /// No description provided for @editPhoto.
  ///
  /// In fr, this message translates to:
  /// **'Modifier'**
  String get editPhoto;

  /// No description provided for @selectParcelAndConstruction.
  ///
  /// In fr, this message translates to:
  /// **'Sélectionnez une parcelle et un type de construction pour continuer.'**
  String get selectParcelAndConstruction;

  /// No description provided for @goalVilla.
  ///
  /// In fr, this message translates to:
  /// **'Villa individuelle'**
  String get goalVilla;

  /// No description provided for @goalFamilyConstruction.
  ///
  /// In fr, this message translates to:
  /// **'Auto-construction familiale (R+1 / R+2)'**
  String get goalFamilyConstruction;

  /// No description provided for @goalApartment.
  ///
  /// In fr, this message translates to:
  /// **'Immeuble résidentiel (R+3 et plus)'**
  String get goalApartment;

  /// No description provided for @goalCommercialHousing.
  ///
  /// In fr, this message translates to:
  /// **'Commerce + logement'**
  String get goalCommercialHousing;

  /// No description provided for @goalRuralHouse.
  ///
  /// In fr, this message translates to:
  /// **'Maison rurale / de montagne'**
  String get goalRuralHouse;

  /// No description provided for @goalSaharanHouse.
  ///
  /// In fr, this message translates to:
  /// **'Maison saharienne (à patio)'**
  String get goalSaharanHouse;

  /// No description provided for @goalExtension.
  ///
  /// In fr, this message translates to:
  /// **'Extension / surélévation'**
  String get goalExtension;

  /// No description provided for @goalAgriculturalHangar.
  ///
  /// In fr, this message translates to:
  /// **'Hangar agricole / atelier'**
  String get goalAgriculturalHangar;

  /// No description provided for @download.
  ///
  /// In fr, this message translates to:
  /// **'Télécharger'**
  String get download;

  /// No description provided for @recommendationsUnavailable.
  ///
  /// In fr, this message translates to:
  /// **'Recommandations matériaux et jardin indisponibles.'**
  String get recommendationsUnavailable;

  /// No description provided for @graphicalRepresentations.
  ///
  /// In fr, this message translates to:
  /// **'Représentations graphiques'**
  String get graphicalRepresentations;

  /// No description provided for @dataUsed.
  ///
  /// In fr, this message translates to:
  /// **'Données utilisées'**
  String get dataUsed;

  /// No description provided for @ourRecommendations.
  ///
  /// In fr, this message translates to:
  /// **'Ce que nous recommandons'**
  String get ourRecommendations;

  /// No description provided for @verdict.
  ///
  /// In fr, this message translates to:
  /// **'Verdict'**
  String get verdict;

  /// No description provided for @verdictLine.
  ///
  /// In fr, this message translates to:
  /// **'Verdict : faisabilité {status}'**
  String verdictLine(Object status);

  /// No description provided for @analysisDisclaimer.
  ///
  /// In fr, this message translates to:
  /// **'Analyse préliminaire à titre indicatif. Elle ne remplace ni l\'étude géotechnique, ni le certificat d\'urbanisme, ni l\'intervention d\'un architecte ou d\'un bureau d\'études.'**
  String get analysisDisclaimer;

  /// No description provided for @parcelPlanTitle.
  ///
  /// In fr, this message translates to:
  /// **'Plan de la parcelle (schéma 2D)'**
  String get parcelPlanTitle;

  /// No description provided for @parcelPlanCaption.
  ///
  /// In fr, this message translates to:
  /// **'Zone orange = retraits, pointillés = emprise constructible.'**
  String get parcelPlanCaption;

  /// No description provided for @sunSectionTitle.
  ///
  /// In fr, this message translates to:
  /// **'Coupe solaire : protection de la façade'**
  String get sunSectionTitle;

  /// No description provided for @sunSectionCaption.
  ///
  /// In fr, this message translates to:
  /// **'Le débord laisse entrer le soleil d\'hiver et bloque celui d\'été.'**
  String get sunSectionCaption;

  /// No description provided for @sunSummer.
  ///
  /// In fr, this message translates to:
  /// **'Été 77°'**
  String get sunSummer;

  /// No description provided for @sunWinter.
  ///
  /// In fr, this message translates to:
  /// **'Hiver 30°'**
  String get sunWinter;

  /// No description provided for @sunGroundFloor.
  ///
  /// In fr, this message translates to:
  /// **'RDC'**
  String get sunGroundFloor;

  /// No description provided for @sunUpperFloor.
  ///
  /// In fr, this message translates to:
  /// **'R+'**
  String get sunUpperFloor;

  /// No description provided for @sunFacadeDescription.
  ///
  /// In fr, this message translates to:
  /// **'Façade {direction} · fenêtre 2 m · débord 0,50 m'**
  String sunFacadeDescription(Object direction);

  /// No description provided for @window2m.
  ///
  /// In fr, this message translates to:
  /// **'fenêtre 2 m · débord 0,50 m'**
  String get window2m;

  /// No description provided for @footprintChartTitle.
  ///
  /// In fr, this message translates to:
  /// **'Emprise au sol'**
  String get footprintChartTitle;

  /// No description provided for @floorAreaChartTitle.
  ///
  /// In fr, this message translates to:
  /// **'Surface de plancher'**
  String get floorAreaChartTitle;

  /// No description provided for @floorAreaChartCaption.
  ///
  /// In fr, this message translates to:
  /// **'Chaque niveau occupe toute l\'emprise.'**
  String get floorAreaChartCaption;

  /// No description provided for @parcelArea.
  ///
  /// In fr, this message translates to:
  /// **'Surface de la parcelle'**
  String get parcelArea;

  /// No description provided for @maxFootprint.
  ///
  /// In fr, this message translates to:
  /// **'Emprise maximale (CES)'**
  String get maxFootprint;

  /// No description provided for @buildableFootprint.
  ///
  /// In fr, this message translates to:
  /// **'Emprise constructible'**
  String get buildableFootprint;

  /// No description provided for @existingFootprint.
  ///
  /// In fr, this message translates to:
  /// **'Emprise existante'**
  String get existingFootprint;

  /// No description provided for @maxFloorArea.
  ///
  /// In fr, this message translates to:
  /// **'Plancher maximal (COS)'**
  String get maxFloorArea;

  /// No description provided for @projectLevels.
  ///
  /// In fr, this message translates to:
  /// **'Projet {levels}'**
  String projectLevels(Object levels);

  /// No description provided for @synthesis.
  ///
  /// In fr, this message translates to:
  /// **'Synthèse'**
  String get synthesis;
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
      <String>['ar', 'en', 'fr'].contains(locale.languageCode);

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
    case 'fr':
      return AppLocalizationsFr();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
