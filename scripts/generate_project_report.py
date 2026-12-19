from pathlib import Path
from docx import Document
from docx.shared import Inches, Pt, RGBColor
from docx.enum.text import WD_ALIGN_PARAGRAPH
from docx.enum.table import WD_TABLE_ALIGNMENT, WD_CELL_VERTICAL_ALIGNMENT
from docx.oxml import OxmlElement
from docx.oxml.ns import qn

ROOT = Path(__file__).resolve().parents[1]
OUT = ROOT / "docs" / "Rapport_projet_EMSIDrive.docx"
OUT.parent.mkdir(exist_ok=True)
doc = Document()
sec = doc.sections[0]
sec.top_margin = Inches(.55); sec.bottom_margin = Inches(.55)
sec.left_margin = Inches(.65); sec.right_margin = Inches(.65)
for n in ["Normal", "Title", "Heading 1", "Heading 2", "Heading 3"]:
    doc.styles[n].font.name = "Times New Roman"
    doc.styles[n]._element.rPr.rFonts.set(qn("w:eastAsia"), "Times New Roman")
doc.styles["Normal"].font.size = Pt(10)
doc.styles["Normal"].paragraph_format.space_after = Pt(6)
doc.styles["Normal"].paragraph_format.line_spacing = 1.08
for n, size, color in [("Title", 24, "005B3A"), ("Heading 1", 17, "005B3A"), ("Heading 2", 13, "1C6B4A"), ("Heading 3", 11, "333333")]:
    doc.styles[n].font.size = Pt(size); doc.styles[n].font.bold = True
    doc.styles[n].font.color.rgb = RGBColor.from_string(color)

def shade(cell, fill):
    tcPr = cell._tc.get_or_add_tcPr()
    shd = OxmlElement("w:shd"); shd.set(qn("w:fill"), fill); tcPr.append(shd)

def para(text="", style=None, align=None):
    p = doc.add_paragraph(style=style)
    if text: p.add_run(text)
    if align: p.alignment = align
    return p

def h(text, level=1):
    doc.add_heading(text, level=level)

def bullet(text, level=0):
    para(text, "List Bullet" if level == 0 else "List Bullet 2")

def numbered(text):
    para(text, "List Number")

def page():
    doc.add_page_break()

def table(headers, rows):
    t = doc.add_table(rows=1, cols=len(headers)); t.style = "Table Grid"
    t.alignment = WD_TABLE_ALIGNMENT.CENTER
    for i, text in enumerate(headers):
        c = t.rows[0].cells[i]; c.text = text; shade(c, "126B4B")
        c.paragraphs[0].runs[0].font.color.rgb = RGBColor(255, 255, 255)
        c.paragraphs[0].runs[0].font.bold = True
    for r, row in enumerate(rows):
        cells = t.add_row().cells
        for i, text in enumerate(row):
            cells[i].text = str(text)
            cells[i].vertical_alignment = WD_CELL_VERTICAL_ALIGNMENT.CENTER
            for run in cells[i].paragraphs[0].runs:
                run.font.name = "Times New Roman"; run.font.size = Pt(9)
            if r % 2: shade(cells[i], "EEF6F1")
    para()
    return t

def picture(name, width=5.6):
    path = ROOT / "presentation" / "screenshots" / name
    if path.exists():
        p = doc.add_paragraph(); p.alignment = WD_ALIGN_PARAGRAPH.CENTER
        p.add_run().add_picture(str(path), width=Inches(width))
        c = para("Figure. " + name.replace("_", " ").replace(".png", ""), align=WD_ALIGN_PARAGRAPH.CENTER)
        c.runs[0].italic = True; c.runs[0].font.size = Pt(9)

def footer_number(section):
    p = section.footer.paragraphs[0]; p.alignment = WD_ALIGN_PARAGRAPH.CENTER
    r = p.add_run("Page ")
    for typ, text in [("begin", None), (None, " PAGE "), ("end", None)]:
        if typ:
            e = OxmlElement("w:fldChar"); e.set(qn("w:fldCharType"), typ)
        else:
            e = OxmlElement("w:instrText"); e.set(qn("xml:space"), "preserve"); e.text = text
        r._r.append(e)
