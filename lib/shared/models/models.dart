// ═══════════════════════════════════════════
// shared/models/models.dart
// Tous les modèles de données BiblioSmart
// ═══════════════════════════════════════════

// ── Utilisateur ──────────────────────────────
class UtilisateurModel {
  final String id;
  final String nom;
  final String prenom;
  final String email;
  final String role;
  final String statut;
  final String? photoUrl;
  final DateTime? dateInscription;

  const UtilisateurModel({
    required this.id, required this.nom, required this.prenom,
    required this.email, required this.role, required this.statut,
    this.photoUrl, this.dateInscription,
  });

  String get nomComplet => '$prenom $nom';
  String get initiales  => '${prenom[0]}${nom[0]}'.toUpperCase();

  factory UtilisateurModel.fromJson(Map<String, dynamic> j) => UtilisateurModel(
    id:              j['id'] ?? '',
    nom:             j['nom'] ?? '',
    prenom:          j['prenom'] ?? '',
    email:           j['email'] ?? '',
    role:            j['role'] ?? 'ETUDIANT',
    statut:          j['statut'] ?? 'ACTIF',
    photoUrl:        j['photo_url'],
    dateInscription: j['date_inscription'] != null
        ? DateTime.tryParse(j['date_inscription']) : null,
  );
}

// ── Etudiant ──────────────────────────────────
class EtudiantModel {
  final int id;
  final String nom, prenom, email, matricule, filiere, niveau, statut;
  final bool peutEmprunter;
  final DateTime? dateExpirationCarte;

  const EtudiantModel({
    required this.id, required this.nom, required this.prenom,
    required this.email, required this.matricule, required this.filiere,
    required this.niveau, required this.statut, required this.peutEmprunter,
    this.dateExpirationCarte,
  });

  String get initiales => '${prenom[0]}${nom[0]}'.toUpperCase();

  factory EtudiantModel.fromJson(Map<String, dynamic> j) => EtudiantModel(
    id:                   j['id'] ?? 0,
    nom:                  j['nom'] ?? '',
    prenom:               j['prenom'] ?? '',
    email:                j['email'] ?? '',
    matricule:            j['matricule'] ?? '',
    filiere:              j['filiere'] ?? '',
    niveau:               j['niveau'] ?? 'L1',
    statut:               j['statut'] ?? 'ACTIF',
    peutEmprunter:        j['peut_emprunter'] ?? false,
    dateExpirationCarte:  j['date_expiration_carte'] != null
        ? DateTime.tryParse(j['date_expiration_carte']) : null,
  );
}

// ── Categorie ─────────────────────────────────
class CategorieModel {
  final String id, nom;
  final int nbLivres;

  const CategorieModel({required this.id, required this.nom, this.nbLivres = 0});

  factory CategorieModel.fromJson(Map<String, dynamic> j) => CategorieModel(
    id: j['id'] ?? '', nom: j['nom'] ?? '', nbLivres: j['nb_livres'] ?? 0,
  );
}

// ── Auteur ────────────────────────────────────
class AuteurModel {
  final String id, nom, prenom;

  const AuteurModel({required this.id, required this.nom, required this.prenom});
  String get nomComplet => '$prenom $nom';

  factory AuteurModel.fromJson(Map<String, dynamic> j) => AuteurModel(
    id: j['id'] ?? '', nom: j['nom'] ?? '', prenom: j['prenom'] ?? '',
  );
}

// ── Livre ─────────────────────────────────────
class LivreModel {
  final String id, titre, isbn;
  final String? editeur, langue, resume, photo, categorieNom;
  final List<AuteurModel> auteurs;
  final int nbDisponibles;
  final bool disponible;

  const LivreModel({
    required this.id, required this.titre, required this.isbn,
    this.editeur, this.langue, this.resume, this.photo,
    this.categorieNom, this.auteurs = const [], this.nbDisponibles = 0,
    this.disponible = false,
  });

  String get auteursStr => auteurs.map((a) => a.nomComplet).join(', ');

  factory LivreModel.fromJson(Map<String, dynamic> j) => LivreModel(
    id:           j['id'] ?? '',
    titre:        j['titre'] ?? '',
    isbn:         j['isbn'] ?? '',
    editeur:      j['editeur'],
    langue:       j['langue'],
    resume:       j['resume'],
    photo:        j['photo'],
    categorieNom: j['categorie_nom'] ?? j['categorie']?['nom'],
    auteurs:      (j['auteurs'] as List? ?? [])
        .map((a) => AuteurModel.fromJson(a)).toList(),
    nbDisponibles: j['nb_disponibles'] ?? 0,
    disponible:    j['disponible'] ?? false,
  );
}

// ── Emprunt ───────────────────────────────────
class EmpruntModel {
  final String id, livreTitre, codeInventaire, statut;
  final String? etudiantNom, etudiantPrenom;
  final DateTime? dateEmprunt, dateRetourPrevue, dateRetourReelle;
  final int nbProlongations;
  final int joursRestants;
  final bool enRetard;

  const EmpruntModel({
    required this.id, required this.livreTitre, required this.codeInventaire,
    required this.statut, this.etudiantNom, this.etudiantPrenom,
    this.dateEmprunt, this.dateRetourPrevue, this.dateRetourReelle,
    this.nbProlongations = 0, this.joursRestants = 0, this.enRetard = false,
  });

  bool get peutProlonger => nbProlongations < 2 && statut == 'EN_COURS';

