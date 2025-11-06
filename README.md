# FileMind - Documentation Complète

## 📱 Vue d'ensemble

FileMind est une application developper avec Flutter intelligente, manipuler un fichier, l'analyse et la gestion de fichiers avec des capacités d'IA avancées.

## 🎯 Fonctionnalités Principales

### 1. **Écran d'Accueil (FileHomeScreen)**

#### Navigation Drawer

- **Mes Fichiers** : Liste de tous les fichiers importés
- **Chat avec IA** : Interface de conversation
- **Résumé rapide** : Accès rapide au résumé
- **Réorganiser** : Restructuration de contenu
- **Traduction** : Traduction multilingue
- **Analyse sentiment** : Analyse du ton
- **Paramètres** : Configuration de l'app
- **À propos** : Informations sur l'app

#### Actions Rapides IA

Carte avec 4 boutons principaux :

1. **Résumer** - Résumé automatique
2. **Réorganiser** - Restructuration intelligente
3. **Traduire** - Traduction multilingue
4. **Analyser** - Analyse de sentiment

#### Gestion des Fichiers

- **Recherche** : Recherche en temps réel
- **Tri** : Par nom, date ou taille
- **Suppression** : Swipe to delete ou bouton
- **Rafraîchissement** : Pull to refresh
- **Import** : Bouton flottant principal

#### Boutons Flottants

- **Chat IA** (mini, violet) : Accès rapide au chat
- **Import** (principal, bleu) : Importer un fichier

---

### 2. **Écran de Visualisation (FileViewScreen)**

#### 3 Onglets Principaux

##### **Onglet 1: Aperçu**

- Carte de prévisualisation
- Contenu complet (expansible)
- Texte sélectionnable
- Bouton expand/collapse

##### **Onglet 2: Détails**

**Informations Générales**

- Nom du fichier
- Type de fichier
- Taille
- Chemin

**Statistiques**

- Nombre de mots
- Nombre de lignes
- Nombre de caractères
- Mots moyens par ligne

**Métadonnées**

- ID du fichier
- Date de dernière modification
- Format détecté (JSON/CSV/Texte)

##### **Onglet 3: Actions IA**

**Traitement du Contenu**

- **Résumer** : Génère un résumé concis
- **Réorganiser** : Restructure logiquement
- **Extraire infos clés** : Identifie les points importants

**Analyse**

- **Analyser sentiment** : Détecte ton et émotions
- **Générer questions** : Crée questions de compréhension

**Transformation**

- **Traduire** : Multilingue (EN, ES, DE, IT et autre)
- **Améliorer** : Réécriture avec meilleur style

#### Menu Actions

- **Copier** : Copie le contenu
- **Exporter** : Export vers fichier
- **Partager** : Partage natif (à venir)

---

### 3. **Écran de Chat (ChatScreen)**

#### Fonctionnalités

- **Chat contextuel** : Avec fichier chargé
- **Historique** : Sauvegarde de la conversation
- **Actions rapides** :
  - Résumer le fichier
  - Réorganiser
  - Extraire infos
  - Générer questions

#### Interface

- **Bulles de message** : User (bleu) / IA (gris)
- **Indicateur de frappe** : Animation pendant réponse
- **Barre de saisie** : Multi-lignes avec bouton envoi
- **Options message** :
  - Copier le message
  - Supprimer le message

#### Menu

- **Effacer conversation** : Supprime tous les messages
- **Exporter conversation** : Sauvegarde en texte

---

### 4. **Écran Paramètres (SettingsScreen)**

#### Intelligence Artificielle

**Fournisseur IA**

- OpenAI (ChatGPT)
- Mistral AI
- Anthropic (Claude)
- DeepSeek

**Clé API**

- Saisie sécurisée
- Validation automatique
- Test de connexion
- Masquage/affichage

**Modèle IA**

- GPT-3.5 Turbo (Rapide)
- GPT-4 (Puissant)
- Mistral Medium/Large
- Claude 3 Sonnet/Opus
- DeepSeek Chat

**Paramètres Avancés**

- **Température** : 0.1 - 1.0 (contrôle créativité)
- **Tokens maximum** : Limite de génération

#### Apparence

- **Automatique** : Suit système
- **Clair** : Mode jour
- **Sombre** : Mode nuit

#### Fonctionnalités

- **Sauvegarde auto** : Fichiers importés
- **Résumé auto** : Pour nouveaux fichiers

#### Confidentialité

- **Analytique** : Données anonymes
- **Gestion stockage** : Nettoyage cache

#### À propos

- Version : 1.0.0
- Licences
- Politique confidentialité

#### Réinitialisation

- **Reset paramètres** : Valeurs par défaut

---

### 5. **Écran Export (ExportScreen)**

#### Formats Supportés

- **TXT** : Texte brut
- **JSON** : Format structuré
- **Plus à venir** : PDF, DOCX, dejà existant
  

#### Fonctionnalités

- Prévisualisation du contenu
- Export direct
- Nom de fichier automatique avec timestamp

---

## 🚀 Formats de Fichiers Supportés

### En Entrée

- ✅ **TXT** : Fichiers texte
- ✅ **CSV** : Données tabulaires
- ✅ **JSON** : Données structurées
- ✅ **DOCX** : Documents Word
- ✅ **PDF** : Documents PDF
- ✅ **MD** : Markdown

### Limite

- **Taille maximum** : 10 MB par fichier

---

## 🤖 Capacités IA

### Traitement de Texte

1. **Résumé**
   - Court ou long
   - Avec points clés
   - Avec statistiques