footer_number(sec)

para("EMSIDrive", "Title", WD_ALIGN_PARAGRAPH.CENTER)
para("Rapport de projet", "Heading 1", WD_ALIGN_PARAGRAPH.CENTER)
para("Plateforme de covoiturage pour les étudiants de l’EMSI Marrakech", align=WD_ALIGN_PARAGRAPH.CENTER)
para("Version synchronisée avec GitHub, branche develop, commit 51cdfc8\n23 novembre 2026", align=WD_ALIGN_PARAGRAPH.CENTER)
para("Cahier des charges, conception, réalisation, validation et plan de livraison", align=WD_ALIGN_PARAGRAPH.CENTER)
picture("02_accueil.png", 4.8); page()

h("Résumé exécutif")
para("EMSIDrive est une application de covoiturage réservée aux étudiants de l’EMSI Marrakech. Elle relie un étudiant qui demande un trajet à un autre qui propose une place, tout en conservant le contexte réel du déplacement vers l’EMSI Marrakech Targa ou l’EMSI Marrakech Centre. Le système couvre la connexion, la publication, la sélection d’un point dans Marrakech, l’itinéraire, l’acceptation, la notification, le chat, le suivi GPS, le bilan et l’évaluation.")
para("La version étudiée est la branche develop après synchronisation avec GitHub. Le mobile est développé en Flutter, l’API en Spring Boot 3.5 avec Java 17 et PostgreSQL 16, et le back-office en Angular 21. L’avancement fonctionnel est estimé à 87 %. Les validations rapportées dans le dépôt sont 269 tests Flutter réussis, 11 tests Angular réussis et 175 tests backend réussis sur 177. Deux tests backend dépendent du fuseau horaire du JDK.")
table(["Indicateur", "État"], [["Branche", "develop, commit 51cdfc8"], ["Avancement", "87 % estimés"], ["Mobile", "269 tests réussis, analyse propre"], ["Backend", "175 sur 177, deux écarts documentés"], ["Administration", "11 tests réussis"], ["Livraison", "Code, APK reproductible, Docker, documentation et présentation présents"]]); page()

h("Sommaire")
for x in ["1. Contexte et problématique", "2. Cahier des charges et acteurs", "3. Analyse fonctionnelle", "4. Conception et architecture", "5. Données et API", "6. Application mobile", "7. Administration et sécurité", "8. Planning et IA", "9. Tests et validation", "10. Difficultés et choix", "11. Résultats et limites", "12. Installation et démonstration", "13. Tâches et perspectives", "14. Conformité aux livrables", "Conclusion et sources"]: para(x)

h("1. Contexte et problématique")
para("Les étudiants de l’EMSI Marrakech se déplacent entre leur domicile, les quartiers de Marrakech et les campus de Targa ou du Centre. Les demandes échangées dans des groupes informels rendent difficile la recherche d’un trajet compatible avec l’horaire, la confiance entre participants, le suivi de l’arrivée et la répartition des frais.")
para("EMSIDrive centralise ces opérations. Le point de départ ou d’arrivée est choisi sur une carte limitée à Marrakech. Le campus est contrôlé par l’application. Les annonces publiques utilisent une position approximative et les coordonnées exactes sont réservées aux participants après acceptation.")
h("Objectifs", 2)
for x in ["Publier une demande ou une offre de covoiturage.", "Relier les trajets à EMSI Targa et EMSI Centre.", "Afficher l’itinéraire avant acceptation.", "Sécuriser les échanges par authentification, notifications et chat.", "Fournir une administration pour la modération."]: bullet(x)
h("Périmètre", 2)
table(["Inclus", "Hors périmètre immédiat"], [["Marrakech et deux campus EMSI", "Déploiement public multi-région"], ["Android et back-office web", "Application iOS complète"], ["GPS, chat, notifications, frais et évaluations", "Paiement en ligne"], ["Covoiturage entre étudiants EMSI", "Navigation guidée native"]])

