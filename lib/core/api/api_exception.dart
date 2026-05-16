class ApiException implements Exception {
  final String message;
  final int? statusCode;

  ApiException(this.message, {this.statusCode});

  @override
  String toString() => message;

  factory ApiException.fromDioError(dynamic error, int? statusCode) {
    String message;
    if (statusCode == 401) {
      message = 'Non autorisé. Veuillez vous reconnecter.';
    } else if (statusCode == 403) {
      message = 'Accès refusé. Permissions insuffisantes.';
    } else if (statusCode == 404) {
      message = 'Ressource introuvable.';
    } else if (statusCode == 400) {
      message = 'Données invalides.';
    } else if (statusCode == 500) {
      message = 'Erreur serveur. Réessayez plus tard.';
    } else {
      message = 'Une erreur est survenue. Vérifiez votre connexion.';
    }
    return ApiException(message, statusCode: statusCode);
  }
}