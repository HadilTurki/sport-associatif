import 'package:flutter_bloc/flutter_bloc.dart';

// États
abstract class MaterielState {}

class MaterielInitial extends MaterielState {}

class MaterielLoading extends MaterielState {}

class MaterielLoaded extends MaterielState {
  final List<Map<String, dynamic>> materiels;
  MaterielLoaded(this.materiels);
}

class MaterielError extends MaterielState {
  final String message;
  MaterielError(this.message);
}

// Cubit
class MaterielCubit extends Cubit<MaterielState> {
  MaterielCubit() : super(MaterielInitial());

  Future<void> loadMateriels() async {
    emit(MaterielLoading());
    try {
      await Future.delayed(const Duration(seconds: 1));
      
      final materiels = [
        {
          'id': '1',
          'nom': 'Ballon de football',
          'categorie': 'Football',
          'etat': 'Disponible',
          'reference': 'F001',
        },
        {
          'id': '2', 
          'nom': 'Raquette de tennis',
          'categorie': 'Tennis', 
          'etat': 'Disponible',
          'reference': 'T001',
        },
        {
          'id': '3', 
          'nom': 'Ballon de basket',
          'categorie': 'Basketball', 
          'etat': 'Emprunté',
          'reference': 'B001',
        },
      ];
      
      emit(MaterielLoaded(materiels));
    } catch (e) {
      emit(MaterielError('Erreur chargement: $e'));
    }
  }
}