h("2. Cahier des charges et acteurs")
para("Le cahier des charges a été traduit en fonctions testables et en responsabilités distinctes.")
table(["Acteur", "Responsabilités", "Accès"], [["Étudiant demandeur", "Publier, consulter, accepter, discuter et évaluer", "Profil et trajets autorisés"], ["Étudiant conducteur", "Publier, gérer les places, partager GPS et clôturer", "Véhicule, passagers et position"], ["Participant accepté", "Itinéraire exact, chat et suivi", "Données exactes du trajet"], ["Administrateur", "Modérer, suspendre et auditer", "Données utiles à la modération"]])
h("Exigences principales", 2)
for x in ["Inscription avec domaine étudiant et code reçu par e-mail.", "Mot de passe, restauration de session et biométrie après liaison.", "Séparation explicite DEMANDE et OFFRE.", "Campus limité à Targa ou Centre et autre extrémité située dans Marrakech.", "Carte et itinéraire visibles avant acceptation.", "Acceptation atomique avec réservation et notification.", "Chat privé associé au trajet.", "Position contrôlée et masquée si trop ancienne.", "Bilan, note et frais à la fin.", "Historique des décisions d’administration."]: bullet(x)
page()

h("3. Analyse fonctionnelle")
para("Le parcours central commence par l’identification et se termine par un trajet évalué. Les écrans séparent les demandes, les offres et les trajets acceptés.")
h("Parcours demandeur", 2)
for x in ["Ouvrir Trajets puis Demandes.", "Créer une demande avec campus, point Marrakech, date et horaire.", "Consulter une offre compatible.", "Vérifier la carte et l’itinéraire.", "Accepter une place.", "Recevoir la notification et retrouver Mes trajets.", "Échanger et suivre le conducteur.", "Consulter le bilan et évaluer."]: numbered(x)
h("Parcours conducteur", 2)
for x in ["Ouvrir Trajets puis Offres.", "Choisir le mode conducteur et un véhicule.", "Définir campus, point, horaire et places.", "Publier.", "Recevoir la réservation.", "Partager la position et discuter.", "Terminer le trajet.", "Confirmer les frais."]: numbered(x)
h("Carte de Marrakech", 2)
para("Le fichier mobile/assets/maps/marrakech.geojson valide les points. La carte affiche le campus, le point choisi, le tracé, la distance et la durée. Les coordonnées publiques sont arrondies afin de protéger le domicile.")
picture("03_demande_trajet.png", 5.3); page()

h("4. Conception et architecture")
para("Le dépôt est un monorepo. Le mobile, l’API et l’administration évoluent ensemble tout en gardant des responsabilités distinctes.")
table(["Composant", "Technologie", "Responsabilité"], [["Mobile", "Flutter et Dart", "Interface, carte, GPS, notifications et session"], ["API", "Spring Boot 3.5 et Java 17", "Authentification, règles métier et OpenAPI"], ["Base", "PostgreSQL 16 et Flyway", "Persistance transactionnelle et migrations"], ["Administration", "Angular 21 et TypeScript", "Tableau de bord et modération"], ["Notifications", "Firebase Cloud Messaging", "Livraison Android"], ["Routage", "OSRM", "Distance, durée et tracé"]])
h("Découpage interne", 2)
for x in ["Le backend est organisé par domaines auth, ride, booking, tracking, fuel, rating, schedule, matching, notification, admin et vehicle.", "Le mobile sépare écrans, repositories, providers et widgets réutilisables.", "Angular utilise des composants standalone et des routes chargées à la demande.", "Les migrations Flyway V1 à V32 sont versionnées."]: bullet(x)
para("Lors d’une acceptation, l’API vérifie les comptes actifs, verrouille les enregistrements, réserve la place et crée la notification dans une transaction.")
picture("06_suivi_gps_direct.png", 5.3)

