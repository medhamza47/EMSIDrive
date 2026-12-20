"""Rédaction détaillée du cahier des charges EMSIDrive."""
from docx import Document
from docx.shared import Inches, Pt, RGBColor
from docx.enum.text import WD_ALIGN_PARAGRAPH
from docx.oxml import OxmlElement
from docx.oxml.ns import qn
from generer_rapport import OUT, CAP, figures, fig, table, p, h


def page(d, titre):
    """Commencer les chapitres et laisser les sous-sections suivre leur contenu."""
    debuts = ('1. Contexte', '2. Besoins', '3. Cas d’utilisation', '4. Cycle de vie',
              '4. Planning', '5. Architecture générale', '6. Modèle relationnel',
              '7. Principes', '7. API des comptes', '7. API des annonces',
              '7. API du suivi', '7. API du planning', '7. API d’administration',
              '8. Captures réelles', '9. Plan de recette')
    if titre.startswith(debuts):
        d.add_heading(titre, level=1).paragraph_format.page_break_before=True
    else:
        d.add_heading(titre, level=2)


def liste(d, items):
    for item in items:
        d.add_paragraph(item, style='List Bullet')


def fiche(d, titre, acteur, condition, etapes, alternatives, resultat):
    h(d, titre)
    p(d, 'Acteur principal — ' + acteur)
    p(d, 'Conditions initiales — ' + condition)
    for i, etape in enumerate(etapes, 1):
        p(d, f'{i}. {etape}')
    p(d, 'Variantes — ' + alternatives)
    p(d, 'Résultat attendu — ' + resultat)


def capture(d, titre, texte, noms, descriptions):
    page(d, titre)
    p(d, texte)
    t=d.add_table(rows=1, cols=2)
    for cell, nom, desc in zip(t.rows[0].cells, noms, descriptions):
        q=cell.paragraphs[0]; q.alignment=WD_ALIGN_PARAGRAPH.CENTER
        q.add_run().add_picture(str(CAP/nom), width=Inches(2.25))
        cell.add_paragraph(desc[0], 'Caption')
    for desc in descriptions:
        h(d, desc[0]); p(d, desc[1])


