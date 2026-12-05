# 🐳 Inception — assembler une infrastructure avec Docker Compose

> Trois services coopèrent pour servir un site WordPress : Nginx, WordPress/PHP-FPM et MariaDB.

![Aperçu de l’infrastructure Inception](./inception.png)

## 🎯 Le défi

Inception est un projet d’infrastructure du cursus 42. Chaque service est construit à partir de son propre Dockerfile, puis relié aux autres par Docker Compose. Nginx reçoit les connexions HTTPS, WordPress fournit l’application et MariaDB stocke ses données.

Le sujet apprend à penser en services séparés plutôt qu’en une seule machine : images, réseaux, volumes persistants, variables de configuration et dépendances entre conteneurs.

## 🧠 Notions travaillées

- Dockerfiles et construction d’images;
- réseaux, volumes et orchestration Compose;
- Nginx, PHP-FPM, WordPress et MariaDB;
- configuration par environnement et persistance des données;
- diagnostic des logs et dépendances entre services.

## 🛠️ Préparer et démarrer

Depuis la racine du dépôt, validez d’abord la configuration puis démarrez la stack :

```sh
docker compose --env-file srcs/.env -f srcs/docker-compose.yml config --quiet
docker compose --env-file srcs/.env -f srcs/docker-compose.yml up -d --build
```

Les valeurs de `.env` sont propres à chaque machine : remplacez-les par des secrets locaux et ne publiez jamais de mots de passe réels.

> ⚠️ Le `Makefile` historique a un `all` qui modifie `/etc/hosts`. Certaines cibles de nettoyage effacent aussi les volumes et les données. L’utilisation directe de Docker Compose ci-dessus permet d’inspecter chaque action avant de la lancer.

## 📅 Repère historique

Projet validé le **7 janvier 2022**; l’archive indique une mise à jour après la validation. La configuration et les chemins locaux ont évolué : vérifier le Compose actuel avant de reprendre les commandes de l’époque.
