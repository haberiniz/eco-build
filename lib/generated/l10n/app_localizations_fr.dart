// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get onboardingTitle1 => 'Analyse ton terrain\nen une photo';

  @override
  String get onboardingDesc1 =>
      'Prends une photo de ton site : l\'app détecte l\'orientation, la végétation, la pente et les bâtiments voisins pour toi.';

  @override
  String get onboardingTitle2 => 'Des conseils climat\n100% locaux';

  @override
  String get onboardingDesc2 =>
      'Entre ta localisation et reçois 3 à 5 conseils concrets : pluie, vents dominants, chaleur, nature du sol.';

  @override
  String get onboardingTitle3 => 'Des idées de projets\nadaptées à TON site';

  @override
  String get onboardingDesc3 =>
      'Maison, extension, abri de jardin ou espace public : reçois 3 idées pensées spécialement pour ton terrain.';

  @override
  String get skip => 'Passer';

  @override
  String get start => 'Commencer';

  @override
  String get next => 'Suivant';

  @override
  String get imageMissing => 'Image introuvable :';

  @override
  String get welcomeHome => 'Bienvenue sur Eco-Build';

  @override
  String get homeSubtitle => 'Construisons quelque chose ensemble.';

  @override
  String get discoverLand => 'Découvrez votre terrain\navant de construire.';

  @override
  String get heroDescription =>
      'Importez une photo, indiquez un emplacement et votre objectif. Nous nous occupons de l’analyse.';

  @override
  String get startAnalysis => 'Commencer l’analyse';

  @override
  String get getStarted => 'Commencer';

  @override
  String get goodToKnow => 'Bon à savoir';

  @override
  String get takeLandPhoto => 'Prenez une photo de votre terrain';

  @override
  String get photoTip =>
      'Une photo claire prise à la lumière du jour est idéale.';

  @override
  String get enterLocation => 'Indiquez sa localisation';

  @override
  String get locationTip =>
      'Le climat et les caractéristiques du sol dépendent de la localisation.';

  @override
  String get chooseBuildingType => 'Choisissez votre type de construction';

  @override
  String get buildingTypeTip =>
      'Villas, appartements, immeubles résidentiels et bâtiments commerciaux.';

  @override
  String get tipUrbanTitle => 'Planification urbaine intelligente';

  @override
  String get tipUrbanDesc =>
      'Découvrez les règles locales de zonage, les hauteurs autorisées des bâtiments et les restrictions de construction avant de choisir votre projet.';

  @override
  String get tipSoilTitle => 'Analyse du sol et des risques';

  @override
  String get tipSoilDesc =>
      'Comprenez les caractéristiques du sol et identifiez les risques potentiels tels que les inondations, l’activité sismique et l’instabilité du terrain.';

  @override
  String get tipArchitectureTitle => 'Architecture durable';

  @override
  String get tipArchitectureDesc =>
      'Découvrez des solutions architecturales adaptées au climat, qui améliorent l’efficacité énergétique, réduisent la consommation des ressources et favorisent une construction durable.';

  @override
  String myRecommendations(int count) {
    return 'Mes recommandations ($count)';
  }

  @override
  String get parcelNotFound => 'Parcelle introuvable dans le dataset.';

  @override
  String get deleteRecommendationTitle => 'Supprimer la recommandation ?';

  @override
  String get cancel => 'Annuler';

  @override
  String get delete => 'Supprimer';

  @override
  String get analysis => 'Analyse';

  @override
  String get withPhoto => 'Avec photo';

  @override
  String get viewRecommendation => 'Voir la recommandation';

  @override
  String get signInTitle => 'Content de te revoir';

  @override
  String get signInSubtitle => 'Reprends là où tu t\'es arrêté';

  @override
  String get emailHint => 'Adresse e-mail';

  @override
  String get passwordHint => 'Mot de passe';

  @override
  String get emailRequired => 'E-mail requis';

  @override
  String get emailInvalid => 'E-mail invalide';

  @override
  String get passwordRequired => 'Mot de passe requis';

  @override
  String get signIn => 'Se connecter';

  @override
  String get or => 'ou';

  @override
  String get noAccount => 'Vous n\'avez pas de compte ?  ';

  @override
  String get signUp => 'S\'inscrire';

  @override
  String get errorPrefix => 'Erreur';

  @override
  String get loginImpossible => 'Impossible de se connecter.';

  @override
  String get googleLoginImpossible => 'Impossible de se connecter avec Google.';

  @override
  String get userNotFound => 'Aucun compte trouvé avec cet e-mail.';

  @override
  String get wrongPassword => 'Mot de passe incorrect.';

  @override
  String get invalidCredential => 'E-mail ou mot de passe incorrect.';

  @override
  String get invalidEmail => 'Adresse e-mail invalide.';

  @override
  String get userDisabled => 'Ce compte a été désactivé.';

  @override
  String get tooManyRequests => 'Trop de tentatives. Réessayez plus tard.';

  @override
  String get generalError => 'Une erreur inattendue est survenue.';

  @override
  String get googleSignInError => 'Erreur lors de la connexion avec Google.';

  @override
  String get signupTitle => 'Ton projet commence ici';

  @override
  String get signupSubtitle => 'Fais le premier pas';

  @override
  String get signupEmailHint => 'E-mail';

  @override
  String get signupUsernameHint => 'Nom d\'utilisateur';

  @override
  String get signupPasswordHint => 'Mot de passe';

  @override
  String get signupConfirmPasswordHint => 'Confirmer le mot de passe';

  @override
  String get signupEmailRequired => 'L\'adresse e-mail est obligatoire';

  @override
  String get signupEmailInvalid => 'Adresse e-mail invalide';

  @override
  String get signupUsernameRequired => 'Le nom d\'utilisateur est obligatoire';

  @override
  String get signupPasswordMinLength => '6 caractères minimum';

  @override
  String get signupPasswordsDoNotMatch =>
      'Les mots de passe ne correspondent pas';

  @override
  String get signupButton => 'S\'inscrire';

  @override
  String get signupOr => 'ou';

  @override
  String get signupGoogleLabel => 'S\'inscrire avec Google';

  @override
  String get signupAlreadyHaveAccount => 'Vous avez déjà un compte ?  ';

  @override
  String get signupSignIn => 'Se connecter';

  @override
  String get signupCreateAccountError => 'Impossible de créer le compte.';

  @override
  String get signupCreateGoogleError => 'Impossible de créer le compte Google.';

  @override
  String get signupEmailAlreadyInUse => 'Cet e-mail est déjà utilisé.';

  @override
  String get signupInvalidEmail => 'Adresse e-mail invalide.';

  @override
  String get signupWeakPassword => 'Le mot de passe est trop faible.';

  @override
  String get signupOperationNotAllowed =>
      'La création de compte par e-mail n\'est pas activée.';

  @override
  String get signupGenericError => 'Une erreur inattendue est survenue.';

  @override
  String get signupGoogleError =>
      'Une erreur est survenue lors de l\'inscription avec Google.';

  @override
  String signupFirebaseError(String message) {
    return 'Erreur Firebase : $message';
  }

  @override
  String get pricingTitle => 'Abonnements';

  @override
  String get pricingIndividuals => 'Particuliers';

  @override
  String get pricingProfessionals => 'Professionnels';

  @override
  String get pricingInstitutions => 'Institutions';

  @override
  String get pricingPartners => 'Partenaires';

  @override
  String get pricingChoosePlan => 'Choisissez le plan qui vous convient';

  @override
  String get pricingFreePlan => 'Plan Gratuit';

  @override
  String get pricingFreeDescription =>
      'Fonctionnalités limitées pour découvrir l\'application';

  @override
  String get pricingBasicEstimate => 'Estimation de base d\'un projet';

  @override
  String get pricingLimitedMaterials => 'Recommandations de matériaux limitées';

  @override
  String get pricingPremium => 'Premium';

  @override
  String get pricingPremiumDescription =>
      'Idéal pour les constructeurs et rénovateurs actifs';

  @override
  String get pricingUnlimitedProjects => 'Projets illimités';

  @override
  String get pricingAdvancedAnalysis => 'Analyses et comparaisons avancées';

  @override
  String get pricingProjectHistory => 'Historique complet de vos projets';

  @override
  String get pricingPerMonth => '/mois';

  @override
  String get pricingSubscribeNow => 'S\'abonner maintenant';

  @override
  String get pricingDetailedReport => 'Rapport détaillé';

  @override
  String get pricingOneProject => 'Pour un seul projet, sans abonnement';

  @override
  String get pricingBuyReport => 'Acheter ce rapport';

  @override
  String get pricingForProfessionals => 'Solutions pour les professionnels';

  @override
  String get pricingProfessional => 'Professionnel';

  @override
  String get pricingArchitects => 'Architectes et bureaux d\'ingénierie';

  @override
  String get pricingSoilClimate => 'Analyses avancées du sol et du climat';

  @override
  String get pricingExportReports =>
      'Export de plans et rapports professionnels';

  @override
  String get pricingPrioritySupport => 'Support prioritaire';

  @override
  String get pricingSubscribe => 'S\'abonner';

  @override
  String get pricingInstitutionLicences =>
      'Licences institutionnelles et promoteurs immobiliers';

  @override
  String get pricingInstitutionLicence => 'Licence Institution / Promoteur';

  @override
  String get pricingLargeProjects => 'Pour les grands projets';

  @override
  String get pricingUnlimitedData => 'Accès illimité à toutes les données';

  @override
  String get pricingDedicatedApi => 'API dédiée pour intégrer les données';

  @override
  String get pricingAccountManager => 'Gestionnaire de compte dédié';

  @override
  String get pricingPerContractYear => '/contrat/an';

  @override
  String get pricingRequestQuote => 'Demander un devis';

  @override
  String get pricingQuoteEmailSubject =>
      'Demande de devis - Contrat Institutionnel';

  @override
  String get pricingQuoteEmailBody =>
      'Bonjour,\n\nJe souhaite demander un devis pour une licence institutionnelle / promoteur.\nMerci de me recontacter avec les détails et les conditions.\n\nCordialement,';

  @override
  String get pricingPartnerProgram => 'Programme partenaires';

  @override
  String get pricingPartner => 'Partenaire';

  @override
  String get pricingPartnerDescription =>
      'Fournisseurs de matériaux, pépinières et prestataires';

  @override
  String get pricingQualifiedLeads => 'Recommandations qualifiées (leads)';

  @override
  String get pricingSponsoredAds => 'Annonces sponsorisées dans les résultats';

  @override
  String get pricingSponsoredLabel => 'Toujours étiquetées « Sponsorisé »';

  @override
  String get pricingSponsoredNotice =>
      'Les contenus sponsorisés sont clairement signalés afin de garantir l\'impartialité des recommandations.';

  @override
  String get pricingBecomePartner => 'Devenir partenaire';

  @override
  String get pricingPartnerEmailSubject => 'Demande de partenariat';

  @override
  String get pricingPartnerEmailBody =>
      'Bonjour,\n\nJe souhaite rejoindre votre programme de partenaires (fournisseur, pépinière ou prestataire).\nMerci de me recontacter pour discuter des modalités.\n\nCordialement,';

  @override
  String get pricingEmailAppError =>
      'Impossible d\'ouvrir l\'application de messagerie.';

  @override
  String get paymentTitle => 'Paiement';

  @override
  String get paymentCardHolder => 'Nom du titulaire';

  @override
  String get paymentCardHolderHint => 'NOM DU TITULAIRE';

  @override
  String get paymentCardNumber => 'Numéro de carte';

  @override
  String get paymentCardNumberHint => '0000 0000 0000 0000';

  @override
  String get paymentExpiry => 'Expiration';

  @override
  String get paymentExpiryHint => 'MM/AA';

  @override
  String get paymentCvv => 'CVV';

  @override
  String get paymentCvvHint => '•••';

  @override
  String get paymentEnterCardHolder => 'Entrez le nom figurant sur la carte';

  @override
  String get paymentCardNumberLength => 'Le numéro doit contenir 16 chiffres';

  @override
  String get paymentCvvLength => '3 chiffres';

  @override
  String get paymentExpiryFormat => 'Format MM/AA';

  @override
  String get paymentInvalidMonth => 'Mois invalide';

  @override
  String get paymentCardExpired => 'Carte expirée';

  @override
  String paymentButton(String amount) {
    return 'Payer $amount DZD';
  }

  @override
  String get paymentSecureNotice => 'Paiement sécurisé par carte Edahabia';

  @override
  String get paymentSimulatedTitle => 'Paiement simulé';

  @override
  String paymentSimulatedMessage(String amount, String plan) {
    return 'Le formulaire est valide. Le paiement de $amount DZD pour « $plan » sera effectif une fois la passerelle de paiement connectée.';
  }

  @override
  String get paymentOk => 'OK';

  @override
  String get paymentOneTime => 'paiement unique';

  @override
  String get paymentMonth => 'par mois';

  @override
  String get paymentCardNamePlaceholder => 'NOM DU TITULAIRE';

  @override
  String get settings => 'Paramètres';

  @override
  String get preferences => 'Préférences';

  @override
  String get language => 'Langue';

  @override
  String get chooseLanguage => 'Choisir la langue';

  @override
  String get notifications => 'Notifications';

  @override
  String get subscription => 'Abonnement';

  @override
  String get goPremium => 'Passer à Premium';

  @override
  String get viewPricing => 'Voir les tarifs';

  @override
  String get support => 'Assistance';

  @override
  String get helpSupport => 'Aide et assistance';

  @override
  String get aboutEcoBuild => 'À propos d\'Eco-Build';

  @override
  String get logout => 'Se déconnecter';

  @override
  String get logoutTitle => 'Voulez-vous vous déconnecter ?';

  @override
  String get logoutMessage =>
      'Vous devrez vous reconnecter pour consulter vos projets.';

  @override
  String get allowNotifications => 'Autoriser les notifications';

  @override
  String get allowNotificationsDesc =>
      'Activer ou désactiver toutes les notifications.';

  @override
  String get notificationTypes => 'Types de notifications';

  @override
  String get analysisResults => 'Résultats de l\'analyse';

  @override
  String get analysisResultsDesc =>
      'Lorsque l’analyse de votre terrain est terminée.';

  @override
  String get maintenanceReminders => 'Rappels d’entretien';

  @override
  String get maintenanceRemindersDesc => 'Arrosage et tâches saisonnières.';

  @override
  String get tipsAndNews => 'Conseils et actualités';

  @override
  String get tipsAndNewsDesc => 'Des conseils ponctuels pour votre projet.';

  @override
  String get faqPhotoQuestion =>
      'Quelle photo convient le mieux pour une analyse ?';

  @override
  String get faqPhotoAnswer =>
      'Une photo nette, prise à la lumière du jour, montrant toute la zone. Évitez les ombres prononcées et veillez, si possible, à inclure l’horizon dans le cadre.';

  @override
  String get faqLocationQuestion =>
      'Pourquoi avez-vous besoin de ma localisation ?';

  @override
  String get faqLocationAnswer =>
      'Le climat, les précipitations et le type de sol varient selon les endroits. Votre localisation nous permet donc de vous fournir des recommandations adaptées à votre terrain.';

  @override
  String get faqUsernameQuestion => 'Puis-je modifier mon nom d’utilisateur ?';

  @override
  String get faqUsernameAnswer =>
      'Oui. Ouvrez les paramètres, appuyez sur votre profil, puis choisissez « Modifier le nom d’utilisateur ».';

  @override
  String get faqLogoutQuestion => 'Comment puis-je me déconnecter ?';

  @override
  String get faqLogoutAnswer =>
      'Accédez aux paramètres, puis appuyez sur « Se déconnecter » en bas de la page.';

  @override
  String get frequentlyAskedQuestions => 'Questions fréquentes';

  @override
  String get needMoreHelp => 'Vous avez encore besoin d’aide ?';

  @override
  String get contactOurTeam => 'Contactez notre équipe';

  @override
  String get contactTeamDesc =>
      'Envoyez-nous un message et nous vous répondrons par e-mail.';

  @override
  String get supportEmailCopied => 'Adresse e-mail de l’assistance copiée';

  @override
  String get aboutEcoBuildDescription =>
      'Eco-Build vous aide à mieux comprendre votre terrain et à le transformer en un jardin, verger ou une exploitation agricole durable. Partagez une photo, un emplacement et un objectif, puis recevez des recommandations claires et pratiques, faciles à comprendre.';

  @override
  String get profile => 'Profil';

  @override
  String get defaultUsername => 'Utilisateur';

  @override
  String get connectedWithGoogle => 'Connecté avec Google';

  @override
  String get emailAccount => 'Compte e-mail';

  @override
  String get accountInformation => 'Informations du compte';

  @override
  String get username => 'Nom d’utilisateur';

  @override
  String get email => 'E-mail';

  @override
  String get loginMethod => 'Méthode de connexion';

  @override
  String get emailAndPassword => 'E-mail et mot de passe';

  @override
  String get memberSince => 'Membre depuis';

  @override
  String get editUsername => 'Modifier le nom d’utilisateur';

  @override
  String get usernameRequired => 'Nom d’utilisateur requis';

  @override
  String get usernameSaved => 'Nom d’utilisateur enregistré';

  @override
  String get usernameSaveError =>
      'Impossible d\'enregistrer votre nom d\'utilisateur. Vérifiez votre connexion et réessayez.';

  @override
  String get saveChanges => 'Enregistrer les modifications';

  @override
  String get monthJan => 'janv.';

  @override
  String get monthFeb => 'févr.';

  @override
  String get monthMar => 'mars';

  @override
  String get monthApr => 'avr.';

  @override
  String get monthMay => 'mai';

  @override
  String get monthJun => 'juin';

  @override
  String get monthJul => 'juil.';

  @override
  String get monthAug => 'août';

  @override
  String get monthSep => 'sept.';

  @override
  String get monthOct => 'oct.';

  @override
  String get monthNov => 'nov.';

  @override
  String get monthDec => 'déc.';

  @override
  String get store => 'Boutique';

  @override
  String get noMaterials => 'Aucun matériau pour le moment.';

  @override
  String get searchMaterial => 'Rechercher un matériau';

  @override
  String get allMaterials => 'Tous';

  @override
  String get recommended => 'Recommandés';

  @override
  String get noResults => 'Aucun résultat.';

  @override
  String get priceNotPublished => 'Prix non publié';

  @override
  String get ecoAffordable => 'Écologique et abordable';

  @override
  String get sustainability => 'Durabilité';

  @override
  String get unit => 'unité';

  @override
  String get usage => 'Usage';

  @override
  String get origin => 'Origine';

  @override
  String get priceRange => 'Fourchette de prix';

  @override
  String get priceStatus => 'Statut du prix';

  @override
  String get confidence => 'Confiance';

  @override
  String get thermalConductivity => 'Conductivité thermique λ';

  @override
  String get embodiedCO2 => 'CO₂ incorporé';

  @override
  String get annabaNotes => 'Notes pour Annaba';

  @override
  String get conversations => 'Conversations';

  @override
  String get assistantEcoBuild => 'Assistant EcoBuild';

  @override
  String get parcels => 'parcelles';

  @override
  String get loadingData => 'Chargement des données…';

  @override
  String get newConversation => 'Nouvelle conversation';

  @override
  String get suggestionAnalyzeParcel =>
      'Analyser l’îlot 1, la parcelle 25, référence cadastrale 77';

  @override
  String get suggestionFoundations =>
      'Quelles fondations conviennent à un sol argileux ?';

  @override
  String get apiKeyMissing =>
      'Clé API absente. Ajoutez ECOBUILD_CHAT_KEY dans env.json, puis relancez avec --dart-define-from-file=env.json.';

  @override
  String get serviceUnavailable =>
      'Le service ne répond pas pour le moment. Réessayez dans un instant.';

  @override
  String get connectionError =>
      'Connexion impossible. Vérifiez votre accès Internet et réessayez.';

  @override
  String get askAboutParcel => 'Posez une question sur une parcelle';

  @override
  String get emptyChatDescription =>
      'Saisissez l’îlot, la parcelle et la référence cadastrale (ex. : 1 25 77), ou le nom d’une rue. Je m’appuie sur le dataset et complète avec mes connaissances en construction lorsque les données ne suffisent pas.';

  @override
  String get chatInputHint =>
      'Îlot, parcelle et référence cadastrale (1 25 77), rue ou question…';

  @override
  String get loading => 'Chargement…';

  @override
  String get noPastConversations =>
      'Vos anciennes conversations apparaîtront ici.';

  @override
  String get islet => 'Îlot';

  @override
  String get takePhoto => 'Prendre une photo';

  @override
  String get chooseFromGallery => 'Choisir dans la galerie';

  @override
  String get removePhoto => 'Supprimer la photo';

  @override
  String get whatWouldYouLikeToBuild => 'Que souhaitez-vous construire ?';

  @override
  String get alreadyBuiltParcel => 'Parcelle déjà bâtie';

  @override
  String get levelsNotSpecified => 'niveaux non renseignés';

  @override
  String alreadyBuiltParcelMessage(String levels) {
    return 'Cette parcelle porte déjà un bâtiment ($levels). Voulez-vous le démolir et reconstruire, ou le conserver et l\'étendre ?';
  }

  @override
  String get demolish => 'Démolir';

  @override
  String get keepAndExtend => 'Conserver / étendre';

  @override
  String get presentYourLand => 'Présentez-nous votre terrain';

  @override
  String get analysePageDescription =>
      'Sélectionnez votre parcelle (îlot + numéro), votre projet et, si vous le souhaitez, une photo.';

  @override
  String get chooseYourParcel => 'Choisir votre parcelle (îlot + numéro)';

  @override
  String get soilLabel => 'Sol';

  @override
  String get chooseConstructionType =>
      'Choisir le type de construction souhaité';

  @override
  String get addLandPhoto => 'Ajouter une photo de votre terrain (facultatif)';

  @override
  String get landPhotoDescription =>
      'Vue depuis la rue montrant toute la largeur du terrain';

  @override
  String get editPhoto => 'Modifier';

  @override
  String get selectParcelAndConstruction =>
      'Sélectionnez une parcelle et un type de construction pour continuer.';

  @override
  String get goalVilla => 'Villa individuelle';

  @override
  String get goalFamilyConstruction =>
      'Auto-construction familiale (R+1 / R+2)';

  @override
  String get goalApartment => 'Immeuble résidentiel (R+3 et plus)';

  @override
  String get goalCommercialHousing => 'Commerce + logement';

  @override
  String get goalRuralHouse => 'Maison rurale / de montagne';

  @override
  String get goalSaharanHouse => 'Maison saharienne (à patio)';

  @override
  String get goalExtension => 'Extension / surélévation';

  @override
  String get goalAgriculturalHangar => 'Hangar agricole / atelier';

  @override
  String get download => 'Télécharger';

  @override
  String get recommendationsUnavailable =>
      'Recommandations matériaux et jardin indisponibles.';

  @override
  String get graphicalRepresentations => 'Représentations graphiques';

  @override
  String get dataUsed => 'Données utilisées';

  @override
  String get ourRecommendations => 'Ce que nous recommandons';

  @override
  String get verdict => 'Verdict';

  @override
  String verdictLine(Object status) {
    return 'Verdict : faisabilité $status';
  }

  @override
  String get analysisDisclaimer =>
      'Analyse préliminaire à titre indicatif. Elle ne remplace ni l\'étude géotechnique, ni le certificat d\'urbanisme, ni l\'intervention d\'un architecte ou d\'un bureau d\'études.';

  @override
  String get parcelPlanTitle => 'Plan de la parcelle (schéma 2D)';

  @override
  String get parcelPlanCaption =>
      'Zone orange = retraits, pointillés = emprise constructible.';

  @override
  String get sunSectionTitle => 'Coupe solaire : protection de la façade';

  @override
  String get sunSectionCaption =>
      'Le débord laisse entrer le soleil d\'hiver et bloque celui d\'été.';

  @override
  String get sunSummer => 'Été 77°';

  @override
  String get sunWinter => 'Hiver 30°';

  @override
  String get sunGroundFloor => 'RDC';

  @override
  String get sunUpperFloor => 'R+';

  @override
  String sunFacadeDescription(Object direction) {
    return 'Façade $direction · fenêtre 2 m · débord 0,50 m';
  }

  @override
  String get window2m => 'fenêtre 2 m · débord 0,50 m';

  @override
  String get footprintChartTitle => 'Emprise au sol';

  @override
  String get floorAreaChartTitle => 'Surface de plancher';

  @override
  String get floorAreaChartCaption => 'Chaque niveau occupe toute l\'emprise.';

  @override
  String get parcelArea => 'Surface de la parcelle';

  @override
  String get maxFootprint => 'Emprise maximale (CES)';

  @override
  String get buildableFootprint => 'Emprise constructible';

  @override
  String get existingFootprint => 'Emprise existante';

  @override
  String get maxFloorArea => 'Plancher maximal (COS)';

  @override
  String projectLevels(Object levels) {
    return 'Projet $levels';
  }

  @override
  String get synthesis => 'Synthèse';
}
