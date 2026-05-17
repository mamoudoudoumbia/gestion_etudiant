# EduGest CI — Système de Gestion Académique Flutter

Application mobile Flutter complète pour la gestion des inscriptions, notes, emplois du temps, résultats académiques et attribution des salles.

---

## Structure du projet

```
flutter_academique/
├── lib/
│   ├── main.dart                          # Point d'entrée, routeur, providers
│   ├── models/
│   │   ├── utilisateur.dart               # Etudiant, Enseignant, Admin
│   │   └── modeles.dart                   # Cours, Note, Inscription, Salle, EmploiDuTemps, Resultat
│   ├── services/
│   │   ├── auth_service.dart              # Authentification, gestion des rôles, session
│   │   └── academique_service.dart        # Notes, cours, inscriptions, salles, emploi du temps
│   ├── screens/
│   │   ├── auth/login_screen.dart         # Écran de connexion
│   │   ├── etudiant/etudiant_screens.dart # Dashboard + Notes + Inscription + EDT + Résultats
│   │   └── admin_enseignant_screens.dart  # Dashboard enseignant, saisie notes, admin, salles
│   ├── widgets/
│   │   └── stat_card.dart                 # Widget carte statistique réutilisable
│   └── utils/
│       └── theme.dart                     # Thème Material 3, couleurs, helpers
└── pubspec.yaml                           # Dépendances
```

---

## Acteurs & rôles

| Acteur | Email démo | Accès |
|--------|------------|-------|
| Étudiant | etudiant@ecole.ci | Notes, inscriptions, EDT, résultats |
| Enseignant | enseignant@ecole.ci | Mes cours, saisie des notes, EDT |
| Administration | admin@ecole.ci | Gestion complète, salles, rôles |

**Mot de passe pour tous :** `password123`

---

## Fonctionnalités implémentées

### Étudiant
- [x] Connexion sécurisée avec gestion de rôle
- [x] Tableau de bord personnalisé
- [x] Consultation des notes avec filtre par semestre
- [x] Calcul automatique moyenne + mention
- [x] Inscription aux cours (avec vérification de disponibilité)
- [x] Emploi du temps hebdomadaire
- [x] Résultats académiques par semestre (admis/ajourné)

### Enseignant
- [x] Dashboard avec ses cours et nombre d'étudiants
- [x] Saisie des notes par type (examen, partiel, TP, projet)

### Administration
- [x] Tableau de bord global (cours actifs, salles)
- [x] Attribution des salles aux cours (jour, heure)
- [x] Liste complète des salles avec capacités

---

## Architecture technique

```
main.dart
  └── MultiProvider
        ├── AuthService (ChangeNotifier)   — état d'authentification global
        └── AcademiqueService              — données académiques
              └── _AppRouter               — redirection selon rôle
```

**Patron :** Provider + ChangeNotifier (MVVM simplifié)  
**Persistance :** SharedPreferences (session utilisateur)  
**Navigation :** Navigator 2.0 implicite via _AppRouter  
**UI :** Material 3 + Google Fonts (Inter)

---

## Diagrammes UML (voir fichier `DIAGRAMMES.md`)

- Cas d'utilisation — 3 acteurs × 8 cas d'utilisation
- Diagramme de classes — 10 classes avec relations
- Diagramme de séquence — Consultation des notes (5 participants)
- Diagramme d'activité — Processus d'inscription complet

---

## Installation et lancement

```bash
# 1. Créer le projet Flutter
flutter create --org ci.edugest gestion_academique

# 2. Copier tous les fichiers lib/ et pubspec.yaml dans le projet créé

# 3. Installer les dépendances
flutter pub get

# 4. Lancer l'application
flutter run
```

---

## Passage en production

Pour connecter l'application à un vrai backend :

1. **`auth_service.dart`** : Remplacer le bloc `mockUsers` par un appel `http.post` vers votre API d'authentification JWT
2. **`academique_service.dart`** : Remplacer les listes mock par des appels `http.get/post` vers votre API REST
3. Ajouter `dio` ou `retrofit` pour une gestion avancée des requêtes
4. Implémenter un intercepteur pour injecter le token JWT dans les headers

---

## Contraintes respectées

- ✅ Accès sécurisé par authentification JWT (mock → prêt pour vrai backend)
- ✅ Gestion des rôles (étudiant / enseignant / admin) avec redirection automatique
- ✅ Persistance de session (SharedPreferences)
- ✅ Architecture claire et extensible (Provider + services)
