// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get onboardingTitle1 => 'Analyze your land\nwith one photo';

  @override
  String get onboardingDesc1 =>
      'Take a photo of your site: the app detects its orientation, vegetation, slope and nearby buildings for you.';

  @override
  String get onboardingTitle2 => '100% local climate\nrecommendations';

  @override
  String get onboardingDesc2 =>
      'Enter your location and receive 3 to 5 practical recommendations about rainfall, prevailing winds, heat and soil conditions.';

  @override
  String get onboardingTitle3 => 'Project ideas tailored\nto YOUR site';

  @override
  String get onboardingDesc3 =>
      'House, extension, garden shelter or public space: get 3 ideas designed specifically for your land.';

  @override
  String get skip => 'Skip';

  @override
  String get start => 'Get Started';

  @override
  String get next => 'Next';

  @override
  String get imageMissing => 'Image not found:';

  @override
  String get welcomeHome => 'Welcome to Eco-Build';

  @override
  String get homeSubtitle => 'Let\'s build something together.';

  @override
  String get discoverLand => 'Discover your land\nbefore you build.';

  @override
  String get heroDescription =>
      'Upload a photo, provide a location and your project goal. We\'ll take care of the analysis.';

  @override
  String get startAnalysis => 'Start analysis';

  @override
  String get getStarted => 'Get started';

  @override
  String get goodToKnow => 'Good to know';

  @override
  String get takeLandPhoto => 'Take a photo of your land';

  @override
  String get photoTip => 'A clear photo taken in daylight is ideal.';

  @override
  String get enterLocation => 'Enter its location';

  @override
  String get locationTip =>
      'Climate and soil characteristics depend on the location.';

  @override
  String get chooseBuildingType => 'Choose your building type';

  @override
  String get buildingTypeTip =>
      'Villas, apartments, residential buildings and commercial buildings.';

  @override
  String get tipUrbanTitle => 'Smart urban planning';

  @override
  String get tipUrbanDesc =>
      'Discover local zoning rules, permitted building heights and construction restrictions before choosing your project.';

  @override
  String get tipSoilTitle => 'Soil and risk analysis';

  @override
  String get tipSoilDesc =>
      'Understand soil characteristics and identify potential risks such as flooding, seismic activity and land instability.';

  @override
  String get tipArchitectureTitle => 'Sustainable architecture';

  @override
  String get tipArchitectureDesc =>
      'Discover climate-adapted architectural solutions that improve energy efficiency, reduce resource consumption and promote sustainable construction.';

  @override
  String myRecommendations(int count) {
    return 'My recommendations ($count)';
  }

  @override
  String get parcelNotFound => 'Parcel not found in the dataset.';

  @override
  String get deleteRecommendationTitle => 'Delete this recommendation?';

  @override
  String get cancel => 'Cancel';

  @override
  String get delete => 'Delete';

  @override
  String get analysis => 'Analysis';

  @override
  String get withPhoto => 'With photo';

  @override
  String get viewRecommendation => 'View recommendation';

  @override
  String get signInTitle => 'Welcome back';

  @override
  String get signInSubtitle => 'Pick up where you left off';

  @override
  String get emailHint => 'Email address';

  @override
  String get passwordHint => 'Password';

  @override
  String get emailRequired => 'Email is required';

  @override
  String get emailInvalid => 'Invalid email address';

  @override
  String get passwordRequired => 'Password is required';

  @override
  String get signIn => 'Sign in';

  @override
  String get or => 'or';

  @override
  String get noAccount => 'Don\'t have an account?  ';

  @override
  String get signUp => 'Sign up';

  @override
  String get errorPrefix => 'Error';

  @override
  String get loginImpossible => 'Unable to sign in.';

  @override
  String get googleLoginImpossible => 'Unable to sign in with Google.';

  @override
  String get userNotFound => 'No account found with this email.';

  @override
  String get wrongPassword => 'Incorrect password.';

  @override
  String get invalidCredential => 'Incorrect email or password.';

  @override
  String get invalidEmail => 'Invalid email address.';

  @override
  String get userDisabled => 'This account has been disabled.';

  @override
  String get tooManyRequests => 'Too many attempts. Please try again later.';

  @override
  String get generalError => 'An unexpected error occurred.';

  @override
  String get googleSignInError =>
      'An error occurred while signing in with Google.';

  @override
  String get signupTitle => 'Your project starts here';

  @override
  String get signupSubtitle => 'Take the first step';

  @override
  String get signupEmailHint => 'E-mail';

  @override
  String get signupUsernameHint => 'Username';

  @override
  String get signupPasswordHint => 'Password';

  @override
  String get signupConfirmPasswordHint => 'Confirm password';

  @override
  String get signupEmailRequired => 'Email is required';

  @override
  String get signupEmailInvalid => 'Invalid email address';

  @override
  String get signupUsernameRequired => 'Username is required';

  @override
  String get signupPasswordMinLength => 'Minimum 6 characters';

  @override
  String get signupPasswordsDoNotMatch => 'Passwords do not match';

  @override
  String get signupButton => 'Sign up';

  @override
  String get signupOr => 'or';

  @override
  String get signupGoogleLabel => 'Sign up with Google';

  @override
  String get signupAlreadyHaveAccount => 'Already have an account?  ';

  @override
  String get signupSignIn => 'Sign in';

  @override
  String get signupCreateAccountError => 'Unable to create the account.';

  @override
  String get signupCreateGoogleError => 'Unable to create the Google account.';

  @override
  String get signupEmailAlreadyInUse => 'This email is already in use.';

  @override
  String get signupInvalidEmail => 'Invalid email address.';

  @override
  String get signupWeakPassword => 'The password is too weak.';

  @override
  String get signupOperationNotAllowed =>
      'Email account creation is not enabled.';

  @override
  String get signupGenericError => 'An unexpected error occurred.';

  @override
  String get signupGoogleError => 'An error occurred during Google sign-up.';

  @override
  String signupFirebaseError(String message) {
    return 'Firebase error: $message';
  }

  @override
  String get pricingTitle => 'Subscriptions';

  @override
  String get pricingIndividuals => 'Individuals';

  @override
  String get pricingProfessionals => 'Professionals';

  @override
  String get pricingInstitutions => 'Institutions';

  @override
  String get pricingPartners => 'Partners';

  @override
  String get pricingChoosePlan => 'Choose the plan that suits you';

  @override
  String get pricingFreePlan => 'Free Plan';

  @override
  String get pricingFreeDescription =>
      'Limited features to discover the application';

  @override
  String get pricingBasicEstimate => 'Basic project estimation';

  @override
  String get pricingLimitedMaterials => 'Limited material recommendations';

  @override
  String get pricingPremium => 'Premium';

  @override
  String get pricingPremiumDescription =>
      'Ideal for active builders and renovators';

  @override
  String get pricingUnlimitedProjects => 'Unlimited projects';

  @override
  String get pricingAdvancedAnalysis => 'Advanced analyses and comparisons';

  @override
  String get pricingProjectHistory => 'Complete history of your projects';

  @override
  String get pricingPerMonth => '/month';

  @override
  String get pricingSubscribeNow => 'Subscribe now';

  @override
  String get pricingDetailedReport => 'Detailed report';

  @override
  String get pricingOneProject => 'For one project, without a subscription';

  @override
  String get pricingBuyReport => 'Buy this report';

  @override
  String get pricingForProfessionals => 'Solutions for professionals';

  @override
  String get pricingProfessional => 'Professional';

  @override
  String get pricingArchitects => 'Architects and engineering firms';

  @override
  String get pricingSoilClimate => 'Advanced soil and climate analyses';

  @override
  String get pricingExportReports => 'Export plans and professional reports';

  @override
  String get pricingPrioritySupport => 'Priority support';

  @override
  String get pricingSubscribe => 'Subscribe';

  @override
  String get pricingInstitutionLicences =>
      'Institutional licences and property developers';

  @override
  String get pricingInstitutionLicence => 'Institution / Developer Licence';

  @override
  String get pricingLargeProjects => 'For large-scale projects';

  @override
  String get pricingUnlimitedData => 'Unlimited access to all data';

  @override
  String get pricingDedicatedApi => 'Dedicated API for data integration';

  @override
  String get pricingAccountManager => 'Dedicated account manager';

  @override
  String get pricingPerContractYear => '/contract/year';

  @override
  String get pricingRequestQuote => 'Request a quote';

  @override
  String get pricingQuoteEmailSubject =>
      'Quote request - Institutional Contract';

  @override
  String get pricingQuoteEmailBody =>
      'Hello,\n\nI would like to request a quote for an institutional / developer licence.\nPlease contact me with the details and conditions.\n\nBest regards,';

  @override
  String get pricingPartnerProgram => 'Partner Program';

  @override
  String get pricingPartner => 'Partner';

  @override
  String get pricingPartnerDescription =>
      'Material suppliers, nurseries and service providers';

  @override
  String get pricingQualifiedLeads => 'Qualified recommendations (leads)';

  @override
  String get pricingSponsoredAds => 'Sponsored listings in search results';

  @override
  String get pricingSponsoredLabel => 'Always labelled as \"Sponsored\"';

  @override
  String get pricingSponsoredNotice =>
      'Sponsored content is clearly labelled to ensure the impartiality of recommendations.';

  @override
  String get pricingBecomePartner => 'Become a partner';

  @override
  String get pricingPartnerEmailSubject => 'Partnership request';

  @override
  String get pricingPartnerEmailBody =>
      'Hello,\n\nI would like to join your partner program (supplier, nursery or service provider).\nPlease contact me to discuss the terms.\n\nBest regards,';

  @override
  String get pricingEmailAppError => 'Unable to open the email application.';

  @override
  String get paymentTitle => 'Payment';

  @override
  String get paymentCardHolder => 'Cardholder name';

  @override
  String get paymentCardHolderHint => 'CARDHOLDER NAME';

  @override
  String get paymentCardNumber => 'Card number';

  @override
  String get paymentCardNumberHint => '0000 0000 0000 0000';

  @override
  String get paymentExpiry => 'Expiry date';

  @override
  String get paymentExpiryHint => 'MM/YY';

  @override
  String get paymentCvv => 'CVV';

  @override
  String get paymentCvvHint => '•••';

  @override
  String get paymentEnterCardHolder => 'Enter the name shown on the card';

  @override
  String get paymentCardNumberLength =>
      'The card number must contain 16 digits';

  @override
  String get paymentCvvLength => '3 digits';

  @override
  String get paymentExpiryFormat => 'Format MM/YY';

  @override
  String get paymentInvalidMonth => 'Invalid month';

  @override
  String get paymentCardExpired => 'Card has expired';

  @override
  String paymentButton(String amount) {
    return 'Pay $amount DZD';
  }

  @override
  String get paymentSecureNotice => 'Secure payment with Edahabia card';

  @override
  String get paymentSimulatedTitle => 'Simulated payment';

  @override
  String paymentSimulatedMessage(String amount, String plan) {
    return 'The form is valid. The payment of $amount DZD for \"$plan\" will be available once the payment gateway is connected.';
  }

  @override
  String get paymentOk => 'OK';

  @override
  String get paymentOneTime => 'One-time payment';

  @override
  String get paymentMonth => 'per month';

  @override
  String get paymentCardNamePlaceholder => 'CARDHOLDER NAME';

  @override
  String get settings => 'Settings';

  @override
  String get preferences => 'Preferences';

  @override
  String get language => 'Language';

  @override
  String get chooseLanguage => 'Choose language';

  @override
  String get notifications => 'Notifications';

  @override
  String get subscription => 'Subscription';

  @override
  String get goPremium => 'Upgrade to Premium';

  @override
  String get viewPricing => 'View pricing';

  @override
  String get support => 'Support';

  @override
  String get helpSupport => 'Help and Support';

  @override
  String get aboutEcoBuild => 'About Eco-Build';

  @override
  String get logout => 'Log out';

  @override
  String get logoutTitle => 'Do you want to log out?';

  @override
  String get logoutMessage =>
      'You will need to log in again to access your projects.';

  @override
  String get allowNotifications => 'Allow notifications';

  @override
  String get allowNotificationsDesc => 'Enable or disable all notifications.';

  @override
  String get notificationTypes => 'Notification types';

  @override
  String get analysisResults => 'Analysis Results';

  @override
  String get analysisResultsDesc => 'When your land analysis is complete.';

  @override
  String get maintenanceReminders => 'Maintenance reminders';

  @override
  String get maintenanceRemindersDesc => 'Watering and seasonal tasks.';

  @override
  String get tipsAndNews => 'Tips and news';

  @override
  String get tipsAndNewsDesc => 'Occasional tips for your project.';

  @override
  String get faqPhotoQuestion => 'What type of photo is best for an analysis?';

  @override
  String get faqPhotoAnswer =>
      'A clear photo taken in daylight, showing the entire area. Avoid strong shadows and, if possible, include the horizon in the frame.';

  @override
  String get faqLocationQuestion => 'Why do you need my location?';

  @override
  String get faqLocationAnswer =>
      'Climate, rainfall and soil types vary from one location to another. Your location helps us provide recommendations adapted to your land.';

  @override
  String get faqUsernameQuestion => 'Can I change my username?';

  @override
  String get faqUsernameAnswer =>
      'Yes. Open Settings, tap your profile, then choose Edit username.';

  @override
  String get faqLogoutQuestion => 'How can I log out?';

  @override
  String get faqLogoutAnswer =>
      'Go to Settings, then tap Log out at the bottom of the page.';

  @override
  String get frequentlyAskedQuestions => 'Frequently asked questions';

  @override
  String get needMoreHelp => 'Still need help?';

  @override
  String get contactOurTeam => 'Contact our team';

  @override
  String get contactTeamDesc => 'Send us a message and we will reply by email.';

  @override
  String get supportEmailCopied => 'Support email address copied';

  @override
  String get aboutEcoBuildDescription =>
      'Eco-Build helps you better understand your land and transform it into a sustainable garden, orchard or agricultural project. Share a photo, a location and your project goal, then receive clear, practical and easy-to-understand recommendations.';

  @override
  String get profile => 'Profile';

  @override
  String get defaultUsername => 'User';

  @override
  String get connectedWithGoogle => 'Connected with Google';

  @override
  String get emailAccount => 'Email account';

  @override
  String get accountInformation => 'Account information';

  @override
  String get username => 'Username';

  @override
  String get email => 'Email';

  @override
  String get loginMethod => 'Login method';

  @override
  String get emailAndPassword => 'Email and password';

  @override
  String get memberSince => 'Member since';

  @override
  String get editUsername => 'Edit username';

  @override
  String get usernameRequired => 'Username is required';

  @override
  String get usernameSaved => 'Username saved successfully';

  @override
  String get usernameSaveError =>
      'Unable to save your username. Check your connection and try again.';

  @override
  String get saveChanges => 'Save changes';

  @override
  String get monthJan => 'Jan';

  @override
  String get monthFeb => 'Feb';

  @override
  String get monthMar => 'Mar';

  @override
  String get monthApr => 'Apr';

  @override
  String get monthMay => 'May';

  @override
  String get monthJun => 'Jun';

  @override
  String get monthJul => 'Jul';

  @override
  String get monthAug => 'Aug';

  @override
  String get monthSep => 'Sep';

  @override
  String get monthOct => 'Oct';

  @override
  String get monthNov => 'Nov';

  @override
  String get monthDec => 'Dec';

  @override
  String get store => 'Store';

  @override
  String get noMaterials => 'No materials available at the moment.';

  @override
  String get searchMaterial => 'Search for a material';

  @override
  String get allMaterials => 'All';

  @override
  String get recommended => 'Recommended';

  @override
  String get noResults => 'No results found.';

  @override
  String get priceNotPublished => 'Price not published';

  @override
  String get ecoAffordable => 'Eco-friendly and affordable';

  @override
  String get sustainability => 'Sustainability';

  @override
  String get unit => 'unit';

  @override
  String get usage => 'Usage';

  @override
  String get origin => 'Origin';

  @override
  String get priceRange => 'Price range';

  @override
  String get priceStatus => 'Price status';

  @override
  String get confidence => 'Confidence';

  @override
  String get thermalConductivity => 'Thermal conductivity λ';

  @override
  String get embodiedCO2 => 'Embodied CO₂';

  @override
  String get annabaNotes => 'Notes for Annaba';

  @override
  String get conversations => 'Conversations';

  @override
  String get assistantEcoBuild => 'EcoBuild Assistant';

  @override
  String get parcels => 'parcels';

  @override
  String get loadingData => 'Loading data…';

  @override
  String get newConversation => 'New conversation';

  @override
  String get suggestionAnalyzeParcel =>
      'Analyze block 1, parcel 25, cadastral reference 77';

  @override
  String get suggestionFoundations =>
      'What foundations are suitable for clay soil?';

  @override
  String get apiKeyMissing =>
      'API key missing. Add ECOBUILD_CHAT_KEY to env.json, then run the app with --dart-define-from-file=env.json.';

  @override
  String get serviceUnavailable =>
      'The service is not responding right now. Please try again shortly.';

  @override
  String get connectionError =>
      'Unable to connect. Check your internet connection and try again.';

  @override
  String get askAboutParcel => 'Ask a question about a land parcel';

  @override
  String get emptyChatDescription =>
      'Enter the block number, parcel number and cadastral reference (e.g. 1 25 77), or a street name. I use the dataset and supplement it with general construction knowledge when the data is insufficient.';

  @override
  String get chatInputHint =>
      'Block, parcel and cadastral reference (1 25 77), street or question…';

  @override
  String get loading => 'Loading…';

  @override
  String get noPastConversations =>
      'Your previous conversations will appear here.';

  @override
  String get islet => 'Block';

  @override
  String get takePhoto => 'Take a photo';

  @override
  String get chooseFromGallery => 'Choose from gallery';

  @override
  String get removePhoto => 'Remove photo';

  @override
  String get whatWouldYouLikeToBuild => 'What would you like to build?';

  @override
  String get alreadyBuiltParcel => 'Already-built parcel';

  @override
  String get levelsNotSpecified => 'levels not specified';

  @override
  String alreadyBuiltParcelMessage(String levels) {
    return 'This parcel already has a building ($levels). Would you like to demolish it and rebuild, or keep it and extend it?';
  }

  @override
  String get demolish => 'Demolish';

  @override
  String get keepAndExtend => 'Keep / extend';

  @override
  String get presentYourLand => 'Tell us about your land';

  @override
  String get analysePageDescription =>
      'Select your parcel (block + number), your project type and, optionally, a photo.';

  @override
  String get chooseYourParcel => 'Choose your parcel (block + number)';

  @override
  String get soilLabel => 'Soil';

  @override
  String get chooseConstructionType => 'Choose your desired construction type';

  @override
  String get addLandPhoto => 'Add a photo of your land (optional)';

  @override
  String get landPhotoDescription =>
      'A street view showing the full width of the land';

  @override
  String get editPhoto => 'Edit';

  @override
  String get selectParcelAndConstruction =>
      'Select a parcel and a construction type to continue.';

  @override
  String get goalVilla => 'Detached villa';

  @override
  String get goalFamilyConstruction =>
      'Family self-build (Ground + 1 / Ground + 2)';

  @override
  String get goalApartment => 'Residential building (3 floors or more)';

  @override
  String get goalCommercialHousing => 'Commercial space + housing';

  @override
  String get goalRuralHouse => 'Rural / mountain house';

  @override
  String get goalSaharanHouse => 'Saharan house (with courtyard)';

  @override
  String get goalExtension => 'Extension / additional floor';

  @override
  String get goalAgriculturalHangar => 'Agricultural hangar / workshop';

  @override
  String get download => 'Download';

  @override
  String get recommendationsUnavailable =>
      'Material and garden recommendations are unavailable.';

  @override
  String get graphicalRepresentations => 'Graphical Representations';

  @override
  String get dataUsed => 'Data Used';

  @override
  String get ourRecommendations => 'Our Recommendations';

  @override
  String get verdict => 'Verdict';

  @override
  String verdictLine(Object status) {
    return 'Verdict: $status feasibility';
  }

  @override
  String get analysisDisclaimer =>
      'Preliminary indicative analysis. It does not replace a geotechnical study, an urban planning certificate, or the assessment of an architect or engineering consultancy.';

  @override
  String get parcelPlanTitle => 'Plot Plan (2D Diagram)';

  @override
  String get parcelPlanCaption =>
      'Orange zone = setbacks; dashed lines = buildable footprint.';

  @override
  String get sunSectionTitle => 'Solar Section: Façade Protection';

  @override
  String get sunSectionCaption =>
      'The overhang lets in winter sunlight and blocks summer sunlight.';

  @override
  String get sunSummer => 'Summer 77°';

  @override
  String get sunWinter => 'Winter 30°';

  @override
  String get sunGroundFloor => 'Ground Floor';

  @override
  String get sunUpperFloor => 'Floor +';

  @override
  String sunFacadeDescription(Object direction) {
    return 'Façade $direction · 2 m window · 0.50 m overhang';
  }

  @override
  String get window2m => '2 m window · 0.50 m overhang';

  @override
  String get footprintChartTitle => 'Building Footprint';

  @override
  String get floorAreaChartTitle => 'Floor Area';

  @override
  String get floorAreaChartCaption =>
      'Each floor occupies the entire building footprint.';

  @override
  String get parcelArea => 'Plot Area';

  @override
  String get maxFootprint => 'Maximum Footprint (CES)';

  @override
  String get buildableFootprint => 'Buildable Footprint';

  @override
  String get existingFootprint => 'Existing Footprint';

  @override
  String get maxFloorArea => 'Maximum Floor Area (COS)';

  @override
  String projectLevels(Object levels) {
    return 'Project $levels';
  }

  @override
  String get synthesis => 'Summary';
}
