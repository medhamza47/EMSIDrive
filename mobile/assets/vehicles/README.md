# Catalogue de véhicules du Maroc

`catalog.json` contient 70 marques et 432 modèles relevés dans le catalogue neuf CarMax Maroc. Cela ne représente pas toutes les voitures en circulation au Maroc.

`okanari_versions.json` conserve les versions relevées dans les fiches Okanari : 954 lignes extraites sur les 966 versions annoncées.

## Photos

Les 432 modèles du catalogue ont maintenant un chemin d’image. Les photos Wikimedia Commons sont accompagnées de leur auteur, licence et page source dans `catalog.json`. Pour les modèles sans photo Commons correspondante, l’image provient de la fiche du modèle chez CarMax Maroc ; la source ne précise pas de licence de réutilisation. Ces entrées sont marquées `photo_catalogue_source_license_non_precisee`.

Les images sont enregistrées individuellement dans ce dossier et affichées par le sélecteur de modèles ainsi que par le widget `VehiclePhoto`.

## Logos

Les logos de marques sont dans `brands/`. Le manifeste `brands/logos.json` indique leur source et les informations de licence disponibles.
