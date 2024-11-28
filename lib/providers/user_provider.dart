import 'package:flutter/material.dart';
import '../api/api_client.dart';
import '../models/user_model.dart';
import '../repositories/file_repo.dart';
import '../repositories/user_repository.dart';
import '../services/api_service.dart';

class UserProvider extends ChangeNotifier {

  final ApiService _apiService = ApiService( UserRepository(ApiClient(),));
  UserModel? _user;
  UserModel? get user => _user;


  // Méthode pour mettre à jour l'utilisateur depuis la réponse API
  void updateUserFromJson(Map<String, dynamic> json) {
    try {
      _user = UserModel.fromJson(json);
      notifyListeners();
    } catch (e) {
      notifyListeners();
    }
  }

  // Méthode pour effacer les données utilisateur
  void clearUser() {
    _user = null;
    notifyListeners();
  }
}