h("5. Modèle de données et API")
para("Le modèle relationnel sépare utilisateurs, annonces, réservations, trajets, messages et suivi. Les migrations permettent d’installer une base vide ou de mettre à jour une base existante.")
table(["Domaine", "Tables ou concepts", "Règle"], [["Identité", "users, refresh_tokens, biometric_devices", "Sessions révocables"], ["Vérification", "email_verification_codes, password_reset_codes", "Codes expirants et limités"], ["Trajets", "ride_requests, ride_offers, bookings, trips", "Cycle de vie contrôlé"], ["Communication", "trip_messages, notifications", "Accès réservé aux participants"], ["GPS", "driver_locations, tracking_push_events", "Position trop ancienne masquée"], ["Qualité", "ratings, fuel_splits, reports, admin_actions", "Idempotence et audit"], ["Planning", "schedules, schedule_slots, schedule_import_jobs", "Import isolé par compte"]])
table(["Route", "Usage"], [["POST /api/v1/auth/register/code", "Demander un code"], ["POST /api/v1/auth/login", "Obtenir les jetons"], ["GET, POST /api/v1/marketplace/listings", "Lister ou publier"], ["POST /api/v1/marketplace/listings/{kind}/{id}/accept", "Accepter"], ["GET, POST /api/v1/marketplace/trips/{id}/messages", "Chat"], ["PUT, DELETE /api/v1/marketplace/trips/{id}/location", "Position"], ["POST /api/v1/schedules/imports", "Import planning"], ["GET /v3/api-docs", "Contrat OpenAPI"]])
para("Swagger UI est exposé par Springdoc. Les routes protégées utilisent Bearer et contrôlent la propriété de chaque ressource.")

h("6. Application mobile")
para("L’application reprend les maquettes de EMSIDrive_maquettes_mobile.html et les relie aux données réelles. La navigation expose Accueil, Trajets, Planning et Profil. La déconnexion révoque la session et ramène à la connexion.")
table(["Écran", "Fonction"], [["Connexion et inscription", "Adresse EMSI, code e-mail et récupération"], ["Accueil", "Nom, prochains trajets et actions rapides"], ["Trajets", "Demandes, Offres et Mes trajets"], ["Création", "Mode, campus, point, horaire, places et véhicule"], ["Détail", "Fiche, carte, itinéraire et acceptation"], ["Chat", "Messages privés et compteur non lu"], ["Suivi", "Carte, ETA et états guidés"], ["Planning", "Import image/PDF et vérification"], ["Profil", "Données, véhicules, notifications et signalements"]])

h("7. Administration, sécurité et notifications")
h("Sécurité", 2)
para("L’API utilise des jetons courts et des jetons de renouvellement persistés sous forme de hachage. Les comptes désactivés perdent leurs sessions. Les contrôles d’appartenance sont réalisés dans les services.")
for x in ["Les inscriptions sont limitées aux domaines étudiants.", "Les codes sont temporaires et protégés.", "Une réinitialisation ferme les sessions et liens biométriques.", "Les positions exactes sont réservées aux participants.", "Les signalements sont dédupliqués et audités."]: bullet(x)
h("Administration Angular", 2)
para("Le back-office consulte les indicateurs, les comptes, les trajets, les signalements et l’historique. Une suspension révoque sessions, appareils push et liens biométriques.")
picture("14_admin_backoffice.png", 4.8)
h("Notifications", 2)
para("Firebase Cloud Messaging est relié à une file transactionnelle. Les événements d’acceptation, de suivi et de message sont envoyés aux appareils inscrits. Les fichiers de service restent locaux.")
page()

h("8. Planning, OCR et intelligence en ligne")
para("Le module Planning propose une lecture locale sur Android et une analyse en ligne en arrière-plan. Le mode local embarque PP-OCRv6 Small et accepte images et PDF de une à trois pages.")
for x in ["Choisir une image ou un PDF.", "Préparer les pages et cellules.", "Produire un brouillon.", "Afficher les créneaux et incertitudes.", "Vérifier puis confirmer.", "Utiliser les préférences pour les suggestions."]: numbered(x)
para("Le mode en ligne utilise un fournisseur compatible vision. La clé reste dans backend/.env.local, ignoré par Git. Un appel texte du modèle configuré a été validé localement. La vision réelle reste dépendante des quotas et de la validation du JSON fournisseur.")
picture("09_import_emploi_du_temps.png", 4.8); page()

