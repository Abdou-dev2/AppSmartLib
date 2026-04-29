/// Constantes globales de l'application BiblioSmart
class AppConstants {
  AppConstants._();

  // ── API ──
  static const String baseUrl      = 'http://10.0.2.2:8000'; // Android emulator
  // static const String baseUrl   = 'http://localhost:8000'; // iOS simulator
  static const String apiPrefix    = '/api';
  static const int    connectTimeout = 10000; // ms
  static const int    receiveTimeout = 15000; // ms

  // ── Auth ──
  static const String tokenKey        = 'access_token';
  static const String refreshTokenKey = 'refresh_token';
  static const String userRoleKey     = 'user_role';
  static const String userIdKey       = 'user_id';
  static const String userNomKey      = 'user_nom';
  static const String userPrenomKey   = 'user_prenom';

  // ── Règles métier ──
  static const int maxEmprunts        = 3;
  static const int dureeEmpruntJours  = 14;
  static const int maxProlongations   = 2;
  static const int prolongationJours  = 7;
  static const int tarifRetardDA      = 10;
  static const int expirationReservH  = 48;

  // ── Pagination ──
  static const int pageSize = 20;

  // ── Endpoints Auth ──
  static const String loginEndpoint           = '$apiPrefix/auth/connexion/';
  static const String logoutEndpoint          = '$apiPrefix/auth/deconnexion/';
  static const String registerEndpoint        = '$apiPrefix/auth/inscription/';
  static const String refreshEndpoint         = '$apiPrefix/auth/token/refresh/';
  static const String profileEndpoint         = '$apiPrefix/auth/profil/';
  static const String studentProfileEndpoint  = '$apiPrefix/auth/etudiant/profil/';
  static const String changePasswordEndpoint  = '$apiPrefix/auth/changer-mot-de-passe/';

  // ── Endpoints Books ──
  static const String livresEndpoint          = '$apiPrefix/books/';
  static const String categoriesEndpoint      = '$apiPrefix/books/categories/';

  // ── Endpoints Loans ──
  static const String emprunterEndpoint       = '$apiPrefix/loans/emprunter/';
  static const String retournerEndpoint       = '$apiPrefix/loans/retourner/';
  static const String mesEmpruntsEndpoint     = '$apiPrefix/loans/mes-emprunts/';
  static const String mesPenalitesEndpoint    = '$apiPrefix/loans/mes-penalites/';
  static const String loansBase               = '$apiPrefix/loans/';// ── Endpoints Loans (scanner) ──
  static const String demanderRetourEndpoint = '$apiPrefix/loans/demander-retour/';
  // ── Endpoints historique emprunt──
  static const String historiqueEmpruntsEndpoint = '$apiPrefix/loans/historique/';


  // ── Endpoints Reservations ──
  static const String reserverEndpoint        = '$apiPrefix/reservations/reserver/';
  static const String mesReservationsEndpoint = '$apiPrefix/reservations/mes-reservations/';
  static const String reservationsBase = '$apiPrefix/reservations/';
  static const String annulerReservationEndpoint = '$apiPrefix/reservations/';  // dynamic, add id + '/annuler/'

  // ── Endpoints Notifications ──
  static const String notificationsEndpoint = '$apiPrefix/notifications/';   // pour GET list
  static const String markOneReadEndpoint = '$apiPrefix/notifications/';   // mais c'est dynamique -> on construit l'URL
  static const String markAllReadEndpoint = '$apiPrefix/notifications/tout-lire/';

  // ── Endpoints Recommendations ──
  static const String recommendationsEndpoint = '$apiPrefix/recommendations/';


}