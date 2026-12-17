// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get appName => 'EMSIDrive';

  @override
  String get navHome => 'Accueil';

  @override
  String get navRides => 'Trajets';

  @override
  String get navNotifications => 'Notifications';

  @override
  String get navProfile => 'Profil';

  @override
  String get homeTitle => 'Accueil';

  @override
  String get ridesTitle => 'Trajets';

  @override
  String get notificationsTitle => 'Notifications';

  @override
  String get profileTitle => 'Profil';

  @override
  String get placeholderMessage =>
      'Cet écran sera disponible dans une prochaine version.';

  @override
  String get retryLabel => 'Réessayer';

  @override
  String get showPasswordTooltip => 'Afficher le mot de passe';

  @override
  String get hidePasswordTooltip => 'Masquer le mot de passe';

  @override
  String get genericErrorMessage =>
      'Une erreur est survenue. Veuillez réessayer.';

  @override
  String get networkErrorMessage =>
      'Impossible de joindre le serveur. Vérifiez votre connexion.';

  @override
  String get loginTitle => 'Connexion';

  @override
  String get loginSubtitle => 'Utilisez votre adresse email étudiant EMSI.';

  @override
  String get emailLabel => 'Email étudiant';

  @override
  String get emailHint => 'prenom.nom@emsi-edu.ma';

  @override
  String get passwordLabel => 'Mot de passe';

  @override
  String get forgotPasswordLabel => 'Mot de passe oublié ?';

  @override
  String get forgotPasswordTitle => 'Mot de passe oublié ?';

  @override
  String get forgotPasswordSubtitle =>
      'Entrez votre adresse email étudiant pour recevoir un code de réinitialisation.';

  @override
  String get forgotPasswordSubmitLabel => 'Envoyer le code';

  @override
  String get backToLoginLabel => 'Retour à la connexion';

  @override
  String get resetPasswordTitle => 'Nouveau mot de passe';

  @override
  String resetPasswordSubtitle(String email) {
    return 'Si un compte existe pour $email, un code à 6 chiffres vient d’y être envoyé. Il est valable 15 minutes.';
  }

  @override
  String get resetPasswordSignOutNote =>
      'Après le changement, tous vos appareils seront déconnectés et la connexion par empreinte devra être réactivée.';

  @override
  String get resetCodeLabel => 'Code reçu par e-mail';

  @override
  String get resetCodeHint => '6 chiffres';

  @override
  String get newPasswordLabel => 'Nouveau mot de passe';

  @override
  String get confirmPasswordLabel => 'Confirmer le mot de passe';

  @override
  String get resetPasswordSubmitLabel => 'Changer le mot de passe';

  @override
  String get resendCodeLabel => 'Renvoyer le code';

  @override
  String resendCodeCountdown(int seconds) {
    return 'Renvoyer le code dans $seconds s';
  }

  @override
  String get resetCodeResentMessage =>
      'Si un compte existe, un nouveau code vient d’être envoyé.';

  @override
  String get resetPasswordSuccessMessage =>
      'Mot de passe modifié. Connectez-vous avec votre nouveau mot de passe.';

  @override
  String get validationResetCodeInvalid => 'Saisissez les 6 chiffres du code.';

  @override
  String get validationPasswordMismatch =>
      'Les deux mots de passe ne correspondent pas.';

  @override
  String get invalidResetCodeErrorMessage =>
      'Code incorrect ou expiré. Vérifiez-le ou demandez-en un nouveau.';

  @override
  String get loginSubmitLabel => 'Se connecter';

  @override
  String get loginNoAccountPrompt => 'Pas encore de compte ?';

  @override
  String get registerTitle => 'Créer un compte';

  @override
  String get registerSubtitle => 'Rejoignez la communauté EMSI Marrakech.';

  @override
  String get fullNameLabel => 'Nom complet';

  @override
  String get fullNameHint => 'Yassine El Amrani';

  @override
  String get firstNameLabel => 'Prénom';

  @override
  String get firstNameHint => 'Ali';

  @override
  String get lastNameLabel => 'Nom';

  @override
  String get lastNameHint => 'Mahraoui';

  @override
  String get phoneNumberLabel => 'Téléphone (optionnel)';

  @override
  String get phoneNumberHint => '+212612345678';

  @override
  String get passwordHelper => '8 caractères minimum.';

  @override
  String get registerSubmitLabel => 'Créer mon compte';

  @override
  String get registerHasAccountPrompt => 'Déjà un compte ?';

  @override
  String get createAccountLinkLabel => 'Créer un compte';

  @override
  String get loginLinkLabel => 'Se connecter';

  @override
  String get registerSuccessMessage =>
      'Votre compte a été créé. Bienvenue sur EMSIDrive !';

  @override
  String get verifyEmailTitle => 'Vérifiez votre adresse email';

  @override
  String verifyEmailSubtitle(String email) {
    return 'Nous avons envoyé un code à 6 chiffres à $email. Saisissez-le pour créer votre compte. Il est valable 15 minutes.';
  }

  @override
  String get verifyEmailSubmitLabel => 'Continuer';

  @override
  String get verifyEmailChangeAddressLabel => 'Modifier l’adresse e-mail';

  @override
  String get verifyEmailCodeResentMessage =>
      'Un nouveau code vient d’être envoyé.';

  @override
  String get invalidVerificationCodeErrorMessage =>
      'Code incorrect ou expiré. Vérifiez-le ou demandez-en un nouveau.';

  @override
  String get verificationCodeLimitErrorMessage =>
      'Trop de codes demandés pour cette adresse. Réessayez dans une heure.';

  @override
  String get validationEmailRequired => 'L\'adresse email est obligatoire.';

  @override
  String get validationEmailInvalid => 'Saisissez une adresse email valide.';

  @override
  String validationEmailDomain(String domain) {
    return 'Utilisez votre adresse email étudiante EMSI (@$domain).';
  }

  @override
  String get validationPasswordRequired => 'Le mot de passe est obligatoire.';

  @override
  String validationPasswordTooShort(int min) {
    return 'Le mot de passe doit contenir au moins $min caractères.';
  }

  @override
  String validationPasswordTooLong(int max) {
    return 'Le mot de passe ne peut pas dépasser $max caractères.';
  }

  @override
  String get validationFullNameRequired => 'Le nom complet est obligatoire.';

  @override
  String validationFullNameTooLong(int max) {
    return 'Le nom complet ne peut pas dépasser $max caractères.';
  }

  @override
  String get validationPhoneNumberInvalid =>
      'Saisissez un numéro valide (9 à 20 chiffres, indicatif autorisé).';

  @override
  String get invalidCredentialsErrorMessage =>
      'Email ou mot de passe incorrect.';

  @override
  String get emailDomainNotAllowedErrorMessage =>
      'L\'inscription est réservée aux emails étudiants EMSI.';

  @override
  String get emailAlreadyUsedErrorMessage =>
      'Un compte existe déjà avec cette adresse email.';

  @override
  String get accountDisabledErrorMessage =>
      'Ce compte est désactivé. Contactez l\'administration.';

  @override
  String get timeoutErrorMessage =>
      'Le serveur met trop de temps à répondre. Réessayez.';

  @override
  String get homeGreeting => 'Bonjour,';

  @override
  String get homeSearchRideTitle => 'Trouver un trajet';

  @override
  String get homeSearchRideSubtitle => 'Votre campus, en bonne compagnie.';

  @override
  String get homeOfferRideTitle => 'Proposer un trajet';

  @override
  String get homeOfferRideSubtitle =>
      'Partagez votre trajet avec d\'autres étudiants.';

  @override
  String get homeUpcomingTripsTitle => 'Prochains trajets';

  @override
  String homeTripRoute(String origin, String destination) {
    return '$origin vers $destination';
  }

  @override
  String homeTripWithDriver(String time, String driver) {
    return '$time - avec $driver';
  }

  @override
  String homeTripPending(String time) {
    return '$time - en attente';
  }

  @override
  String get homeNoUpcomingTripsTitle => 'Aucun trajet à venir';

  @override
  String get homeNoUpcomingTripsMessage =>
      'Vos prochains trajets confirmés apparaîtront ici.';

  @override
  String get homeErrorTitle => 'Impossible de charger l\'accueil';

  @override
  String get tripStatusConfirmed => 'Confirmé';

  @override
  String get tripStatusPending => 'En attente';

  @override
  String get requestTitle => 'Nouvelle demande';

  @override
  String get offerTitle => 'Proposer un trajet';

  @override
  String get vehicleMotorcycle => 'Moto';

  @override
  String get vehicleCar => 'Voiture';

  @override
  String get vehicleAny => 'Peu importe';

  @override
  String get flowRequired => 'Renseignez ce champ.';

  @override
  String get demoOrigin => 'Guéliz, Marrakech';

  @override
  String get demoDistrict => 'Guéliz';

  @override
  String get demoCampus => 'EMSI Marrakech';

  @override
  String get tripOrigin => 'Départ';

  @override
  String get tripDestination => 'Destination';

  @override
  String get vehiclePreference => 'Véhicule souhaité';

  @override
  String get seatCount => 'Nombre de places';

  @override
  String get removeSeat => 'Retirer une place';

  @override
  String get addSeat => 'Ajouter une place';

  @override
  String get optionalMessage => 'Message (facultatif)';

  @override
  String get demoRideMessage => 'Je peux aussi partir à 08:30.';

  @override
  String get publishOffer => 'Publier le trajet';

  @override
  String get publishRequest => 'Publier la demande';

  @override
  String get demoOfferSaved => 'Trajet proposé dans la démonstration.';

  @override
  String get nearbyTitle => 'Conducteurs proches';

  @override
  String get nearestSort => 'Plus proches';

  @override
  String get ratingSort => 'Mieux notés';

  @override
  String get driverTitle => 'Conducteur';

  @override
  String get averageRating => 'Note moyenne';

  @override
  String get vehicleLabel => 'Véhicule';

  @override
  String get offeredTrip => 'Trajet proposé';

  @override
  String get demoDay => 'Lundi 2 nov.';

  @override
  String get remainingSeats => 'Places restantes';

  @override
  String get fuelContribution => 'Part des frais d’essence';

  @override
  String get sendRequest => 'Envoyer une demande';

  @override
  String get trackingTitle => 'Suivi du trajet';

  @override
  String get arrivalDistance => 'À 1,2 km de votre point de départ.';

  @override
  String get onTheWay => 'En route';

  @override
  String get messageDriver => 'Message';

  @override
  String get callDriver => 'Appeler';

  @override
  String get cancelRideRequest => 'Annuler la demande';

  @override
  String get demoOnlyAction => 'Action indisponible dans la démonstration.';

  @override
  String get fuelTitle => 'Frais d’essence';

  @override
  String get fuelAmountError =>
      'Saisissez un montant avec deux décimales maximum.';

  @override
  String get fuelRemovePassenger => 'Retirer un passager';

  @override
  String get fuelAddPassenger => 'Ajouter un passager';

  @override
  String get fuelSummary => 'Total 40 MAD, partagé entre 4 personnes';

  @override
  String get yourShare => 'Votre part';

  @override
  String get costBreakdown => 'Répartition';

  @override
  String get totalAmount => 'Montant total';

  @override
  String get passengers => 'Passagers';

  @override
  String get sharePerPerson => 'Part de chacun';

  @override
  String get participants => 'Participants';

  @override
  String get youLabel => 'Vous';

  @override
  String get confirmShare => 'Confirmer ma part';

  @override
  String get reviewTitle => 'Évaluer le trajet';

  @override
  String get reviewPrompt => 'Comment était le trajet avec Salma ?';

  @override
  String get demoRoute => 'Guéliz vers EMSI Marrakech';

  @override
  String get reviewHighlights => 'Ce qui vous a plu';

  @override
  String get reviewPunctual => 'Ponctuelle';

  @override
  String get reviewSafe => 'Conduite sûre';

  @override
  String get reviewFriendly => 'Sympathique';

  @override
  String get reviewClean => 'Véhicule propre';

  @override
  String get reviewComment => 'Commentaire (facultatif)';

  @override
  String get demoReviewComment =>
      'Trajet agréable, arrivée à l’heure avant le cours.';

  @override
  String get submitReview => 'Envoyer l’évaluation';

  @override
  String get demoReviewSaved => 'Évaluation envoyée dans la démonstration.';

  @override
  String get scheduleTitle => 'Mon emploi du temps';

  @override
  String get scheduleImportTitle => 'Importez votre emploi du temps';

  @override
  String get scheduleFormats => 'Photo, capture d’écran ou PDF';

  @override
  String get chooseFile => 'Choisir un fichier';

  @override
  String get takePhoto => 'Prendre une photo';

  @override
  String get removeFile => 'Retirer';

  @override
  String get scheduleAssistant =>
      'L’assistant repère vos heures d’arrivée et de départ et cherche les conducteurs aux mêmes horaires. Cet aperçu utilise un emploi du temps de démonstration.';

  @override
  String get analyzeSchedule => 'Analyser mon emploi du temps';

  @override
  String get slotsTitle => 'Vérifier mes créneaux';

  @override
  String get reviewSlotsHint =>
      'Corrigez si besoin avant de lancer la recherche.';

  @override
  String get mondayShort => 'Lun';

  @override
  String get tuesdayShort => 'Mar';

  @override
  String get wednesdayShort => 'Mer';

  @override
  String get thursdayShort => 'Jeu';

  @override
  String get fridayShort => 'Ven';

  @override
  String get monday => 'Lundi';

  @override
  String get tuesday => 'Mardi';

  @override
  String get wednesday => 'Mercredi';

  @override
  String get thursday => 'Jeudi';

  @override
  String get friday => 'Vendredi';

  @override
  String get morningTrip => 'Trajet du matin';

  @override
  String get eveningTrip => 'Trajet du soir';

  @override
  String get searchSharedTrips => 'Chercher des trajets partagés';

  @override
  String get aiLabel => 'IA';

  @override
  String get suggestionsTitle => 'Suggestions';

  @override
  String get suggestionsIntro =>
      '4 conducteurs ont des horaires proches des vôtres. Triés par compatibilité.';

  @override
  String get mondayMorning => 'Lun matin';

  @override
  String get tuesdayMorning => 'Mar matin';

  @override
  String get thursdayMorning => 'Jeu matin';

  @override
  String get wednesdayEvening => 'Mer soir';

  @override
  String get fridayEvening => 'Ven soir';

  @override
  String get proposeAction => 'Proposer';

  @override
  String get compatibilityTitle => 'Compatibilité';

  @override
  String get yourClasses => 'Vos cours';

  @override
  String get driverClasses => 'Ses cours';

  @override
  String get sharedClasses => 'En commun';

  @override
  String get matchEveningTime => 'Retour 18:30';

  @override
  String get matchRoundTrip => 'Aller 08:15 – retour 12:30';

  @override
  String get fuelPerTrip => 'Part d’essence par trajet';

  @override
  String get proposeCarpool => 'Proposer le covoiturage';

  @override
  String get ignoreSuggestion => 'Ignorer';

  @override
  String get demoProposalSaved => 'Proposition envoyée dans la démonstration.';

  @override
  String get proposalNotification => 'Omar K. vous propose de covoiturer';

  @override
  String get proposalNotificationBody =>
      '4 créneaux en commun : lundi, mardi et jeudi matin. Compatibilité 85 %.';

  @override
  String get acceptedNotification => 'Salma B. a accepté votre proposition';

  @override
  String get acceptedNotificationBody =>
      'Premier trajet lundi à 08:15, départ Guéliz.';

  @override
  String get matchNotification => 'Nouveau conducteur compatible';

  @override
  String get matchNotificationBody =>
      'Imane R. a un trajet mercredi soir qui correspond à votre emploi du temps.';

  @override
  String get reminderNotification => 'Rappel de trajet';

  @override
  String get reminderNotificationBody =>
      'Demain 08:15 avec Salma B. Pensez à confirmer votre part d’essence.';

  @override
  String get acceptProposal => 'Accepter';

  @override
  String get declineProposal => 'Refuser';

  @override
  String get proposalAccepted => 'Proposition acceptée';

  @override
  String get proposalDeclined => 'Proposition refusée';

  @override
  String get signOutLabel => 'Se déconnecter';

  @override
  String get signOutError => 'La déconnexion a échoué. Réessayez.';

  @override
  String get rideRequests => 'Demandes';

  @override
  String get rideOffers => 'Offres';

  @override
  String get myAcceptedRides => 'Mes trajets';

  @override
  String get rideModePassenger => 'Passager';

  @override
  String get rideModeDriver => 'Conducteur';

  @override
  String get rideSectionOffersForPassenger => 'Trajets proposés';

  @override
  String get rideSectionMyRequests => 'Mes demandes';

  @override
  String get rideSectionPassengers => 'Passagers';

  @override
  String get rideSectionMyOffers => 'Mes offres';

  @override
  String get rideFabRequest => 'Je cherche un trajet';

  @override
  String get rideFabOffer => 'Proposer un trajet';

  @override
  String get rideDriverNeedsVehicle =>
      'Ajoute ton véhicule pour proposer des trajets aux passagers.';

  @override
  String get rideAddVehicle => 'Ajouter un véhicule';

  @override
  String get rideEmptyOffersForPassenger =>
      'Aucun trajet proposé pour le moment. Publie une demande : les conducteurs la verront.';

  @override
  String get rideEmptyPassengers =>
      'Aucun passager ne cherche de trajet pour le moment.';

  @override
  String get rideEmptyMyRequests => 'Tu n’as pas encore de demande.';

  @override
  String get rideEmptyMyOffers => 'Tu n’as pas encore proposé de trajet.';

  @override
  String get composerRequestTitle => 'Nouvelle demande';

  @override
  String get composerOfferTitle => 'Nouvelle offre';

  @override
  String get composerStepWhere => 'Où vas-tu ?';

  @override
  String get composerStepWhen => 'Quand pars-tu ?';

  @override
  String get composerStepDetails => 'Derniers détails';

  @override
  String composerStepCounter(int step) {
    return 'Étape $step sur 3';
  }

  @override
  String get composerNext => 'Suivant';

  @override
  String get composerBack => 'Retour';

  @override
  String get composerCampusLabel => 'Campus';

  @override
  String get composerCityPointHint => 'Ton point de rendez-vous en ville';

  @override
  String get composerWhenIn30 => 'Dans 30 min';

  @override
  String get composerWhenIn1h => 'Dans 1 h';

  @override
  String get composerWhenTomorrow8 => 'Demain 8:00';

  @override
  String get composerWhenOther => 'Autre date…';

  @override
  String get composerPricePerSeat => 'Prix par place';

  @override
  String get composerPriceMustBePositive =>
      'Le prix doit être supérieur à 0 DH.';

  @override
  String composerPriceValue(String price) {
    return '$price DH';
  }

  @override
  String get composerPublishedRequest =>
      'Demande publiée. Les conducteurs peuvent la voir.';

  @override
  String get composerPublishedOffer =>
      'Trajet publié. Les passagers peuvent le réserver.';

  @override
  String get refreshListings => 'Actualiser';

  @override
  String get marketplaceLoadError =>
      'Connexion au service indisponible. Réessayez.';

  @override
  String get noRideRequests => 'Aucune demande à venir.';

  @override
  String get noRideOffers => 'Aucune offre à venir.';

  @override
  String get noAcceptedRides => 'Aucun trajet accepté.';

  @override
  String get rideRequestDetail => 'Demande de trajet';

  @override
  String get rideOfferDetail => 'Offre de trajet';

  @override
  String get approximatePickup =>
      'Le point en ville est approximatif avant l’acceptation.';

  @override
  String get acceptRide => 'Accepter le trajet';

  @override
  String get acceptRideError =>
      'Impossible d’accepter ce trajet. Vérifiez sa disponibilité.';

  @override
  String get ownRideListing => 'Vous avez publié cette annonce.';

  @override
  String get rideUnavailable => 'Ce trajet n’est plus disponible.';

  @override
  String get acceptedRideTitle => 'Trajet accepté';

  @override
  String get rideChat => 'Chat';

  @override
  String get driverLocation => 'Position du conducteur';

  @override
  String get sendChatError => 'Le message n’a pas pu être envoyé.';

  @override
  String get liveSharingError =>
      'Le partage de position a rencontré un problème.';

  @override
  String get youDrive => 'Vous conduisez';

  @override
  String get youRide => 'Vous êtes passager';

  @override
  String get locationSharingHint =>
      'Votre passager voit votre position pendant que cet écran reste ouvert et que le partage est actif.';

  @override
  String get startLiveSharing => 'Partager ma position';

  @override
  String get stopLiveSharing => 'Arrêter le partage';

  @override
  String get noLiveLocation =>
      'Le conducteur ne partage pas sa position actuellement.';

  @override
  String get noChatMessages => 'Aucun message pour le moment.';

  @override
  String get writeChatMessage => 'Écrire un message';

  @override
  String get sendChatMessage => 'Envoyer le message';

  @override
  String get noRideNotices => 'Aucune notification de trajet.';

  @override
  String get openAcceptedRide => 'Ouvrir le trajet et le chat';

  @override
  String get departureMustBeFuture =>
      'Choisissez une date et une heure de départ à venir.';

  @override
  String get publishRideError => 'Impossible de publier le trajet. Réessayez.';

  @override
  String requestAcceptedNotice(String name) {
    return '$name a accepté votre demande';
  }

  @override
  String offerAcceptedNotice(String name) {
    return '$name a accepté votre offre';
  }

  @override
  String get campusTarga => 'EMSI Marrakech Targa';

  @override
  String get campusCentre => 'EMSI Marrakech Centre';

  @override
  String get campusCentreAddress => 'Lot Bouizgaren, route de Safi';

  @override
  String get campusDirectionHint =>
      'Choisissez le sens du trajet et un campus EMSI.';

  @override
  String get towardCampus => 'Vers l’EMSI';

  @override
  String get fromCampus => 'Depuis l’EMSI';

  @override
  String get chooseMapPoint => 'Choisir un point sur la carte';

  @override
  String get changeMapPoint => 'Modifier le point ou voir l’itinéraire';

  @override
  String get marrakechMapTitle => 'Carte de Marrakech';

  @override
  String get mapUnavailable => 'La carte de Marrakech est indisponible.';

  @override
  String get pickPointHint =>
      'Touchez la carte pour placer le repère à Marrakech.';

  @override
  String get pointOutsideMarrakech =>
      'Choisissez un point à l’intérieur de Marrakech.';

  @override
  String get locationDisabled =>
      'Activez la localisation ou choisissez un point sur la carte.';

  @override
  String get locationDenied =>
      'Autorisez la localisation dans les réglages ou choisissez un point sur la carte.';

  @override
  String get locationUnavailable =>
      'Position introuvable. Choisissez un point sur la carte.';

  @override
  String get locatingPosition => 'Recherche de la position…';

  @override
  String get useMyLocation => 'Ma position';

  @override
  String get previewRoadRoute => 'Voir l’itinéraire';

  @override
  String get calculatingRoute => 'Calcul en cours…';

  @override
  String get roadRouteError =>
      'Impossible de calculer l’itinéraire. Vous pouvez réessayer.';

  @override
  String get routingPrivacyHint =>
      'Le calcul d’itinéraire envoie les deux points à OSRM.';

  @override
  String get roadRouteSource => 'Itinéraire routier estimé · OSRM';

  @override
  String get confirmMapPoint => 'Confirmer ce point';

  @override
  String chosenCoordinates(String latitude, String longitude) {
    return 'Point choisi : $latitude, $longitude';
  }

  @override
  String roadRouteSummary(String distance, int minutes) {
    return '$distance km · environ $minutes min';
  }

  @override
  String seatsValue(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count places',
      one: '1 place',
    );
    return '$_temp0';
  }

  @override
  String nearbyDriverSummary(String major, String distance, String time) {
    return '$major · $distance km · $time';
  }

  @override
  String driverAcademicSummary(String major) {
    return '$major · EMSI Marrakech';
  }

  @override
  String amountMad(int amount) {
    return '$amount MAD';
  }

  @override
  String arrivalEstimate(String name) {
    return '$name arrive dans 4 min';
  }

  @override
  String ratingOutOfFive(int value) {
    return '$value sur 5';
  }

  @override
  String detectedSlots(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count cours détectés cette semaine',
      one: '1 cours détecté cette semaine',
    );
    return '$_temp0';
  }

  @override
  String commonSlots(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count créneaux en commun',
      one: '1 créneau en commun',
    );
    return '$_temp0';
  }

  @override
  String suggestionDriverSummary(String major, String distance) {
    return '$major · $distance km de chez vous';
  }

  @override
  String matchMorningTime(String time) {
    return 'Aller $time';
  }

  @override
  String get timetableImportHint => 'Photo ou PDF (1 à 3 pages) · 8 Mo max.';

  @override
  String get timetableGroup => 'Classe / groupe';

  @override
  String get timetableGroupHint =>
      'Indiquez le groupe exact si le document en contient plusieurs.';

  @override
  String get timetableAiNotice =>
      'Le service en ligne reçoit votre document pour lire les horaires. Le serveur efface le document après traitement.';

  @override
  String get timetableManual => 'Saisir mes horaires manuellement';

  @override
  String get timetableEdit => 'Modifier mon emploi du temps';

  @override
  String get timetableDelete => 'Supprimer mon emploi du temps';

  @override
  String get timetableDeleteConfirm =>
      'Supprimer les cours enregistrés et désactiver leurs suggestions ?';

  @override
  String get timetableCancel => 'Annuler';

  @override
  String get timetableReload => 'Actualiser';

  @override
  String get timetableReview =>
      'Vérifiez les jours, horaires et dates de validité, puis cochez la confirmation pour enregistrer. Les séances complètes peuvent être confirmées ensemble ; corrigez seulement celles qui en ont besoin.';

  @override
  String get timetableOriginal => 'Voir la photo originale';

  @override
  String get timetableName => 'Nom de l’emploi du temps';

  @override
  String get timetableFrom => 'Valable à partir du';

  @override
  String get timetableUntil => 'Valable jusqu’au';

  @override
  String get timetableUnknown => 'À renseigner';

  @override
  String get timetableNeedsReview =>
      'Vérifiez cette séance. Touchez-la pour corriger ; si tout est juste, cochez la confirmation en bas.';

  @override
  String get timetableRemoveCourse => 'Supprimer cette séance';

  @override
  String get timetableAddCourse => 'Ajouter une séance';

  @override
  String get timetableOverlap =>
      'Des cours se chevauchent le même jour. Corrigez les horaires.';

  @override
  String get timetableIncomplete =>
      'Renseignez le nom, la période de validité (un an maximum) et les jours et horaires des séances. Validez les horaires incertains.';

  @override
  String get timetableConfirm =>
      'J’ai vérifié les jours, les horaires et la période de validité.';

  @override
  String get timetableSave => 'Enregistrer mon emploi du temps';

  @override
  String get timetableThursday => 'Jeudi';

  @override
  String get timetableFriday => 'Vendredi';

  @override
  String get timetableSaturday => 'Samedi';

  @override
  String get timetableSunday => 'Dimanche';

  @override
  String get timetableCourse => 'Modifier une séance';

  @override
  String get timetableSubject => 'Matière';

  @override
  String get timetableDay => 'Jour';

  @override
  String get timetableStart => 'Début (HH:mm)';

  @override
  String get timetableEnd => 'Fin (HH:mm)';

  @override
  String get timetableCampus => 'Campus';

  @override
  String get timetableRoom => 'Salle / lieu (facultatif)';

  @override
  String get timetableRequired => 'Champ obligatoire';

  @override
  String get timetableTimeInvalid =>
      'Utilisez HH:mm et une fin après le début.';

  @override
  String get timetableValidateCourse => 'Valider la séance';

  @override
  String get timetableMatchingHint =>
      'Offres disponibles dans les 7 prochains jours, pour votre campus et près de votre point sur la carte. Aller : arrivée avant votre premier horaire, avec la durée estimée et 10 min de marge. Retour : départ dans l’heure après votre dernier horaire. La proximité est calculée à vol d’oiseau ; vérifiez le rendez-vous et l’itinéraire avant de réserver.';

  @override
  String timetableCommute(int minutes) {
    return 'Durée estimée de votre trajet : $minutes min';
  }

  @override
  String get timetableNoMatches =>
      'Aucun trajet disponible pour ces horaires pour le moment. Vous pouvez consulter les autres trajets ou revenir plus tard.';

  @override
  String get timetableBeforeCourse => 'Début du premier cours :';

  @override
  String get timetableAfterCourse => 'Fin du dernier cours :';

  @override
  String get timetableFileSize =>
      'Le fichier doit contenir entre 1 octet et 8 Mo.';

  @override
  String get timetablePdfPages => 'Choisissez un PDF de 1 à 3 pages.';

  @override
  String get timetableFileError =>
      'Document illisible ou format non pris en charge. Choisissez une image JPEG/PNG ou un PDF non protégé.';

  @override
  String get timetableSignIn =>
      'Reconnectez-vous pour accéder à votre emploi du temps.';

  @override
  String get timetableNetworkError =>
      'Connexion impossible ou délai dépassé. Vérifiez votre connexion puis réessayez.';

  @override
  String get timetableAmbiguous =>
      'Plusieurs groupes ou tableaux sont visibles. Recadrez votre emploi du temps ou précisez le groupe exact.';

  @override
  String get timetableNotDetected =>
      'Aucun emploi du temps exploitable détecté. Choisissez une image plus nette et bien cadrée.';

  @override
  String get timetableRateLimit =>
      'Analyse occupée. Réessayez dans un instant ou saisissez vos horaires.';

  @override
  String get timetableAiError =>
      'Les modèles d’analyse n’ont pas fourni de résultat exploitable. Réimportez votre document ou saisissez vos horaires manuellement ; votre planning enregistré reste disponible.';

  @override
  String get timetableChanged =>
      'Votre emploi du temps a changé depuis son ouverture. Revenez à l’import, actualisez puis ouvrez la dernière version.';

  @override
  String get timetableNotSaved =>
      'Enregistrez et confirmez d’abord votre emploi du temps.';

  @override
  String get timetableGenericError =>
      'L’opération a échoué. Réessayez ; votre emploi du temps enregistré reste disponible.';

  @override
  String get navPlanning => 'Planning';

  @override
  String get profileEdit => 'Modifier mes informations';

  @override
  String get profileEditHint =>
      'Retrouvez vos informations à chaque connexion. Les champs facultatifs peuvent être complétés plus tard.';

  @override
  String get profilePersonal => 'Informations personnelles';

  @override
  String get profileStudies => 'Mes études';

  @override
  String get profilePreferences => 'Préférences de trajet';

  @override
  String get profilePreferencesHint =>
      'Ces choix seront proposés dans vos prochains formulaires.';

  @override
  String get profileCampus => 'Campus habituel';

  @override
  String get profileNoPreference => 'Aucune préférence';

  @override
  String get profileMajor => 'Filière / groupe';

  @override
  String get profileMajorHint => 'Ex. : 5IIR · 2DSI';

  @override
  String get profileYear => 'Année universitaire';

  @override
  String get profileYearHint => 'Ex. : 2026-2027';

  @override
  String get profileNotSet => 'Non renseigné';

  @override
  String get profileEmailFixed => 'Cet email identifie votre compte.';

  @override
  String get profileNameRequired => 'Renseignez votre nom complet.';

  @override
  String get profilePhoneInvalid =>
      'Numéro invalide : 9 à 20 chiffres, avec éventuellement un + au début (20 caractères maximum).';

  @override
  String get profileSave => 'Enregistrer les modifications';

  @override
  String get profileSaved => 'Vos informations sont enregistrées.';

  @override
  String get profileSignIn => 'Connectez-vous pour retrouver votre profil.';

  @override
  String get profileOperationError =>
      'Impossible de charger ou d’enregistrer vos informations. Réessayez.';

  @override
  String get planningIntro =>
      'Vos horaires de présence à l’EMSI et vos trajets, sans les matières.';

  @override
  String get planningEmptyTitle => 'Votre semaine commence ici';

  @override
  String get planningEmptyHint =>
      'Importez votre emploi du temps ou saisissez vos cours pour trouver des trajets adaptés à vos horaires.';

  @override
  String get planningImport => 'Ajouter mon emploi du temps';

  @override
  String get planningManage => 'Gérer mon emploi du temps';

  @override
  String get planningFreeDay => 'Libre';

  @override
  String get homeActionsTitle => 'Comment voyagez-vous ?';

  @override
  String get ridesIntro =>
      'Trouvez une place, proposez la vôtre et retrouvez vos réservations.';

  @override
  String get ridesTools => 'Autres outils';

  @override
  String get rideFormRoute => 'Votre itinéraire';

  @override
  String get rideFormRouteHint =>
      'Choisissez le campus et votre point de rendez-vous.';

  @override
  String get rideFormDeparture => 'Date et heure';

  @override
  String get rideFormDetails => 'Places et préférences';

  @override
  String get rideFormSummary => 'Votre trajet en un coup d’œil';

  @override
  String get ridePointReady => 'Point de rendez-vous sélectionné';

  @override
  String get mapSelectionTitle => 'Votre point de rendez-vous';

  @override
  String get mapSelectionHint =>
      'Touchez un lieu sur la carte ou utilisez votre position.';

  @override
  String get mapSelectedHint =>
      'Vous pouvez déplacer le repère en touchant un autre lieu.';

  @override
  String get mapCampusSummary => 'Campus du trajet';

  @override
  String get mapCoordinatesDetails => 'Voir les coordonnées';

  @override
  String get mapRouteLabel => 'Aperçu de l’itinéraire';

  @override
  String get rideMyListings => 'Mes annonces';

  @override
  String get rideActiveTrips => 'En cours et à venir';

  @override
  String get rideHistory => 'Historique';

  @override
  String get rideNoHistory => 'Aucun trajet terminé ou annulé.';

  @override
  String get rideEditListing => 'Modifier l’annonce';

  @override
  String get rideSaveListing => 'Enregistrer les modifications';

  @override
  String get rideCancelListing => 'Annuler l’annonce';

  @override
  String get rideCancelBooking => 'Annuler cette réservation';

  @override
  String get rideStart => 'Démarrer le trajet';

  @override
  String get rideComplete => 'Terminer le trajet';

  @override
  String get rideActionFailed =>
      'Action impossible. Le trajet a peut-être changé. Actualisez puis réessayez.';

  @override
  String get rideConfirmAction => 'Confirmer l’action';

  @override
  String get rideCancelListingHint =>
      'L’annonce sera fermée et toutes ses réservations actives seront annulées. Les participants seront prévenus.';

  @override
  String get rideCancelBookingHint =>
      'Cette réservation sera annulée et l’autre participant sera prévenu.';

  @override
  String get rideStartHint =>
      'Le trajet commencera pour tous les passagers confirmés. Les nouvelles réservations seront fermées.';

  @override
  String get rideCompleteHint =>
      'Le trajet sera terminé pour tous les passagers et le partage de position sera arrêté.';

  @override
  String get rideConfirm => 'Confirmer';

  @override
  String get rideKeep => 'Retour';

  @override
  String get rideReadOnlyChat =>
      'Ce trajet est clos. Les messages restent consultables.';

  @override
  String get rideEditLocked =>
      'La modification est disponible avant toute réservation. Pour changer un trajet déjà réservé, annulez l’annonce et prévenez les participants.';

  @override
  String get rideStatusOpen => 'Disponible';

  @override
  String get rideStatusFull => 'Complet';

  @override
  String get rideStatusMatched => 'Réservé';

  @override
  String get rideStatusOngoing => 'En route';

  @override
  String get rideStatusCompleted => 'Terminé';

  @override
  String get rideStatusCancelled => 'Annulé';

  @override
  String get rideStatusExpired => 'Expiré';

  @override
  String get rideNoticeCancelled => 'Le trajet a été annulé';

  @override
  String get rideNoticeStarted => 'Le conducteur a démarré le trajet';

  @override
  String get rideNoticeCompleted => 'Le trajet est terminé';

  @override
  String get sessionRestoring => 'Restauration de votre session…';

  @override
  String get sessionRestoreUnavailable =>
      'Impossible de vérifier votre session. Vérifiez votre connexion et réessayez. Vos identifiants enregistrés sont conservés.';

  @override
  String get sessionRetry => 'Réessayer';

  @override
  String get sessionUseAnotherAccount => 'Utiliser un autre compte';

  @override
  String get biometricScanning => 'Touchez le capteur d’empreinte…';

  @override
  String get biometricUnlocked => 'Empreinte reconnue';

  @override
  String get biometricUsePassword => 'Utiliser le mot de passe';

  @override
  String get biometricEnableReason =>
      'Confirmez votre empreinte pour activer la connexion rapide';

  @override
  String get biometricLockedOut =>
      'Trop de tentatives. Réessayez plus tard ou utilisez votre mot de passe.';

  @override
  String get biometricUnavailable =>
      'Aucune empreinte n’est disponible sur cet appareil. Utilisez votre mot de passe.';

  @override
  String get biometricFailed => 'Empreinte non reconnue. Réessayez.';

  @override
  String get biometricSecurityTitle => 'Sécurité';

  @override
  String get biometricSettingTitle => 'Connexion par empreinte';

  @override
  String get biometricSettingSubtitle =>
      'Vous connecter avec votre empreinte au lieu de l’email et du mot de passe.';

  @override
  String get biometricSettingUnavailable =>
      'Enregistrez une empreinte dans les réglages du téléphone pour activer cette option.';

  @override
  String get biometricOfferTitle => 'Activer l’empreinte ?';

  @override
  String get biometricOfferBody =>
      'Connectez-vous ensuite d’une simple empreinte, même après une déconnexion. Votre mot de passe n’est jamais enregistré sur le téléphone.';

  @override
  String get biometricUnlinked =>
      'Ce téléphone n’est plus lié à votre compte. Connectez-vous avec votre mot de passe.';

  @override
  String get biometricNetworkError =>
      'Connexion au serveur impossible. Vérifiez votre réseau et réessayez.';

  @override
  String biometricWelcomeBack(String name) {
    return 'Bon retour, $name';
  }

  @override
  String get biometricSignInButton => 'Se connecter avec l’empreinte';

  @override
  String get biometricSignInReason =>
      'Confirmez votre identité pour vous connecter à EMSIDrive';

  @override
  String get biometricSwitchAccount => 'Changer de compte';

  @override
  String get biometricPromptTitle => 'Connexion à EMSIDrive';

  @override
  String get biometricCancel => 'Annuler';

  @override
  String get biometricPromptHint => 'Vérification de votre identité';

  @override
  String get biometricCancelledHint =>
      'Empreinte non reconnue ? Réessayez ou utilisez votre mot de passe.';

  @override
  String get biometricDisableTitle => 'Désactiver la connexion par empreinte ?';

  @override
  String get biometricDisableBody =>
      'Vous devrez saisir votre email et votre mot de passe pour vous reconnecter. Vous pourrez la réactiver depuis le Profil.';

  @override
  String get biometricDisableConfirm => 'Désactiver';

  @override
  String get biometricSwitchTitle => 'Changer de compte ?';

  @override
  String biometricSwitchBody(String email) {
    return 'Ce téléphone ne sera plus lié à $email. La connexion par empreinte devra être réactivée.';
  }

  @override
  String get biometricOfferAccept => 'Activer';

  @override
  String get biometricOfferLater => 'Plus tard';

  @override
  String get biometricEnabledMessage => 'Connexion par empreinte activée.';

  @override
  String get homeHeroTitle => 'On y va ?';

  @override
  String get homePlanTitle => 'Mon planning';

  @override
  String get homePlanSubtitle => 'Consultez vos trajets et réservations.';

  @override
  String get homeSeeAll => 'Tout voir';

  @override
  String get timetableHero => 'Votre emploi du temps';

  @override
  String get timetableStepImport => '1. Importer';

  @override
  String get timetableStepReview => '2. Vérifier';

  @override
  String get timetableStepRide => '3. Réserver';

  @override
  String get timetableSession => 'Séance';

  @override
  String get timetableSaveAndRide => 'Enregistrer et réserver un trajet';

  @override
  String get timetableAnalyzing =>
      'L’analyse des jours et horaires de votre emploi du temps est en cours. Vous pouvez annuler l’attente à tout moment.';

  @override
  String get timetableGeminiSetup =>
      'L’analyse attend la configuration du service sur le serveur. Vous pouvez saisir vos horaires manuellement en attendant.';

  @override
  String get importCheckStatus => 'Vérifier l’état de mon import';

  @override
  String get importBackgroundTitle => 'Votre planning se prépare';

  @override
  String get importBackgroundHint =>
      'Vous pouvez quitter cet écran et utiliser l’application. Retrouvez le résultat dans Planning ou Profil, même après avoir fermé l’application.';

  @override
  String get importReadyTitle => 'Votre planning numérique est prêt';

  @override
  String get importReadyHint =>
      'Vérifiez les jours et les horaires, puis enregistrez votre présence pour trouver un trajet.';

  @override
  String get importFailedTitle => 'L’import n’a pas abouti';

  @override
  String get importDismiss => 'Ignorer cet import';

  @override
  String get importReviewPresence => 'Vérifier mon planning numérique';

  @override
  String get importUploading =>
      'Envoi du document… L’analyse continuera en arrière-plan.';

  @override
  String get presenceDigitalTitle => 'Mes horaires de présence';

  @override
  String get presenceDigitalHint =>
      'Pour vos trajets, nous retenons l’arrivée avant la première séance et le départ après la dernière, sans matière ni enseignant.';

  @override
  String presenceArrival(String time) {
    return 'Arrivée avant $time';
  }

  @override
  String presenceLeaving(String time) {
    return 'Départ après $time';
  }

  @override
  String get matchJourneyTitle => 'Près de chez vous, aux bons horaires';

  @override
  String get matchJourneyHint =>
      'Choisissez votre campus et votre point habituel. Nous cherchons des conducteurs ayant publié une offre réservable, près de ce point et compatible avec votre planning.';

  @override
  String get matchChoosePoint => 'Choisir mon point sur la carte';

  @override
  String get matchPointSelected => 'Point choisi · modifier sur la carte';

  @override
  String get matchPointRequired =>
      'Choisissez votre point de départ pour rechercher des conducteurs proches.';

  @override
  String matchRadius(int meters) {
    return 'Rayon de recherche : $meters m';
  }

  @override
  String get matchSearch => 'Actualiser les trajets';

  @override
  String get matchBothDirections => 'Aller et retour';

  @override
  String get matchOutbound => 'Vers l’EMSI';

  @override
  String get matchReturn => 'Depuis l’EMSI';

  @override
  String matchDistance(int meters) {
    return 'À environ $meters m';
  }

  @override
  String get matchCreateRequest => 'Publier une demande de trajet';

  @override
  String get timetableSuggestedDates =>
      'Période proposée : les 7 prochains jours. Modifiez les dates ci-dessous si votre emploi du temps s’applique plus longtemps.';

  @override
  String get timetableUseWeekPeriod => 'Utiliser les 7 prochains jours';

  @override
  String get timetableMissingName => 'Donnez un nom à votre emploi du temps.';

  @override
  String get timetableNoSessions =>
      'Ajoutez au moins une séance avant d’enregistrer.';

  @override
  String get timetableTooManySessions => 'Conservez au maximum 80 séances.';

  @override
  String timetableMissingTimes(int count) {
    return 'Complétez le jour et les horaires de $count séance(s) pour activer l’enregistrement.';
  }

  @override
  String get timetableInvalidDates =>
      'Choisissez une période de validité ordonnée, d’un an maximum.';

  @override
  String get timetableProfileHint => 'Consulter ou modifier mes horaires.';

  @override
  String get appearanceTitle => 'Apparence';

  @override
  String get appearanceLight => 'Clair';

  @override
  String get appearanceDark => 'Sombre';

  @override
  String get appearanceSystem => 'Auto';

  @override
  String get appearanceSaveError =>
      'Thème appliqué, mais le choix n’a pas pu être mémorisé.';

  @override
  String get fridayStartAt15 => 'Commencer vendredi à 15:00';

  @override
  String get planningArrival => 'Arrivée';

  @override
  String get planningLeaving => 'Départ';

  @override
  String get planningReserve => 'Réserver un trajet';

  @override
  String get planningReplace => 'Remplacer mon emploi du temps';

  @override
  String get matchYourPoint => 'Mon point de départ';

  @override
  String get matchPickupMarkers =>
      'Points de rendez-vous approximatifs des conducteurs.';

  @override
  String get matchFilters => 'Filtres et durée du trajet';

  @override
  String get matchShowOnMap => 'Sur la carte';

  @override
  String get matchReserve => 'Réserver';

  @override
  String get matchAddDemoRides => 'Ajouter 3 trajets de test';

  @override
  String get matchDemoLabel => 'Trajet de test · conducteur fictif';

  @override
  String matchOfferCount(int count) {
    return '$count trajet(s) disponible(s)';
  }

  @override
  String matchRouteFallback(int minutes) {
    return 'Itinéraire indisponible. Durée utilisée : $minutes min, modifiable dans les filtres.';
  }

  @override
  String get demoNoUpcomingDay =>
      'Aucun horaire à venir cette semaine. Vérifiez les dates de votre planning.';

  @override
  String get tripReserved => 'Réservation confirmée';

  @override
  String get tripDriverComing => 'Conducteur en route';

  @override
  String get tripDriverArrived => 'Conducteur au rendez-vous';

  @override
  String get tripInProgress => 'Trajet en cours';

  @override
  String get tripCompleted => 'Trajet terminé';

  @override
  String get tripCancelled => 'Trajet annulé';

  @override
  String get tripBookingConfirmed => 'Votre trajet est confirmé';

  @override
  String get tripFollow => 'Suivre le trajet';

  @override
  String tripNewMessage(String name) {
    return 'Nouveau message de $name';
  }

  @override
  String get tripRecenter => 'Recentrer la carte';

  @override
  String tripEtaMinutes(int minutes) {
    return 'Environ $minutes min';
  }

  @override
  String tripEtaAt(String time) {
    return 'Arrivée estimée à $time';
  }

  @override
  String get tripEtaPickup => 'jusqu’au point de rendez-vous';

  @override
  String get tripEtaDestination => 'jusqu’à votre destination';

  @override
  String get tripEtaEstimate => 'Estimation routière, hors trafic en direct.';

  @override
  String get tripEtaUnavailable => 'Estimation indisponible pour le moment.';

  @override
  String get tripWaitingGps => 'En attente de la position du conducteur';

  @override
  String get tripCalculatingEta => 'Calcul de l’arrivée…';

  @override
  String get tripGpsFresh => 'Position GPS récente · suivi en direct';

  @override
  String get tripConnectionLost =>
      'Connexion interrompue. Actualisation automatique dès le retour du réseau.';

  @override
  String get tripCancelQuestion => 'Annuler ce trajet ?';

  @override
  String get tripCancelHint => 'L’autre participant sera prévenu.';

  @override
  String get tripCancelAction => 'Annuler le trajet';

  @override
  String get tripUpdateError =>
      'Impossible de modifier l’état du trajet. Réessayez.';

  @override
  String get tripStartDriving => 'Partir et partager ma position';

  @override
  String get tripMarkArrived => 'Je suis au rendez-vous';

  @override
  String get tripStartJourney => 'Passager à bord · Continuer';

  @override
  String get tripCall => 'Appeler';

  @override
  String get tripContactChoice => 'Comment contacter ?';

  @override
  String get tripPhoneCall => 'Appel téléphonique';

  @override
  String get tripPhoneCallHint =>
      'Ouvrir le téléphone avec le numéro du contact.';

  @override
  String get tripWhatsApp => 'WhatsApp';

  @override
  String get tripWhatsAppHint =>
      'Ouvrir la conversation, puis toucher Appeler dans WhatsApp.';

  @override
  String get tripInternationalPhone =>
      'Un numéro avec indicatif international est nécessaire.';

  @override
  String get tripWhatsAppFailed =>
      'Impossible d’ouvrir WhatsApp. Essaie l’appel téléphonique.';

  @override
  String get tripPhoneMissing =>
      'Numéro indisponible. Demande à ton contact de l’ajouter dans son profil.';

  @override
  String get tripCallFailed =>
      'Impossible d’ouvrir le téléphone. Réessaie depuis ton application Téléphone.';

  @override
  String get tripPickupStop => '1 · Passager';

  @override
  String get tripFinalStop => '2 · Destination';

  @override
  String get tripPickupInstruction =>
      'D’abord, rejoindre le passager au point de rendez-vous.';

  @override
  String get tripDestinationInstruction =>
      'Passager à bord : continuer vers la destination.';

  @override
  String get tripFinishJourney => 'Terminer le trajet';

  @override
  String get tripGpsNotificationTitle => 'EMSIDrive · partage de position';

  @override
  String get tripGpsNotificationBody =>
      'Vos passagers suivent votre arrivée. Revenez dans EMSIDrive pour arrêter le partage.';

  @override
  String get tripSharingDisclosure =>
      'Partage avec vos passagers pendant le trajet, même écran éteint sur Android. Vous pouvez l’arrêter ici.';

  @override
  String get timetableLocalMode => 'Sur ce téléphone';

  @override
  String get timetableServerMode => 'En ligne';

  @override
  String get timetableLocalHint => 'Hors ligne · Document privé';

  @override
  String get timetableServerHint => 'Connexion requise pour analyser';

  @override
  String get timetableLocalRunning =>
      'Lecture en cours… Gardez cet écran ouvert.';

  @override
  String get timetableLocalReview =>
      'Vérifiez les horaires avant de confirmer.';

  @override
  String get timetableLocalNotDetected =>
      'Les jours ou les en-têtes horaires ne sont pas assez lisibles. Essayez une photo plus nette et droite, l’analyse en ligne ou la saisie manuelle.';

  @override
  String get timetableLocalAmbiguous =>
      'Les horaires lus sont contradictoires ou se chevauchent. Essayez une photo plus nette, l’analyse en ligne ou la saisie manuelle.';

  @override
  String get timetableLocalMemory =>
      'Cette image utilise trop de mémoire. Recadrez la photo autour du tableau puis réessayez.';

  @override
  String get timetableLocalBusy =>
      'La lecture précédente se termine. Patientez quelques instants puis réessayez.';

  @override
  String get timetableLocalFailed =>
      'La lecture sur le téléphone a échoué. Vous pouvez réessayer, choisir En ligne ou saisir vos horaires manuellement.';

  @override
  String get pushSettingTitle => 'Notifications du téléphone';

  @override
  String get pushSettingEnable => 'Activer les notifications';

  @override
  String get pushSettingDescription =>
      'Recevez les acceptations, les messages et les changements de trajet même lorsque l’application est fermée.';

  @override
  String get pushSettingUnavailable =>
      'La configuration Firebase doit être ajoutée à cette version de l’application.';

  @override
  String get pushSettingDenied =>
      'Autorisez les notifications dans les paramètres Android, puis réessayez.';

  @override
  String get pushSettingError =>
      'Activation incomplète. Vérifiez votre connexion et réessayez.';

  @override
  String get pushForegroundNotice => 'Nouvelle activité sur votre trajet.';

  @override
  String get pushOpen => 'Ouvrir';

  @override
  String get pushChatMessage =>
      'Vous avez reçu un nouveau message dans le chat du trajet.';

  @override
  String get vehiclesTitle => 'Mes véhicules';

  @override
  String get vehiclesDescription =>
      'Gérez les véhicules associés à votre compte conducteur.';

  @override
  String get vehiclesEmpty => 'Vous n’avez pas encore ajouté de véhicule.';

  @override
  String get vehiclesAdd => 'Ajouter un véhicule';

  @override
  String get vehiclesEdit => 'Modifier le véhicule';

  @override
  String get vehiclesDelete => 'Supprimer le véhicule';

  @override
  String vehiclesDeleteConfirm(String name) {
    return 'Supprimer $name de votre compte ?';
  }

  @override
  String get vehiclesCancel => 'Annuler';

  @override
  String get vehiclesType => 'Type de véhicule';

  @override
  String get vehiclesBrand => 'Marque';

  @override
  String get vehiclesModel => 'Modèle';

  @override
  String get vehiclesColor => 'Couleur (facultative)';

  @override
  String get vehiclesSeats => 'Places passagers';

  @override
  String vehiclesSeatCount(int count) {
    return '$count place(s) passager(s)';
  }

  @override
  String get vehiclesRequired => 'Ce champ est obligatoire.';

  @override
  String get vehiclesSave => 'Enregistrer le véhicule';

  @override
  String get tripVehicleHint =>
      'Choisissez votre véhicule pour que les passagers puissent le reconnaître.';

  @override
  String get tripVehicleLabel => 'Véhicule de cette offre';

  @override
  String get tripVehicleUnspecified => 'Véhicule non renseigné';

  @override
  String tripRatingLabel(String rating, int count) {
    return '$rating/5 · $count avis';
  }

  @override
  String get tripSummaryTitle => 'Bilan du trajet';

  @override
  String get tripSummaryOpen => 'Voir le bilan et évaluer';

  @override
  String get tripParticipants => 'Participants';

  @override
  String get tripDriver => 'Conducteur';

  @override
  String tripDuration(int minutes) {
    return 'Durée réelle · $minutes min';
  }

  @override
  String tripReviewTitle(String name) {
    return 'Évaluer $name';
  }

  @override
  String get tripReviewHint =>
      'Une seule évaluation définitive est autorisée par participant pour ce trajet.';

  @override
  String tripReviewStars(int score) {
    return '$score étoiles';
  }

  @override
  String tripReviewSaved(int score) {
    return 'Votre évaluation a été enregistrée · $score/5';
  }

  @override
  String get tripReviewComment => 'Commentaire (facultatif)';

  @override
  String get tripReviewSubmit => 'Envoyer mon évaluation';

  @override
  String get tripCostsTitle => 'Partage des frais';

  @override
  String get tripCostsRule =>
      'Les frais en MAD sont répartis par place occupée, conducteur compris. Une réservation de plusieurs places prend en charge ces places. Les centimes restants sont répartis en commençant par le conducteur. Le montant est définitif après confirmation.';

  @override
  String get tripCostsAmount => 'Frais totaux du trajet';

  @override
  String get tripCostsInvalid =>
      'Saisissez un montant de 0 à 99 999,99 MAD, avec deux décimales maximum.';

  @override
  String get tripCostsPublish => 'Confirmer le partage';

  @override
  String get tripCostConfirm =>
      'Publier définitivement ce montant et sa répartition entre les participants ?';

  @override
  String tripCostsTotal(String amount) {
    return 'Total du trajet · $amount MAD';
  }

  @override
  String get tripCostsWaiting =>
      'Le conducteur pourra renseigner les frais de ce trajet.';

  @override
  String get tripYourShare => 'Votre contribution';

  @override
  String get reportTitle => 'Signaler un problème';

  @override
  String get reportHint =>
      'Décris les faits concernant ce trajet ou cette personne. Ton signalement sera examiné par un administrateur.';

  @override
  String get reportCategory => 'Motif';

  @override
  String get reportHarassment => 'Harcèlement';

  @override
  String get reportNoShow => 'Absence au rendez-vous';

  @override
  String get reportUnsafeDriving => 'Conduite dangereuse';

  @override
  String get reportFakeProfile => 'Faux profil';

  @override
  String get reportPayment => 'Partage des frais';

  @override
  String get reportOther => 'Autre';

  @override
  String get reportDescription => 'Description';

  @override
  String get reportDescriptionHint => 'Explique ce qui s’est passé…';

  @override
  String get reportRequired => 'Décris le problème avant de l’envoyer.';

  @override
  String get reportTooLong =>
      'Raccourcis la description à 1 000 caractères maximum, les émojis pouvant en compter plusieurs.';

  @override
  String get reportSessionChanged =>
      'Le compte a changé. Rouvre le trajet pour envoyer un signalement avec ton compte actuel.';

  @override
  String get reportSend => 'Envoyer le signalement';

  @override
  String get reportSent => 'Signalement envoyé';

  @override
  String get reportSentHint =>
      'Tu peux suivre son traitement dans Profil → Mes signalements.';

  @override
  String get reportClose => 'Fermer';

  @override
  String get reportFailed =>
      'L’envoi n’a pas pu être confirmé. Réessaie avec une connexion active.';

  @override
  String get reportRetryHint =>
      'Les informations sont conservées pour réessayer le même envoi sans créer de doublon.';

  @override
  String reportReference(String id) {
    return 'Référence $id';
  }

  @override
  String get myReports => 'Mes signalements';

  @override
  String get myReportsHint =>
      'Les 100 derniers signalements que tu as envoyés et leur état de traitement.';

  @override
  String get myReportsEmpty => 'Tu n’as envoyé aucun signalement.';

  @override
  String get reportOpen => 'Ouvert';

  @override
  String get reportUnderReview => 'En examen';

  @override
  String get reportResolved => 'Résolu';

  @override
  String get reportDismissed => 'Classé';
}
