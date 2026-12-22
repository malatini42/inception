# 🐳 Inception · 42

**Projet du tronc commun validé le 7 janvier 2022.** [Vidéo historique](https://youtu.be/wGJFx-H6KX8) · [Correctifs expliqués](correctif.md)

Après ft_server, j’ai séparé le site en trois services. Pour afficher une page, le navigateur établit une connexion HTTPS avec Nginx. Celui-ci lit les fichiers statiques ou passe la requête PHP à WordPress. Seul WordPress a besoin d’accéder à la base.

```mermaid
flowchart LR
  A[Navigateur] -->|HTTPS| B[Nginx]
  B -->|FastCGI| C[WordPress et PHP-FPM]
  C -->|SQL| D[MariaDB]
```

## 🚀 Premier lancement local

Prévoir Docker avec Compose v2 récent ou ultérieur, Make, OpenSSL et un shell POSIX. Sous Windows, utiliser Ubuntu dans WSL 2 avec l’intégration Docker Desktop.

```sh
make
make ps
```

Ouvrir [le site local](https://localhost) ou [la connexion](https://localhost/wp-login.php). Le certificat est autosigné et le navigateur prévient que son autorité est inconnue. Ce montage est destiné au développement local.

Au premier démarrage, `srcs/setup.sh` crée `srcs/.env` avec quatre mots de passe aléatoires. Le fichier est ignoré par Git. Consulter localement `WP_ADMIN_USR` et `WP_ADMIN_PWD` pour se connecter. Ne jamais publier ce fichier. Un fichier existant est conservé.

Si le port 443 est occupé, exécuter `make setup` puis régler `HTTPS_PORT=8443` dans `srcs/.env` **avant la première installation**. Ouvrir ensuite https://localhost:8443. Pour retrouver le domaine de l’école, définir `DOMAIN_NAME=malatini.42.fr` et le faire pointer vers 127.0.0.1 dans le fichier hosts avant la création du site.

## 🧭 Repères

| Commande | Effet |
| --- | --- |
| `make config` | Valide la configuration sans afficher les mots de passe |
| `make test` | Vérifie les scripts et la génération de la configuration |
| `make integration` | Crée une installation isolée, vérifie le site et les données après redémarrage, puis supprime cette installation |
| `make clean` | Retire les conteneurs et le réseau du projet en gardant les volumes |
| `make re` | Recrée les conteneurs et attend les contrôles de santé |

Le test d’intégration utilise le port 18443. Pour le changer, lancer `make integration TEST_PORT=19443`. GitHub Actions se déclenche manuellement.

**Données existantes.** Sauvegarder la base et les fichiers avant de changer de version. Les réglages de la base, des comptes et de l’adresse du site sont appliqués à l’installation. Modifier le fichier après coup ne migre pas une base existante. Conserver les anciens volumes séparément si l’on repart sur une installation neuve.

## 📷 À l’époque

Merci à @raccoman pour son exemple de projet.

![Aperçu historique d’Inception](inception.png)