def construire():
    figures()
    d=Document(); sec=d.sections[0]
    sec.top_margin=Inches(.8); sec.bottom_margin=Inches(.8)
    sec.left_margin=Inches(.9); sec.right_margin=Inches(.9)
    normal=d.styles['Normal']; normal.font.name='Times New Roman'; normal.font.size=Pt(12)
    normal.paragraph_format.space_after=Pt(6); normal.paragraph_format.line_spacing=1.1
    for name,size in [('Title',24),('Heading 1',16),('Heading 2',13)]:
        st=d.styles[name]; st.font.name='Times New Roman'; st.font.size=Pt(size)
        st.font.color.rgb=RGBColor.from_string('183449')
    for border in d.styles['Title'].element.xpath('./w:pPr/w:pBdr/w:bottom'): border.set(qn('w:val'),'nil')
    cap=d.styles['Caption']; cap.font.name='Times New Roman'; cap.font.size=Pt(10)
    cap.font.color.rgb=RGBColor.from_string('526879'); cap.font.bold=False; cap.font.italic=True
    footer=sec.footer.paragraphs[0]; footer.alignment=WD_ALIGN_PARAGRAPH.CENTER
    footer.add_run('EMSIDrive  •  '); fld=OxmlElement('w:fldSimple'); fld.set(qn('w:instr'),'PAGE'); footer._p.append(fld)
    title=d.add_paragraph('EMSIDrive','Title'); title.paragraph_format.space_before=Pt(85)
    d.add_heading('Cahier des charges et dossier de conception',1)
    p(d,'Application de covoiturage étudiant à Marrakech')
    p(d,'Livrable S1–S2  |  Version détaillée 2.0')
    p(d,'Ce rapport décrit les besoins, les parcours et la conception d’EMSIDrive. Il explique le fonctionnement des interfaces, les données échangées et les opérations de l’API. Les illustrations d’écran proviennent de l’application exécutée sur un émulateur Android.')
    h(d,'Organisation du rapport')
    p(d,'1. Contexte et périmètre\n2. Besoins et règles métier\n3. Acteurs et cas d’utilisation\n4. Parcours du trajet\n5. Architecture\n6. Modèle de données\n7. Interfaces API\n8. Captures réelles et lecture des écrans\n9. Recette et limites')

    page(d,'1. Contexte et périmètre')
    p(d,'EMSIDrive répond au besoin de coordination des déplacements des étudiants de l’EMSI Marrakech. Un étudiant disposant d’un véhicule peut proposer une place. Un autre étudiant peut chercher une offre ou publier une demande pour un déplacement vers son campus ou depuis celui-ci.')
    h(d,'Zone et bénéficiaires')
    p(d,'Le parcours relie le campus Targa ou le campus Centre à un point situé dans la zone de Marrakech prise en charge par l’application. Le sens du déplacement détermine si le campus est le départ ou la destination. Le point en ville est choisi sur la carte ou à partir de la position de l’appareil.')
    h(d,'Valeur attendue')
    p(d,'Le service regroupe les annonces et les échanges autour d’un trajet. Les participants peuvent vérifier les informations avant de se rencontrer, puis consulter un bilan après le déplacement. Le planning permet de tenir compte des horaires de cours dans les suggestions.')
    h(d,'Périmètre de la solution')
    p(d,'Le mobile porte les parcours étudiants. Le back-office web sert à consulter l’activité et à traiter les signalements. L’API centralise les opérations et PostgreSQL conserve les données. Les services de cartographie, de notification et de lecture des documents interviennent selon leur disponibilité locale.')

    page(d,'1. Acteurs et responsabilités')
    table(d,['Acteur','Responsabilités'],[
        ['Étudiant conducteur','Déclarer un véhicule, publier une offre, coordonner le rendez-vous, suivre le trajet et renseigner les frais.'],
        ['Étudiant passager','Chercher une offre, publier une demande, accepter un trajet disponible et consulter son déroulement.'],
        ['Administrateur','Consulter les indicateurs et les comptes, superviser les trajets et traiter les signalements.'],
        ['Services externes','Fournir les fonds de carte et les itinéraires, transmettre les notifications système ou contribuer à la lecture en ligne des horaires.']])
    h(d,'Un étudiant peut changer de rôle')
    p(d,'Les rôles conducteur et passager décrivent la participation à un trajet. Un même compte peut proposer un déplacement le matin et chercher une place le soir. L’interface distingue ces activités dans l’onglet Trajets.')
    h(d,'Interactions de l’administration')
    p(d,'L’administrateur utilise l’interface web. Les listes et les indicateurs sont alimentés par l’API. Lorsqu’un dossier est examiné, une décision et une note peuvent être enregistrées dans l’historique.')

    page(d,'2. Besoins fonctionnels')
    table(d,['Réf.','Besoin et résultat observable'],[
        ['F01','Créer un compte étudiant, confirmer l’adresse et accéder au profil.'],
        ['F02','Choisir le campus, le sens et le point en ville sur la carte.'],
        ['F03','Publier une offre ou une demande avec horaire et nombre de places.'],
        ['F04','Consulter le détail d’une annonce et accepter un trajet disponible.'],
        ['F05','Retrouver les trajets, échanger des messages et consulter les notifications.'],
        ['F06','Afficher la position partagée pendant le trajet actif.'],
        ['F07','Importer ou saisir un planning et vérifier les créneaux avant enregistrement.'],
        ['F08','Gérer les véhicules, consulter le bilan et publier un avis après le trajet.'],
        ['F09','Répartir les frais en MAD et transmettre un signalement.'],
        ['F10','Examiner les signalements et consulter l’historique des décisions.']])
    h(d,'Critères de lecture')
    p(d,'Chaque référence correspond à une capacité observable dans une interface. Les scénarios de recette en fin de rapport permettent de vérifier les résultats attendus.')

    page(d,'2. Règles métier')
    h(d,'Trajet et capacité')
    p(d,'Une annonce décrit un trajet entre un campus et un point en ville. Le conducteur indique le nombre de places proposées. Une réservation consomme une partie de cette capacité. Lorsque les places disponibles sont insuffisantes, l’acceptation doit échouer et la liste doit être actualisée.')
    h(d,'Véhicule et prix')
    p(d,'Une offre peut être associée à un véhicule du compte. Le type et la capacité doivent correspondre à l’offre. Une moto accepte une seule place passager. Une offre comporte un prix par place positif. Le véhicule déclaré peut être modifié ultérieurement, tandis que l’annonce conserve les informations utiles à son historique.')
    h(d,'Position et échanges')
    p(d,'Le partage de position concerne le trajet actif. Le conducteur peut le démarrer depuis le trajet accepté. Une position trop ancienne cesse d’être affichée. Les messages sont associés à la réservation pour retrouver le contexte de la conversation.')
    h(d,'Fin de trajet')
    p(d,'Après la fin du trajet, chaque participant peut noter son partenaire de 1 à 5. Le conducteur peut renseigner le montant total des frais. La répartition tient compte des places occupées et inclut le conducteur.')

    page(d,'2. Qualité attendue et limites')
    h(d,'Lisibilité et continuité')
    p(d,'Les actions principales doivent rester repérables sur téléphone. Les formulaires doivent présenter les champs nécessaires et expliquer les erreurs. En cas de coupure réseau, une nouvelle tentative doit préserver les informations saisies lorsque le parcours le permet.')
    h(d,'Cohérence des données')
    p(d,'Deux acceptations proches dans le temps ne doivent pas dépasser le nombre de places disponibles. Le total des contributions doit correspondre au montant saisi, jusqu’au centime. Les horaires d’un créneau doivent former un intervalle valide.')
    h(d,'Dépendances et limites')
    p(d,'Les tracés et durées dépendent du service de routage. La lecture locale des documents dépend des capacités du téléphone Android. La lecture en ligne nécessite un fournisseur configuré. Les notifications système dépendent de la configuration de livraison. Les objectifs chiffrés de performance restent à définir avec l’équipe.')

    page(d,'3. Cas d’utilisation')
    p(d,'Le diagramme associe les acteurs aux fonctions qu’ils utilisent. Les fonctions de publication et de recherche couvrent les offres et les demandes. Les échanges et les évaluations interviennent dans le contexte d’un trajet.')
    fig(d,'01_cas_utilisation','Figure 1 — Principaux cas d’utilisation')
    h(d,'Lecture du diagramme')
    p(d,'Le bloc Étudiant regroupe les usages mobiles. Les deux rôles se distinguent au moment de publier ou d’accepter une annonce. L’administrateur consulte les trajets et examine les dossiers depuis le back-office.')

    page(d,'3. Fiche UC01 — Accepter une offre')
    fiche(d,'Parcours du passager','Étudiant passager','Le compte est connecté et une offre future dispose de places.',[
        'Ouvrir Trajets et consulter les offres disponibles.',
        'Ouvrir une annonce pour vérifier l’horaire, le campus, le point de rendez-vous et le prix.',
        'Choisir l’action d’acceptation. L’API enregistre la réservation si elle est possible.',
        'Retrouver le trajet dans Mes trajets et consulter les informations de rendez-vous.'
    ],'Si l’offre a changé ou si les places ont été prises, l’acceptation échoue. Le passager revient à la liste actualisée.',
    'Une réservation est associée à l’offre et une notification est créée pour le conducteur.')

    page(d,'3. Fiche UC02 — Publier une annonce')
    fiche(d,'Parcours de publication','Étudiant conducteur ou passager','Le compte est connecté et le déplacement respecte la zone couverte.',[
        'Choisir Proposer un trajet ou le parcours de demande.',
        'Sélectionner Vers l’EMSI ou Depuis l’EMSI, puis Targa ou Centre.',
        'Placer le point de rendez-vous sur la carte et consulter l’aperçu routier si nécessaire.',
        'Renseigner l’heure, les places et les informations du véhicule. Pour une offre, indiquer le prix par place.',
        'Confirmer la publication et retrouver l’annonce dans la liste correspondante.'
    ],'Un point hors zone, une capacité invalide ou un prix manquant empêche la publication. Les champs concernés doivent être corrigés.',
    'L’annonce est enregistrée avec son type et son état.')

    page(d,'3. Fiche UC03 — Suivre le trajet')
    fiche(d,'Parcours de suivi','Conducteur et passager','Une réservation a été confirmée.',[
        'Ouvrir le trajet depuis Mes trajets et consulter les informations de rendez-vous.',
        'Le conducteur active le partage de position lorsqu’il est prêt.',
        'Le passager consulte la carte et l’état du déplacement. Les participants peuvent échanger des messages.',
        'Le conducteur fait évoluer le trajet jusqu’à sa fin.'
    ],'Si la position devient ancienne ou si le partage s’arrête, la carte ne doit plus présenter une position comme actuelle.',
    'Le trajet terminé devient accessible dans l’historique avec son bilan.')

    page(d,'3. Fiches UC04 et UC05')
    h(d,'UC04 — Importer un planning')
    p(d,'L’étudiant choisit un document et le mode de lecture disponible. Les créneaux proposés sont affichés pour vérification. L’étudiant corrige les jours ou les horaires avant d’enregistrer le planning. Un import en ligne interrompu peut être retrouvé depuis le suivi des imports.')
    p(d,'Le planning enregistré sert de base aux suggestions. Si le document est illisible ou si le fournisseur ne répond pas, l’étudiant peut réessayer ou saisir les créneaux manuellement.')
    h(d,'UC05 — Examiner un signalement')
    p(d,'Un étudiant transmet un motif et une description depuis une annonce ou un trajet. L’administrateur ouvre le dossier dans le back-office, consulte le contexte et enregistre une décision accompagnée d’une note.')
    p(d,'Le dossier peut être mis en examen, résolu ou classé selon son état. Si une autre décision a été enregistrée entre-temps, le dossier doit être rechargé avant une nouvelle action. La décision apparaît dans l’historique.')

    page(d,'4. Cycle de vie du trajet')
    fig(d,'04_cycle_trajet','Figure 2 — Déroulement nominal simplifié')
    p(d,'La publication crée une annonce. Son acceptation donne lieu à une réservation visible par les participants. Le conducteur peut ensuite partager sa position et faire progresser le trajet de confirmé à en route, puis au rendez-vous et en cours.')
    h(d,'Clôture et frais')
    p(d,'À la fin, le bilan rassemble les participants et la durée disponible. Le conducteur confirme un total en MAD. Par exemple, un total de 10,01 MAD pour deux places occupées se répartit en 5,01 MAD et 5,00 MAD. La somme reste égale au total. Les participants organisent le règlement entre eux.')
    h(d,'Annulation et historique')
    p(d,'Une annonce ou un trajet peut être annulé selon son état. Les anciennes réservations restent consultables dans l’historique. Une annonce déjà engagée ne doit pas être modifiée comme une annonce encore libre.')

    page(d,'4. Planning et suggestions de déplacement')
    h(d,'Constitution du planning')
    p(d,'L’étudiant peut saisir son planning ou importer une image ou un PDF. Sur Android, la lecture locale extrait les créneaux sur l’appareil. En ligne, l’import peut être traité en arrière-plan. Dans les deux cas, l’étudiant vérifie les horaires proposés avant de les enregistrer.')
    h(d,'Préparation des suggestions')
    p(d,'Les créneaux indiquent les jours et les heures de cours. Les préférences précisent le campus, un point en ville, un rayon de recherche et une marge de déplacement. Ces éléments aident à rapprocher les horaires des annonces disponibles.')
    h(d,'Limites de lecture')
    p(d,'Un document flou, une cellule fusionnée ou une mise en page inhabituelle peut demander une correction manuelle. Une suggestion dépend également des annonces disponibles au moment de la recherche.')

    page(d,'5. Architecture générale')
    fig(d,'02_architecture','Figure 3 — Composants et échanges principaux')
    p(d,'L’architecture comprend deux interfaces clientes et une API commune. Flutter présente les écrans étudiants. Angular affiche les vues administratives. L’API Spring Boot reçoit les requêtes, applique les règles métier et consulte PostgreSQL.')
    h(d,'Répartition des responsabilités')
    p(d,'Le client collecte les choix et affiche les résultats. Le serveur décide si une opération est valide au regard de l’état enregistré. PostgreSQL conserve les comptes, annonces, réservations et autres données liées. Flyway applique les migrations du schéma dans un ordre versionné.')

    page(d,'5. Échanges entre composants')
    h(d,'Exemple de publication')
    p(d,'Le mobile rassemble le sens, le campus, le point en ville et l’horaire. Il envoie ces informations à l’API. Le serveur vérifie les valeurs, détermine les deux extrémités du trajet et enregistre l’annonce. L’identifiant renvoyé permet au client d’ouvrir son détail.')
    h(d,'Cartographie et itinéraire')
    p(d,'Le mobile affiche la carte et le repère choisi. Un service de routage fournit le tracé, la distance et une durée estimée. En cas d’indisponibilité du service, l’aperçu routier peut rester absent jusqu’à une nouvelle tentative.')
    h(d,'Lecture des documents et notifications')
    p(d,'La lecture locale du planning s’effectue sur Android avec le moteur embarqué. Le mode en ligne transmet le document à un fournisseur configuré et suit une tâche d’import. Les créneaux obtenus sont soumis à la vérification de l’étudiant. Les notifications dans l’application sont conservées par l’API. La livraison système utilise Firebase lorsque ce service est configuré.')

    page(d,'6. Modèle relationnel')
    fig(d,'03_modele_donnees','Figure 4 — Relations principales du covoiturage')
    p(d,'Une ligne reliant deux ensembles représente une relation entre leurs données. Le symbole 1 → N indique qu’un élément peut être associé à plusieurs éléments de l’autre ensemble. La figure présente les relations principales et omet certaines références secondaires.')
    h(d,'Exemple de relation')
    p(d,'Une offre appartient à un conducteur. Plusieurs réservations peuvent concerner cette offre, chacune associée à un passager. Les messages sont rattachés à une réservation. Le partage des frais est lié à l’offre et contient les contributions individuelles.')

    page(d,'6. Données du covoiturage')
    table(d,['Ensemble','Champs et rôle'],[
        ['users','Identifiant, nom, adresse électronique, téléphone, filière et préférences. Le compte sert de référence aux autres données.'],
        ['vehicles','Propriétaire, marque, modèle, couleur, type et nombre de places. Le véhicule peut être sélectionné lors de la publication.'],
        ['ride_offers','Conducteur, origine, destination, coordonnées, départ, places, prix et état. Décrit une offre.'],
        ['ride_requests','Passager, origine, destination, départ, places souhaitées et état. Décrit une demande.'],
        ['bookings','Référence de l’offre et du passager, nombre de places, état et suivi du trajet. Relie les participants.'],
        ['ride_messages','Réservation, auteur, contenu et date. Conserve les échanges du trajet.']])
    h(d,'Identifiants et dates')
    p(d,'Les identifiants relient les enregistrements entre eux. Les dates de départ et les changements d’état permettent de distinguer les trajets à venir des trajets terminés.')

    page(d,'6. Planning et données complémentaires')
    fig(d,'05_donnees_planning','Figure 5 — Relations principales du planning')
    table(d,['Ensemble','Champs et rôle'],[
        ['schedules / schedule_slots','Un planning appartient à un étudiant. Les créneaux indiquent le jour, les heures et éventuellement le campus.'],
        ['schedule_import_jobs','Compte, état de traitement et résultat de l’import en ligne. Le résultat doit être vérifié avant enregistrement.'],
        ['fuel_splits / fuel_shares','Total en MAD et contributions par participant. Les montants sont répartis selon les places occupées.'],
        ['ratings','Auteur, destinataire, note de 1 à 5 et commentaire facultatif après le trajet.'],
        ['notifications','Destinataire, type, titre, contenu, référence et date de lecture.'],
        ['reports / admin_actions','Signalement, contexte, état et note de décision. Les actions administratives sont historisées.']])

    page(d,'6. Cohérence et historique')
    h(d,'Réservations et états')
    p(d,'La réservation relie une offre à un passager et mémorise le nombre de places. L’état du trajet évolue au fil des actions du conducteur. Les réservations annulées sont conservées pour expliquer l’historique du déplacement.')
    h(d,'Planning et suggestions')
    p(d,'Un planning hebdomadaire contient des créneaux avec un jour et des heures de début et de fin. Les dates de validité indiquent la période concernée. Les préférences de déplacement décrivent notamment le campus, le point de départ et la marge souhaitée.')
    h(d,'Frais et évaluations')
    p(d,'Les contributions sont stockées en montants décimaux. Lorsque la division laisse un centime, celui-ci est attribué selon un ordre stable. Une évaluation associe son auteur et son destinataire à un trajet terminé.')

    page(d,'7. Principes de l’API')
    p(d,'Les chemins métier présentés dans les pages suivantes sont relatifs à /api/v1. La méthode HTTP précise l’opération. Les paramètres entre accolades sont remplacés par un identifiant ou une valeur de type. Les données de création et de modification sont envoyées dans le corps de la requête.')
    table(d,['Méthode','Usage dans EMSIDrive'],[
        ['GET','Consulter une liste, une fiche ou un état.'],['POST','Créer une ressource ou déclencher une action.'],
        ['PUT','Mettre à jour une ressource ou enregistrer une décision.'],['DELETE','Supprimer une ressource ou arrêter un partage.']])
    h(d,'Exemple de publication')
    p(d,'POST /marketplace/listings reçoit notamment kind, campus, toCampus, point, departure, seats et vehicle. Une offre comporte aussi pricePerSeat. Le point contient une latitude et une longitude. Le serveur renvoie l’identifiant de l’annonce créée.')
    h(d,'Paramètres de recherche')
    p(d,'GET /marketplace/listings attend le type REQUEST ou OFFER dans le paramètre kind. Le paramètre mine permet de demander les annonces de l’étudiant courant. GET /marketplace/trips accepte history pour consulter l’historique.')

    page(d,'7. Exemple de requête métier')
    p(d,'Cet exemple illustre le corps JSON d’une offre. Les coordonnées et la date sont des valeurs de démonstration à adapter au trajet réel.')
    q=d.add_paragraph(); r=q.add_run('''POST /api/v1/marketplace/listings
{
  "kind": "OFFER",
  "campus": "CENTRE",
  "toCampus": true,
  "point": {"latitude": 31.6400, "longitude": -8.0300},
  "departure": "2027-02-10T08:00:00+01:00",
  "seats": 2,
  "vehicle": "CAR",
  "pricePerSeat": 10.00
}'''); r.font.name='Consolas'; r.font.size=Pt(10)
    h(d,'Interprétation')
    p(d,'Le sens toCampus indique un départ depuis le point en ville vers le campus Centre. Deux places sont proposées à 10 MAD chacune. L’API renvoie un objet contenant l’identifiant de l’annonce créée.')
    p(d,'Si le point se trouve hors de la zone couverte, si le prix est invalide ou si la capacité ne correspond pas au véhicule, la publication est refusée. Le client doit permettre de corriger la saisie.')

    page(d,'7. API des comptes et véhicules')
    table(d,['Méthode et chemin','Usage'],[
        ['POST /auth/register/code','Demander le code de confirmation de l’adresse.'],['POST /auth/register','Créer le compte avec le code reçu.'],
        ['POST /auth/login','Ouvrir une session.'],['POST /auth/refresh','Renouveler une session.'],['POST /auth/logout','Fermer la session.'],
        ['POST /auth/password/forgot','Demander la récupération du compte.'],['POST /auth/password/reset','Enregistrer un nouveau mot de passe.'],
        ['POST /auth/biometric/login\nPOST /auth/biometric/revoke','Utiliser ou retirer la connexion biométrique.'],
        ['POST /me/biometric-devices','Associer un appareil à la connexion biométrique.'],
        ['GET, PUT /me','Consulter ou modifier le profil.'],['GET, POST /me/vehicles','Lister ou ajouter les véhicules.'],
        ['PUT, DELETE /me/vehicles/{id}','Modifier ou supprimer un véhicule.'],['PUT, DELETE /me/push-devices','Gérer un appareil de notification.']])
    p(d,'Les opérations sur les véhicules alimentent la sélection proposée lors de la publication d’une offre. Les informations d’un véhicule déjà utilisé restent disponibles dans l’historique de l’annonce.')

    page(d,'7. API des annonces et trajets')
    table(d,['Méthode et chemin','Usage'],[
        ['GET, POST /marketplace/listings','Lister ou publier les annonces.'],['GET /marketplace/listings/{kind}/{id}','Consulter une annonce.'],
        ['PUT /marketplace/listings/{kind}/{id}','Modifier une annonce encore modifiable.'],['POST /marketplace/listings/{kind}/{id}/accept','Accepter une annonce disponible.'],
        ['POST /marketplace/listings/{kind}/{id}/cancel','Annuler une annonce.'],['GET /marketplace/trips','Lister les trajets du compte.'],
        ['GET /marketplace/trips/{id}','Consulter un trajet.'],['POST /marketplace/trips/{id}/actions/{action}','Exécuter une action de trajet.'],
        ['PUT /marketplace/trips/{id}/state','Faire évoluer l’état du trajet.']])
    p(d,'Le paramètre kind distingue une offre et une demande. L’identifiant désigne l’annonce concernée. Après acceptation, l’identifiant de réservation sert aux opérations du trajet.')

    page(d,'7. API du suivi et du bilan')
    table(d,['Méthode et chemin','Usage'],[
        ['PUT /marketplace/trips/{id}/location','Transmettre la position du conducteur.'],['DELETE /marketplace/trips/{id}/location','Arrêter le partage.'],
        ['GET, POST /marketplace/trips/{id}/messages','Lire ou envoyer un message.'],['GET /marketplace/trips/{id}/summary','Consulter le bilan.'],
        ['PUT /marketplace/trips/{id}/review','Publier une note et un commentaire facultatif.'],['PUT /marketplace/trips/{id}/costs','Enregistrer le total des frais.'],
        ['GET /marketplace/notifications','Consulter les notifications.'],['PUT /marketplace/notifications/{id}/read','Marquer une notification comme lue.']])
    p(d,'Un message contient un champ body. Une évaluation comporte score et éventuellement comment. La répartition des frais reçoit un montant total en MAD avec deux décimales au maximum.')

    page(d,'7. API du planning et de la modération')
    table(d,['Méthode et chemin','Usage'],[
        ['GET, PUT, DELETE /schedules/current','Consulter, enregistrer ou retirer le planning courant.'],['POST /schedules/analyze','Analyser un document de planning.'],
        ['POST /schedules/imports','Démarrer un import en ligne.'],['GET /schedules/imports/latest','Consulter le dernier import.'],
        ['GET, DELETE /schedules/imports/{id}','Suivre ou supprimer un import.'],['GET, PUT /schedules/travel-preferences','Consulter ou modifier les préférences.'],
        ['GET /schedules/suggestions\nGET /schedules/matches','Consulter les suggestions et correspondances.'],['PUT /reports/{submissionId}\nGET /reports','Envoyer ou suivre ses signalements.']])
    p(d,'L’import en ligne peut se poursuivre en arrière-plan. Le client consulte son état, puis présente les créneaux à vérifier. Le planning validé est utilisé pour les suggestions de déplacement.')

    page(d,'7. API d’administration')
    table(d,['Méthode et chemin','Usage'],[
        ['GET /admin/dashboard','Consulter les indicateurs de l’activité.'],['GET /admin/users','Rechercher et lister les comptes.'],
        ['GET /admin/users/{id}','Consulter une fiche de compte.'],['PUT /admin/users/{id}/access','Modifier l’accès d’un compte avec un motif.'],
        ['GET /admin/rides','Consulter les trajets avec leurs filtres.'],['GET /admin/reports','Lister les signalements.'],
        ['PUT /admin/reports/{id}','Enregistrer une décision sur un dossier.'],['GET /admin/audit','Consulter l’historique des actions.']])
    p(d,'Le back-office utilise ces opérations pour alimenter ses vues. Les listes sont paginées. Les décisions sont associées à un dossier et apparaissent dans l’historique administratif.')
    p(d,'GET /health est disponible hors du préfixe métier pour consulter l’état de l’API. POST /schedules/demo-rides correspond à un usage local de démonstration selon le profil de lancement.')

    capture(d,'8. Captures réelles — Accueil et trajets',
        'Les captures suivantes proviennent de l’application Flutter exécutée sur le Pixel 8 émulé, connecté à l’API locale. Elles montrent le compte de démonstration et les états réellement affichés.',
        ['01_Accueil_emulateur.png','02_Trajets_emulateur.png'],[
        ('Accueil','L’accueil propose deux entrées, conducteur et passager. Les actions permettent de commencer une publication ou une recherche.'),
        ('Trajets','La liste distingue les trajets proposés, les demandes et les trajets personnels. Dans cette capture, aucune offre n’est disponible.')])
    capture(d,'8. Captures réelles — Planning et profil',
        'Le planning et le profil sont accessibles depuis la navigation principale. Ces vues regroupent les informations utiles à la préparation des déplacements.',
        ['03_Planning_emulateur.png','04_Profil_emulateur.png'],[
        ('Planning','Les créneaux sont regroupés par jour avec une heure d’arrivée et de départ. L’étudiant peut modifier son emploi du temps.'),
        ('Profil','Le profil affiche les informations du compte et les préférences de trajet. Les données peuvent être complétées depuis le formulaire de modification.')])
    capture(d,'8. Captures réelles — Choix du point',
        'Le formulaire commence par le sens et le campus. Le point en ville est ensuite choisi sur la carte de Marrakech.',
        ['05_Choix_trajet_emulateur.png','06_Carte_emulateur.png'],[
        ('Choix du trajet','Le formulaire propose les deux sens et les campus Targa et Centre. Le bouton Suivant devient disponible après le choix du point nécessaire.'),
        ('Carte','La carte permet de placer un repère ou d’utiliser la position de l’appareil. Le campus est indiqué comme référence.')])
    capture(d,'8. Captures réelles — Aperçu routier',
        'Après sélection du point, l’étudiant peut demander un aperçu. Le tracé aide à vérifier le trajet avant de confirmer le rendez-vous.',
        ['07_Point_selectionne_emulateur.png','08_Apercu_itineraire_emulateur.png'],[
        ('Point sélectionné','Le repère peut être déplacé en touchant un autre endroit. La confirmation transmet le point retenu au parcours de publication.'),
        ('Aperçu routier','Le tracé et l’estimation sont affichés après calcul. Dans cette séance, la carte indique environ 2,6 km et 5 minutes.')])

    page(d,'9. Plan de recette')
    table(d,['Scénario','Résultat attendu'],[
        ['Publication','Une annonce valide apparaît dans la liste correspondante.'],['Acceptation','Le trajet apparaît pour les participants et une notification est créée.'],
        ['Capacité','Une réservation dépassant les places disponibles est refusée.'],['Suivi','La position partagée et l’état du trajet sont visibles pour le participant.'],
        ['Planning','Les créneaux importés peuvent être vérifiés avant enregistrement.'],['Fin de trajet','Le bilan permet de publier un avis et de répartir les frais.'],
        ['Modération','Une décision sur un signalement apparaît dans l’historique administratif.']])
    h(d,'Portée des vérifications')
    p(d,'La séance de capture a confirmé le démarrage du mobile, l’accès aux vues présentées et l’affichage d’un aperçu routier. Les autres lignes décrivent des scénarios de recette à vérifier avec les comptes et appareils nécessaires. Les essais complets sur deux téléphones physiques restent à réaliser.')
    h(d,'Sources du dossier')
    p(d,'Le rapport s’appuie sur README.md, CONTEXT.md, les écrans de mobile/lib, l’interface admin-web, les contrôleurs de backend/src/main/java et les migrations de backend/src/main/resources/db/migration. Les captures sont conservées dans docs/conception/captures.')
    d.save(OUT/'EMSIDrive_Cahier_des_charges_Conception.docx')
