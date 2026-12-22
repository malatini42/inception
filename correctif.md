# 🔧 Inception · Comprendre le démarrage

## 1. Démarrer dans le bon ordre

**Avant**, le script de WordPress essayait indéfiniment de joindre MariaDB. Une faute dans un mot de passe ressemblait à une base lente.

```sh
while ! mariadb -h$MYSQL_HOST -u$WP_DATABASE_USR -p$WP_DATABASE_PWD $WP_DATABASE_NAME &>/dev/null; do
    sleep 3
done
```

**Après**, Compose teste une requête SQL avec le compte du site avant de lancer WordPress.

```yaml
depends_on:
  mariadb:
    condition: service_healthy
```

PHP-FPM doit ensuite répondre à un ping FastCGI. Enfin Nginx doit pouvoir servir la page de connexion par HTTPS. La commande `up --wait --wait-timeout 120` borne l’attente de disponibilité une fois les images construites. Le temps de téléchargement et de construction vient en plus.

En cas d’échec, lancer `make ps`, puis lire les dernières lignes du service concerné avec `docker compose -f srcs/docker-compose.yml logs --tail 40 mariadb`. Remplacer `mariadb` par `wordpress` ou `nginx` selon le premier service en erreur. Ne pas publier des journaux contenant des informations privées.

## 2. Redémarrer sans réinstaller

**Avant**, le script cherchait une page HTML alors que WordPress démarre par un fichier PHP.

```sh
if [ ! -f "/var/www/html/index.html" ]; then
    wp core download --locale=fr_FR
```

**Après**, les fichiers, la configuration et les tables ont chacun leur contrôle. Par exemple, WP-CLI interroge la base avant de lancer l’installation.

```sh
if ! site core is-installed; then
    site core install --url="$SITE_URL" --title="$WP_TITLE" ...
```

L’extrait est abrégé. Le [script complet](srcs/requirements/wordpress/script/configure.sh) exécute WP-CLI sous le même compte que les processus PHP. Le [test d’intégration](tests/integration.sh) enregistre une valeur aléatoire dans la base, retire les conteneurs, puis vérifie que la même valeur et les deux comptes existent toujours.

## 3. Séparer image et données

Les archives de WordPress, du thème Inspiro et de WP-CLI sont téléchargées et vérifiées pendant la construction. Leurs empreintes doivent évoluer avec les versions. Les volumes conservent les fichiers du site et la base. Reconstruire l’image ne met donc pas automatiquement à jour un site déjà installé.

La clé TLS est générée dans un volume au démarrage. Il faut renouveler le certificat en cas de changement de domaine ou à son expiration. Nginx lit le volume WordPress en lecture seule. Seul le port HTTPS est publié sur la boucle locale.

## 4. Limites

Les contrôles de santé aident à diagnostiquer un incident. Ils ne répliquent ni la base ni la machine. Une politique de redémarrage agit lorsqu’un processus s’arrête. Un conteneur encore actif peut rester en mauvaise santé et nécessiter une intervention.
