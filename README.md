# Code des Lois — Paris 93 RP

Site statique pour consulter le Code pénal et le Code de procédure pénale de Paris 93 RP.

La barre de recherche accepte le nom d’une infraction, une référence d’article ou un mot-clé. Elle parcourt les données générées depuis les deux fichiers Lua et affiche les résultats dans les deux codes. Le bot Discord PVA reste indépendant et inchangé.

## Ouvrir le site

Ouvrir `index.html` dans un navigateur. Aucun serveur ni dépendance n’est nécessaire.

Pour lancer un aperçu local avec le serveur inclus, exécuter `node preview-server.mjs`, puis ouvrir `http://127.0.0.1:4173`.

## Mettre à jour les textes

Les sources sont `code-penal.lua` et `code-procedure-penale.lua`. Après une modification, régénérer les données affichées par le site avec :

```sh
node scripts/build-laws.mjs
```

Le générateur met à jour `laws.js`, utilisé par le site pour afficher les articles, catégories, sanctions et règles.