h("9. Tests et validation")
para("La validation combine tests unitaires, intégration PostgreSQL, tests Flutter, tests Angular et essais de parcours.")
table(["Suite", "Résultat", "Périmètre"], [["Backend Maven", "175 / 177", "Auth, migrations, marketplace, suivi, mail et modération"], ["Flutter", "269 réussis", "Écrans, chat, trajets, planning, notifications et véhicules"], ["Flutter analyze", "Propre", "Analyse statique"], ["Angular", "11 réussis", "Connexion, dashboard et modération"], ["OpenAPI", "Disponible", "Swagger UI et /v3/api-docs"], ["Firebase", "Testé en arrière-plan", "Enregistrement et notification directe"]])
h("Écarts connus", 2)
para("Deux tests de planning peuvent échouer si les données de fuseau du JDK sont anciennes. Le décalage concerne Africa/Casablanca. La correction attendue est la mise à jour du JDK ou de ses données TZ.")
h("Validation manuelle recommandée", 2)
for x in ["Démarrer Docker, le backend et deux appareils.", "Créer deux comptes.", "Publier une demande et une offre.", "Accepter, vérifier notification et chat.", "Activer le GPS.", "Terminer, saisir les frais et évaluer."]: numbered(x)
picture("08_evaluation_trajet.png", 4.8); page()

h("10. Difficultés et choix techniques")
h("Migrations", 2)
para("Les migrations historiques V1 à V27 ont été conservées. Les fonctions planning, suivi, push, mot de passe et confirmation d’adresse ont été ajoutées avec V28 à V32. Cette stratégie protège les bases déjà utilisées.")
h("Confidentialité", 2)
para("La position publique est approximative. La position exacte n’est délivrée qu’aux participants. Une position trop ancienne est masquée et le conducteur peut la retirer.")
h("Notifications", 2)
para("La file push est alimentée dans la transaction et un worker contrôle appareils, sessions et retries. Une acceptation ne peut donc pas apparaître sans réservation persistée.")
h("IA", 2)
para("Le mode local reste disponible sans clé. OpenRouter et le service OCR sont optionnels et protégés côté serveur. Les quotas externes restent une dépendance.")
h("Ergonomie", 2)
para("Le thème clair est stabilisé, le chat affiche les non-lus et le sélecteur conducteur/passager est explicite.")

h("11. Résultats et limites")
h("Résultats", 2)
for x in ["Le parcours demande, offre, acceptation et trajet accepté est relié à PostgreSQL.", "Les itinéraires de Marrakech sont visibles avant acceptation.", "Chat, notifications, GPS et bilan terminent le parcours.", "Les véhicules sont gérés par compte.", "L’administration possède filtres, décisions et audit.", "Le planning peut être lu localement."]: bullet(x)
h("Limites", 2)
for x in ["Essais à deux téléphones physiques encore à rejouer.", "Déploiement HTTPS public non finalisé.", "IA vision dépendante des quotas et du JSON fournisseur.", "Quelques interactions historiques restent simulées.", "La vidéo de démonstration doit encore être enregistrée."]: bullet(x)
h("Avancement", 2)
table(["Domaine", "Réalisé", "Poids"], [["Comptes et profil", "15", "15"], ["Demandes, offres et cycle", "20", "20"], ["Cartes et GPS", "8", "10"], ["Chat privé", "8", "10"], ["Notifications", "8", "10"], ["Planning", "9", "10"], ["Véhicules", "5", "5"], ["Évaluations et frais", "5", "5"], ["Back-office", "5", "5"], ["Qualité et déploiement", "4", "10"], ["Total", "87", "100"]]); page()

h("12. Installation et démonstration")
h("Prérequis", 2)
for x in ["Docker Desktop", "JDK 17 ou supérieur et Maven 3.9+", "Flutter et Android SDK", "Node 22.17 pour Angular", "Deux comptes étudiants pour le parcours à deux"]: bullet(x)
h("Backend", 2)
para("Depuis la racine :")
para(r".\scripts\start-backend.ps1 -Port 8081")
h("Mobile", 2)
para("Depuis mobile :")
para("flutter run -d emulator-5554 --dart-define=API_BASE_URL=http://10.0.2.2:8081")
h("Administration", 2)
para("Depuis admin-web :")
para("npm ci\nnpm start")
h("Démonstration de cinq minutes", 2)
for x in ["Connexion.", "Création d’une demande sur la carte.", "Publication d’une offre.", "Acceptation par un second compte.", "Notification et chat.", "Position du conducteur.", "Fin, frais et évaluation.", "Consultation du back-office."]: numbered(x)
page()

