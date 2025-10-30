// File: lib/firebase_options.dart
import 'package:firebase_core/firebase_core.dart';
/*
Remplacer les valeurs par celles de ton google-services.json :
current_key → apiKey
mobilesdk_app_id → appId
project_id → projectId
storage_bucket → storageBucket
project_number → messagingSenderId*/

// class DefaultFirebaseOptions {
//   static const FirebaseOptions currentPlatform = FirebaseOptions(
//     apiKey: 'AIzaSyB2t3KPyiQ2uL6mJ9PAFz4JFozIet7f8ic',
//     appId: '1:835574812736:android:529b23971486a53c440fa5',
//     messagingSenderId: '835574812736',
//     projectId: 'gestion-bibliotheque-7ed2f',
//     storageBucket: 'gestion-bibliotheque-7ed2f.firebasestorage.app',
//   );
// }
// File: lib/firebase_options.dart

//  FICHIER DE CONFIGURATION FIREBASE
// 
// OBJECTIF: 
// Ce fichier contient les paramètres de connexion à Firebase
// Il est généré automatiquement par la commande: flutterfire configure
//
// IMPORTANT: 
// NE COMMITTEZ PAS CE FICHIER SUR GIT s'il contient vos vraies clés!
// Ajoutez-le dans .gitignore pour la sécurité.
//


///  CLASSES DE CONFIGURATION FIREBASE
/// 
/// Cette classe contient les options de configuration pour les différentes
/// plateformes (Android, iOS, Web, etc.)
///
///  POUR CONFIGURER:
/// 1. Allez sur https://console.firebase.google.com/
/// 2. Créez un nouveau projet ou sélectionnez un projet existant
/// 3. Ajoutez une application Android/iOS/Web
/// 4. Récupérez les clés de configuration
/// 5. Remplacez les valeurs ci-dessous par vos propres clés
///

class DefaultFirebaseOptions {
  ///  CONFIGURATION ANDROID
  /// 
  /// Pour récupérer ces valeurs:
  /// 1. Dans Firebase Console → Paramètres du projet → Applications
  /// 2. Cliquez sur votre app Android
  /// 3. Téléchargez le fichier google-services.json
  /// 4. Les valeurs se trouvent dans ce fichier
  ///
  static const FirebaseOptions android = FirebaseOptions(
    ///  Clé API - Identifie votre projet Firebase
    /// Trouvez-la dans: google-services.json → client → api_key → current_key
    apiKey: 'AIzaSyB2t3KPyiQ2uL6mJ9PAFz4JFozIet7f8ic',

    ///  ID de l'application - Identifie votre application spécifique
    /// Format: 1:123456789:android:abcdef1234567890
    /// Trouvez-le dans: google-services.json → client → client_info → mobilesdk_app_id
    appId: '1:835574812736:android:529b23971486a53c440fa5',

    ///  ID de l'expéditeur de messages - Pour les notifications push
    /// Trouvez-le dans: google-services.json → project_info → project_number
    messagingSenderId: '835574812736',

    ///  ID du projet - Identifie votre projet Firebase
    /// Trouvez-le dans: google-services.json → project_info → project_id
    projectId: 'gestion-bibliotheque-7ed2f',

    ///  Bucket de stockage - Pour le stockage de fichiers
    /// Trouvez-le dans: google-services.json → project_info → storage_bucket
    storageBucket: 'gestion-bibliotheque-7ed2f.firebasestorage.app',
  );

  ///  CONFIGURATION iOS (EXEMPLE)
  /// Décommentez et remplissez si vous développez pour iOS
  /*
  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'votre-api-key-ios',
    appId: 'votre-app-id-ios',
    messagingSenderId: 'votre-sender-id',
    projectId: 'votre-project-id',
    storageBucket: 'votre-storage-bucket',
    iosBundleId: 'votre.bundle.id',
  );
  */

  ///  CONFIGURATION WEB (EXEMPLE)
  /// Décommentez et remplissez si vous développez pour le web
  /*
  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'votre-api-key-web',
    appId: 'votre-app-id-web',
    messagingSenderId: 'votre-sender-id',
    projectId: 'votre-project-id',
    authDomain: 'votre-projet.firebaseapp.com',
    storageBucket: 'votre-projet.appspot.com',
  );
  */

  ///  CONFIGURATION AUTOMATIQUE PAR PLATEFORME
  /// 
  /// Cette méthode retourne automatiquement la configuration
  /// appropriée selon la plateforme où l'app s'exécute
  ///
  static FirebaseOptions get currentPlatform {
    // Vérifie la plateforme actuelle
    // switch (defaultTargetPlatform) {
    //   case TargetPlatform.android:
    //     return android;
    //   case TargetPlatform.iOS:
    //     return ios;
    //   case TargetPlatform.web:
    //     return web;
    //   default:
    //     throw UnsupportedError(
    //       'Plateforme non supportée: ${defaultTargetPlatform}',
    //     );
    // }

    // Pour l'instant, on retourne toujours Android
    // Les étudiants peuvent étendre pour d'autres plateformes
    return android;
  }
}

/// 📋 GUIDE DE DÉPANNAGE POUR LES ÉTUDIANTS
/// 
/// ❌ Si vous avez une erreur "MissingPluginException":
/// 1. Vérifiez que google-services.json est dans android/app/
/// 2. Lancez: flutter clean && flutter pub get
/// 3. Redémarrez l'application
///
/// ❌ Si vous avez une erreur "API key not valid":
/// 1. Vérifiez que l'API key correspond à votre projet Firebase
/// 2. Regénérez le fichier avec: flutterfire configure
///
/// ❌ Si vous avez une erreur "Project not found":
/// 1. Vérifiez que le projectId est correct
/// 2. Vérifiez que votre app est bien enregistrée dans Firebase Console
///

/// 🛠️ EXEMPLE DE CONFIGURATION POUR LES ÉTUDIANTS
/// 
/// Chaque étudiant doit remplacer les valeurs par SES PROPRES clés:
/// 
/// class DefaultFirebaseOptions {
///   static const FirebaseOptions android = FirebaseOptions(
///     apiKey: 'AIzaSyC4R7x8YqW9zTuV2Xp...',        // ← REMPLACER
///     appId: '1:123456789:android:abc123...',     // ← REMPLACER  
///     messagingSenderId: '123456789',              // ← REMPLACER
///     projectId: 'mon-projet-bibliotheque',        // ← REMPLACER
///     storageBucket: 'mon-projet.appspot.com',     // ← REMPLACER
///   );
/// 
///   static FirebaseOptions get currentPlatform {
///     return android;
///   }
/// }