  factory EmpruntModel.fromJson(Map<String, dynamic> j) => EmpruntModel(
    id:                j['id'] ?? '',
    livreTitre:        j['livre_titre'] ?? '',
    codeInventaire:    j['code_inventaire'] ?? '',
    statut:            j['statut'] ?? '',
    etudiantNom:       j['etudiant_nom'],
    etudiantPrenom:    j['etudiant_prenom'],
    dateEmprunt:       j['date_emprunt'] != null ? DateTime.tryParse(j['date_emprunt']) : null,
    dateRetourPrevue:  j['date_retour_prevue'] != null ? DateTime.tryParse(j['date_retour_prevue']) : null,
    dateRetourReelle:  j['date_retour_reelle'] != null ? DateTime.tryParse(j['date_retour_reelle']) : null,
    nbProlongations:   j['nb_prolongations'] ?? 0,
    joursRestants:     j['jours_restants'] ?? 0,
    enRetard:          j['en_retard'] ?? false,
  );
}

// ── Reservation ───────────────────────────────
class ReservationModel {
  final String id, livreTitre, statut;
  final int priorite;
  final int? positionFile;
  final bool estExpiree;
  final DateTime? dateReservation, dateExpiration, dateConfirmation;

  const ReservationModel({
    required this.id, required this.livreTitre, required this.statut,
    required this.priorite, this.positionFile, this.estExpiree = false,
    this.dateReservation, this.dateExpiration, this.dateConfirmation,
  });

  String get prioriteLabel => priorite == 3 ? 'Urgente' : priorite == 2 ? 'Haute' : 'Normale';

  factory ReservationModel.fromJson(Map<String, dynamic> j) => ReservationModel(
    id:                j['id'] ?? '',
    livreTitre:        j['livre_titre'] ?? '',
    statut:            j['statut'] ?? '',
    priorite:          j['priorite'] ?? 1,
    positionFile:      j['position_file'],
    estExpiree:        j['est_expiree'] ?? false,
    dateReservation:   j['date_reservation'] != null ? DateTime.tryParse(j['date_reservation']) : null,
    dateExpiration:    j['date_expiration'] != null ? DateTime.tryParse(j['date_expiration']) : null,
    dateConfirmation:  j['date_confirmation'] != null ? DateTime.tryParse(j['date_confirmation']) : null,
  );
}

// ── Penalite ──────────────────────────────────
class PenaliteModel {
  final String id, type, statut;
  final double montant;
  final String? livreTitre, details;
  final DateTime? datePenalite;

  const PenaliteModel({
    required this.id, required this.type, required this.statut,
    required this.montant, this.livreTitre, this.details, this.datePenalite,
  });

  factory PenaliteModel.fromJson(Map<String, dynamic> j) => PenaliteModel(
    id:          j['id'] ?? '',
    type:        j['type'] ?? '',
    statut:      j['statut'] ?? '',
    montant:     double.tryParse(j['montant']?.toString() ?? '0') ?? 0,
    livreTitre:  j['livre_titre'],
    details:     j['details'],
    datePenalite: j['date_penalite'] != null ? DateTime.tryParse(j['date_penalite']) : null,
  );
}

// ── Notification ──────────────────────────────
class NotificationModel {
  final String id, type, contenu, canal;
  final bool lu;
  final DateTime? dateEnvoi;

  const NotificationModel({
    required this.id, required this.type, required this.contenu,
    required this.canal, required this.lu, this.dateEnvoi,
  });

  String get emoji {
    switch (type) {
      case 'EMPRUNT_CONFIRME':      return '📗';
      case 'RETOUR_CONFIRME':       return '↩️';
      case 'RESERVATION_CONFIRMEE': return '🔖';
      case 'RESERVATION_DISPONIBLE':return '✅';
      case 'PENALITE':              return '⚠️';
      case 'RETARD':                return '🔴';
      case 'RAPPEL_RETOUR':         return '⏰';
      default:                      return '🔔';
    }
  }

  factory NotificationModel.fromJson(Map<String, dynamic> j) => NotificationModel(
    id:       j['id'] ?? '',
    type:     j['type'] ?? '',
    contenu:  j['contenu'] ?? '',
    canal:    j['canal'] ?? 'IN_APP',
    lu:       j['lu'] ?? false,
    dateEnvoi: j['date_envoi'] != null ? DateTime.tryParse(j['date_envoi']) : null,
  );
}

// ── Recommandation ────────────────────────────
class RecommandationModel {
  final String id, livreTitre, livreIsbn, raison;
  final double score;
  final String? categorieNom, livrePhoto;
  final bool disponible;

  const RecommandationModel({
    required this.id, required this.livreTitre, required this.livreIsbn,
    required this.raison, required this.score, this.categorieNom,
    this.livrePhoto, this.disponible = false,
  });

  int get scorePct => (score * 100).round();

  factory RecommandationModel.fromJson(Map<String, dynamic> j) => RecommandationModel(
    id:           j['id'] ?? '',
    livreTitre:   j['livre_titre'] ?? '',
    livreIsbn:    j['livre_isbn'] ?? '',
    raison:       j['raison'] ?? '',
    score:        double.tryParse(j['score']?.toString() ?? '0') ?? 0,
    categorieNom: j['categorie_nom'],
    livrePhoto:   j['livre_photo'],
    disponible:   j['disponible'] ?? false,
  );
}