h("13. Répartition des tâches et perspectives")
para("Le dépôt conserve l’historique Git des contributions. Les pôles suivants résument les travaux réalisés.")
table(["Pôle", "Travaux"], [["Hamza", "Coordination, intégration, documentation, lancement et présentation"], ["Nabil", "Backend, marketplace et réservations"], ["Youssef", "Flutter, trajets, carte, suivi et UX"], ["Ali", "OCR, planning, tests et présentation"]])
h("Tâches prioritaires", 2)
for x in ["Rejouer le parcours sur deux téléphones.", "Obtenir 177 tests backend sur 177 après correction du fuseau.", "Enregistrer une vidéo de trois à cinq minutes.", "Exporter une collection Postman ou archiver OpenAPI.", "Finaliser HTTPS et les notifications après fermeture.", "Remplacer les interactions simulées présentées à la soutenance."]: numbered(x)
h("Perspectives", 2)
para("Les évolutions possibles sont iOS, navigation guidée, paiement et réservation récurrente. Elles viennent après la stabilisation des livrables actuels."); page()

h("14. Conformité aux neuf livrables")
table(["N°", "Livrable", "État", "Reste"], [["1", "Cahier des charges et conception", "README, CONTEXT, maquettes, rapport et présentation", "Rassembler les annexes S1-S2 si nécessaire"], ["2", "Code source complet", "Monorepo Git mobile, backend, admin-web", "Conserver historique et branches"], ["3", "README", "README et guides présents", "Relire les commandes finales"], ["4", "APK et backend", "APK debug, Docker Compose et scripts", "APK finale et téléphone physique"], ["5", "Documentation API", "Swagger et /v3/api-docs", "Exporter Postman si demandé"], ["6", "Base de données", "Flyway V1 à V32 et données de démo", "Ajouter dump si demandé"], ["7", "Rapport 15 à 25 pages", "Présent document", "Relire noms et annexes"], ["8", "Vidéo", "Parcours préparé", "Enregistrer 3 à 5 minutes"], ["9", "Support", "PowerPoint 15 slides et HTML", "Répéter et actualiser les chiffres"]])
para("La consigne fixe le dépôt au mercredi 16 décembre 2026 à 23h59. Les actions humaines restantes sont la vidéo, la répétition sur deux appareils et la vérification du paquet final."); page()

h("Conclusion")
para("EMSIDrive a atteint un niveau de réalisation suffisant pour présenter un parcours complet de covoiturage étudiant. La solution possède une architecture cohérente, un modèle migré, une documentation de démarrage et une séparation claire entre mobile, API et administration. Elle répond aux exigences de Marrakech, des campus EMSI, des demandes et offres séparées, de l’acceptation, des notifications, du chat et du suivi.")
para("La prochaine étape est la transformation en livraison pédagogique. Une répétition à deux téléphones, une vidéo courte et un paquet final vérifié permettront de compléter le dossier.")
h("Sources", 2)
for x in ["Dépôt GitHub EMSIDrive, branche develop, commit 51cdfc8.", "README.md et CONTEXT.md.", "backend/README.md et backend/SCHEDULE.md.", "EMSIDrive_maquettes_mobile.html.", "presentation/TEAM-SETUP.md.", "Captures dans presentation/screenshots."]: bullet(x)
para("Document généré depuis l’état synchronisé du dépôt le 23 novembre 2026.")
doc.core_properties.title = "Rapport de projet EMSIDrive"
doc.core_properties.subject = "Cahier des charges, conception, réalisation et validation"
doc.core_properties.author = "Équipe EMSIDrive"
doc.save(OUT)
print(OUT)