2. **Réorganisation**
   - Par chronologie
   - Par thème
   - Par importance
   - Hiérarchique
   - Alphabétique
   - Logique progressive

3. **Extraction**
   - Dates importantes
   - Noms et entités
   - Chiffres et stats
   - Concepts principaux
   - Actions/décisions

### Analyse

1. **Sentiment**
   - Positif/Négatif/Neutre/Mixte
   - Score -5 à +5
   - Émotions détectées
   - Ton général
   - Citations justificatives

2. **Questions**
   - 5-20 questions générées
   - Difficulté variée
   - Basées sur contenu

### Transformation

1. **Traduction**
   - Détection automatique langue source
   - Support multi-langues
   - Conservation du style

2. **Amélioration**
   - Clarté accrue
   - Meilleur style
   - Correction grammaticale

---

## 💾 Stockage et Persistance

### Données Sauvegardées

- **Préférences utilisateur**
- **Clé API** (cryptée)
- **Fichiers récents** (jusqu'à 50)
- **Historique de chat**

### Sécurité

- Cryptage base64 des clés API
- Stockage local sécurisé
- Pas de transmission de données sensibles

---

## 🎨 Thèmes

### Mode Clair

- Fond blanc/gris clair
- Texte noir
- Accents bleus

### Mode Sombre

- Fond noir/gris foncé
- Texte blanc
- Accents bleus adaptés

### Couleurs Principales

- **Primary** : #0066CC (Bleu)
- **Secondary** : #66BB6A (Vert)
- **Accent** : #FF7043 (Orange)
- **Error** : #D32F2F (Rouge)

---

## 🔧 Architecture Technique

### Structure

```
lib/
├── core/               # Configuration, constantes, thèmes
├── data/              # Sources de données, modèles
├── domain/            # Use cases, interfaces
├── features/          # Modules fonctionnels
│   ├── chat_ai/       # Chat avec IA
│   ├── file_manager/  # Gestion fichiers
│   ├── settings/      # Paramètres
│   └── export/        # Export
└── shared/            # Widgets communs
```

### Patterns

- **Clean Architecture** : Séparation concerns
- **Repository Pattern** : Abstraction données
- **Provider Pattern** : Gestion d'état
- **Use Cases** : Logique métier isolée

---

## 📋 Checklist Fonctionnalités

## Implémenté ##

- [x] Import fichiers multiples formats
- [x] Visualisation avec statistiques
- [x] Chat contextuel avec IA
- [x] Résumé automatique
- [x] Réorganisation contenu
- [x] Extraction informations
- [x] Analyse sentiment
- [x] Génération questions
- [x] Export TXT/JSON
- [x] Multi-provider IA
- [x] Thèmes clair/sombre
- [x] Recherche fichiers
- [x] Tri multiples critères
- [x] Swipe to delete
- [x] Pull to refresh

### 🚧 En Développement

- [ ] Traduction multilingue
- [ ] Partage natif
- [ ] Export PDF
- [ ] OCR pour images
- [ ] Support audio
- [ ] Synchronisation cloud

---

## 🎯 Utilisation Recommandée

### Flux de Travail Optimal

1. **Import** : Importez votre fichier depuis l'écran d'accueil
2. **Visualisation** : Consultez les détails et statistiques
3. **Traitement IA** : Choisissez une action (résumer, réorganiser, etc.)
4. **Chat** : Posez des questions spécifiques sur le contenu
5. **Export** : Sauvegardez le résultat traité

### Cas d'Usage

**Étudiants**

- Résumer cours et livres
- Générer questions révision
- Réorganiser notes

**Professionnels**

- Analyser rapports
- Extraire données clés
- Traduire documents

**Écrivains**

- Améliorer style
- Analyser sentiment
- Réorganiser structure

---

## ⚙️ Configuration Initiale

### Premier Lancement

1. **Ouvrir Paramètres** (icône engrenage)
2. **Sélectionner Fournisseur IA** (ex: OpenAI)
3. **Entrer Clé API** (obtenue depuis site du fournisseur)
4. **Tester la clé** (bouton vert avec coche)
5. **Sélectionner Modèle** (ex: GPT-3.5 Turbo)
6. **Ajuster Paramètres** (température, tokens)

### Obtenir une Clé API

**OpenAI**

- Site : <https://platform.openai.com>
- Créer compte → API Keys → Create new key

**Anthropic**

- Site : <https://console.anthropic.com>
- S'inscrire → Get API Key

**Mistral**

- Site : <https://console.mistral.ai>
- Create account → API keys

---

## 🐛 Dépannage

### Problèmes Courants

**1. "Clé API invalide"**

- Vérifier format clé
- Tester connexion internet
- Vérifier crédits API

**2. "Fichier trop volumineux"**

- Limite : 10 MB
- Diviser le fichier

**3. "Erreur de parsing"**

- Vérifier format fichier
- Encoder en UTF-8

**4. "Pas de réponse IA"**

- Vérifier connexion
- Augmenter timeout
- Vérifier limite tokens

---

## 📞 Support

### Ressources

- **Documentation** : README.md
- **Issues** : GitHub Issues
- **Email** : <support@filemind.app>

### Contributions

Les pull requests sont bienvenues !

---

## 📄 Licence

MIT License - Voir LICENSE file

---

## 🎉 Remerciements

- Flutter Team
- Provider Package
- OpenAI, Anthropic, Mistral AI
- Communauté Open Source

---

**Version** : 1.0.0  
**Dernière mise à jour** : 2025-01-30
