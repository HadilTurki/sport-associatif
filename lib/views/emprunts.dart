import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../controllers/emprunt_controller.dart';
import '../controllers/auth_controller.dart';
import '../services/notification_service.dart';

class EmpruntView extends StatefulWidget {
  const EmpruntView({Key? key}) : super(key: key);

  @override
  State<EmpruntView> createState() => _EmpruntViewState();
}

class _EmpruntViewState extends State<EmpruntView> {
  int _selectedFilter = 0;

  @override
  void initState() {
    super.initState();
    _loadEmprunts();
  }

  void _loadEmprunts() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final authController = Provider.of<AuthController>(context, listen: false);
      final empruntController = Provider.of<EmpruntController>(context, listen: false);
      
      if (authController.currentMembre != null) {
        empruntController.loadEmpruntsByMembre(authController.currentMembre!.uid);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final empruntController = Provider.of<EmpruntController>(context);

    return Column(
      children: [
        // En-tête
        Container(
          padding: const EdgeInsets.all(16),
          color: Colors.blue[50],
          child: const Row(
            children: [
              Icon(Icons.history, size: 24, color: Colors.blue),
              SizedBox(width: 12),
              Text(
                'Mes emprunts',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),

        // Filtres
        Padding(
          padding: const EdgeInsets.all(16),
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _buildFilterChip('Tous', 0),
                _buildFilterChip('En cours', 1),
                _buildFilterChip('En retard', 2),
                _buildFilterChip('Terminés', 3),
              ],
            ),
          ),
        ),

        // Liste des emprunts
        Expanded(
          child: empruntController.isLoading
              ? const Center(child: CircularProgressIndicator())
              : _buildEmpruntList(empruntController),
        ),
      ],
    );
  }

  Widget _buildFilterChip(String label, int index) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text(label),
        selected: _selectedFilter == index,
        onSelected: (selected) {
          setState(() {
            _selectedFilter = index;
          });
        },
      ),
    );
  }

  Widget _buildEmpruntList(EmpruntController controller) {
    List empruntsFiltres;

    switch (_selectedFilter) {
      case 1:
        empruntsFiltres = controller.emprunts.where((e) => e.statut == 'En cours').toList();
        break;
      case 2:
        empruntsFiltres = controller.emprunts.where((e) => e.statut == 'En retard').toList();
        break;
      case 3:
        empruntsFiltres = controller.emprunts.where((e) => e.statut == 'Retourné').toList();
        break;
      default:
        empruntsFiltres = controller.emprunts;
    }

    if (empruntsFiltres.isEmpty) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.inventory_2,
              size: 64,
              color: Colors.grey,
            ),
            SizedBox(height: 16),
            Text(
              'Aucun emprunt trouvé',
              style: TextStyle(
                fontSize: 18,
                color: Colors.grey,
              ),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(8),
      itemCount: empruntsFiltres.length,
      itemBuilder: (context, index) {
        final emprunt = empruntsFiltres[index];
        return _buildEmpruntItem(emprunt);
      },
    );
  }

  Widget _buildEmpruntItem(emprunt) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
      child: ListTile(
        leading: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: _getStatusColor(emprunt.statut),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Icon(
            _getStatusIcon(emprunt.statut),
            color: Colors.white,
            size: 20,
          ),
        ),
        title: Text(
          'Matériel: ${emprunt.materielId.substring(0, 8)}...',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 4),
            Text('Emprunté le: ${_formatDate(emprunt.dateEmprunt)}'),
            Text('Retour prévu: ${_formatDate(emprunt.dateRetourPrevue)}'),
            if (emprunt.statut == 'En retard')
              const Text(
                'EN RETARD',
                style: TextStyle(
                  color: Colors.red,
                  fontWeight: FontWeight.bold,
                ),
              ),
          ],
        ),
      ),
    );
  }

  Color _getStatusColor(String statut) {
    switch (statut) {
      case 'En cours': return Colors.blue;
      case 'En retard': return Colors.red;
      case 'Retourné': return Colors.green;
      case 'Annulé': return Colors.grey;
      default: return Colors.orange;
    }
  }

  IconData _getStatusIcon(String statut) {
    switch (statut) {
      case 'En cours': return Icons.timer;
      case 'En retard': return Icons.warning;
      case 'Retourné': return Icons.check_circle;
      case 'Annulé': return Icons.cancel;
      default: return Icons.pending;
    }
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }
}