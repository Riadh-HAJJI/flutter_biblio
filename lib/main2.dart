// ===============================
// Fichier principal de l'application Flutter
// ===============================
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';

/// La fonction `main()` est le point d'entrée de l'application Flutter.
/// Comme l'initialisation de Firebase est asynchrone, on rend `main()` async.
void main() async {
  // Assure que les bindings Flutter sont initialisés avant toute opération asynchrone
  WidgetsFlutterBinding.ensureInitialized();
  
  try {
    // ✅ Initialisation de Firebase avec les options du fichier `firebase_options.dart`
    // Ce fichier est généré automatiquement par la commande :
    // flutterfire configure
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    
    print('✅ Firebase connecté avec succès!');
    
    // Lancement de l’application principale
    runApp(MyApp());
    
  } catch (e) {
    // ❌ En cas d'erreur de connexion à Firebase
    print('❌ Erreur de connexion Firebase: $e');
    
    // On lance une app d’erreur visuelle pour informer l’utilisateur
    runApp(FirebaseErrorApp(error: e.toString()));
  }
}
// ===============================
// code asynchrone
// ===============================

// Un code asynchrone est un code qui ne bloque pas l’exécution du reste du programme 
//pendant qu’il attend qu’une tâche longue se termine.
// En d’autres termes, il permet à ton application de faire plusieurs choses en 
//même temps.
// 🔹 Cas synchronisé
// Imagine que ton programme fait la cuisine :
// Tu mets de l’eau à bouillir.
// Tu attends devant la casserole jusqu’à ce que l’eau bout.
// Ensuite seulement, tu mets les pâtes.
// Résultat : tu perds du temps à ne rien faire pendant que l’eau chauffe.
// 🔹 Cas asynchronisé
// Tu mets l’eau à bouillir.
// Pendant que l’eau chauffe, tu coupes les légumes.
// Quand l’eau bout (le système te prévient), tu ajoutes les pâtes.
// Résultat : tu travailles en parallèle — tu gagnes du temps.


// ===============================
// Classe principale de l'application
// ===============================
class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Gestion Bibliothèque', // Nom affiché dans les tâches récentes
      theme: ThemeData(
        primarySwatch: Colors.blue, // Couleur principale du thème
        visualDensity: VisualDensity.adaptivePlatformDensity, // Adaptation aux plateformes
      ),
      home: HomeScreen(), // Page d'accueil affichée au démarrage
      debugShowCheckedModeBanner: false, // Retire la bannière "debug"
    );
  }
}

// ===============================
// Écran principal (page d'accueil)
// ===============================
class HomeScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // Barre supérieure de la page
      appBar: AppBar(
        title: Text('Gestion Bibliothèque'),
        backgroundColor: Colors.green,
      ),

      // Corps de la page centré
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Icône de succès
            Icon(
              Icons.check_circle,
              size: 80,
              color: Colors.green,
            ),
            SizedBox(height: 20),

            // Message de succès
            Text(
              '✅ Connexion Réussie!',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Colors.green,
              ),
            ),
            SizedBox(height: 10),

            // Petit sous-texte
            Text(
              'Firebase est correctement configuré',
              style: TextStyle(
                fontSize: 16,
                color: Colors.grey[600],
              ),
            ),
            SizedBox(height: 30),

            // Carte contenant les informations Firebase
            Card(
              margin: EdgeInsets.symmetric(horizontal: 20),
              child: Padding(
                padding: EdgeInsets.all(16),
                child: Column(
                  children: [
                    Text(
                      'Informations de connexion:',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    SizedBox(height: 10),

                    // Affichage du Project ID
                    _buildInfoRow('Projet ID', DefaultFirebaseOptions.currentPlatform.projectId),

                    // Affichage du App ID
                    _buildInfoRow('App ID', DefaultFirebaseOptions.currentPlatform.appId),

                    // Affichage de la clé API masquée
                    _buildInfoRow('API Key', _maskApiKey(DefaultFirebaseOptions.currentPlatform.apiKey)),
                  ],
                ),
              ),
            ),
            SizedBox(height: 30),

            // Bouton pour continuer vers l'application principale
            ElevatedButton.icon(
              onPressed: () {
                // Navigation future vers l'application complète
                // Navigator.push(context, MaterialPageRoute(builder: (context) => MainApp()));
              },
              icon: Icon(Icons.arrow_forward),
              label: Text('Continuer vers l\'application'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue,
                padding: EdgeInsets.symmetric(horizontal: 30, vertical: 15),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ===============================
  // Méthode utilitaire pour afficher une ligne d'information
  // ===============================
  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Text(
            '$label: ',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          Expanded(
            child: Text(
              value,
              style: TextStyle(fontFamily: 'Monospace'),
              overflow: TextOverflow.ellipsis, // Tronque le texte si trop long
            ),
          ),
        ],
      ),
    );
  }

  // ===============================
  // Méthode pour masquer la clé API (ne montre qu'une partie)
  // ===============================
  String _maskApiKey(String apiKey) {
    if (apiKey.length < 8) return apiKey;
    return '${apiKey.substring(0, 8)}...${apiKey.substring(apiKey.length - 4)}';
  }
}

// ===============================
// Application d’erreur (si Firebase échoue)
// ===============================
class FirebaseErrorApp extends StatelessWidget {
  final String error;

  const FirebaseErrorApp({Key? key, required this.error}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: Scaffold(
        backgroundColor: Colors.red[50],
        appBar: AppBar(
          title: Text('Erreur de Configuration'),
          backgroundColor: Colors.red,
        ),
        body: Padding(
          padding: EdgeInsets.all(20),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Icône d’erreur
              Icon(
                Icons.error_outline,
                size: 80,
                color: Colors.red,
              ),
              SizedBox(height: 20),

              // Message principal
              Text(
                '❌ Erreur de Connexion Firebase',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Colors.red,
                ),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: 20),

              // Détails de l’erreur
              Card(
                color: Colors.white,
                child: Padding(
                  padding: EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Détails de l\'erreur:',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      SizedBox(height: 10),
                      Text(
                        error,
                        style: TextStyle(
                          fontFamily: 'Monospace',
                          color: Colors.red[700],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              SizedBox(height: 30),

              // Liste des points à vérifier
              Text(
                'Veuillez vérifier:',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
              SizedBox(height: 10),
              _buildChecklistItem('google-services.json présent dans android/app/'),
              _buildChecklistItem('Dépendances Firebase dans pubspec.yaml'),
              _buildChecklistItem('Configuration FlutterFire CLI'),
              _buildChecklistItem('Clés API correctes dans firebase_options.dart'),
            ],
          ),
        ),
      ),
    );
  }

  // ===============================
  // Élément visuel pour chaque point de vérification
  // ===============================
  Widget _buildChecklistItem(String text) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 5),
      child: Row(
        children: [
          Icon(Icons.arrow_right, color: Colors.red),
          SizedBox(width: 8),
          Expanded(child: Text(text)),
        ],
      ),
    );
  }
}
