import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../controllers/evenement_controller.dart';
import '../models/evenement.dart';

class EvenementView extends StatefulWidget {
  const EvenementView({Key? key}) : super(key: key);

  @override
  State<EvenementView> createState() => _EvenementViewState();
}

class _EvenementViewState extends State<EvenementView> {
  final TextEditingController _searchController = TextEditingController();
  int _selectedFilter = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<EvenementController>(context, listen: false).loadEvenements();
    });
  }

  @override
  Widget build(BuildContext context) {
    final evenementController = Provider.of<EvenementController>(context);

    return Column(
      children: [
        // Barre de recherche
        Padding(
          padding: const EdgeInsets.all(16.0),
          child: TextField(
            controller: _searchController,
            decoration: InputDecoration(
              hintText: 'Rechercher un événement...',
              prefixIcon: const Icon(Icons.search),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            onChanged: (value) {
              evenementController.setSearchQuery(value);
            },
          ),
        ),

        // Filtres
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0),
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _buildFilterChip('Tous', 0),
                _buildFilterChip('À venir', 1),
                _buildFilterChip('En cours', 2),
                _buildFilterChip('Passés', 3),
              ],
            ),
          ),
        ),

        const SizedBox(height: 16),

        // Liste des événements
        Expanded(
          child: evenementController.isLoading
              ? const Center(child: CircularProgressIndicator())
              : _buildEvenementList(evenementController),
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

  Widget _buildEvenementList(EvenementController controller) {
    List<Evenement> evenementsFiltres;

    switch (_selectedFilter) {
      case 1:
        evenementsFiltres = controller.getEvenementsAVenir();
        break;
      case 2:
        evenementsFiltres = controller.getEvenementsEnCours();
        break;
      case 3:
        evenementsFiltres = controller.getEvenementsPasses();
        break;
      default:
        evenementsFiltres = controller.evenements;
    }

    if (evenementsFiltres.isEmpty) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.event,
              size: 64,
              color: Colors.grey,
            ),
            SizedBox(height: 16),
            Text(
              'Aucun événement trouvé',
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
      itemCount: evenementsFiltres.length,
      itemBuilder: (context, index) {
        final evenement = evenementsFiltres[index];
        return _buildEvenementCard(evenement, context);
      },
    );
  }

  Widget _buildEvenementCard(Evenement evenement, BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8),
      child: ListTile(
        leading: Container(
          width: 50,
          height: 50,
          decoration: BoxDecoration(
            color: Colors.blue[50],
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(
            Icons.event,
            color: Colors.blue[700],
          ),
        ),
        title: Text(
          evenement.titre,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 4),
            Text('${_formatDate(evenement.dateDebut)} - ${evenement.lieu}'),
            const SizedBox(height: 4),
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: _getStatusColor(evenement.statut),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    evenement.statut,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Text('${evenement.participantsIds.length}/${evenement.placesMax}'),
              ],
            ),
          ],
        ),
        trailing: const Icon(Icons.chevron_right),
        onTap: () {
          _showEvenementDetails(context, evenement);
        },
      ),
    );
  }

  Color _getStatusColor(String statut) {
    switch (statut) {
      case 'Planifié': return Colors.blue;
      case 'Confirmé': return Colors.green;
      case 'En cours': return Colors.orange;
      case 'Terminé': return Colors.grey;
      case 'Annulé': return Colors.red;
      default: return Colors.blue;
    }
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }

  void _showEvenementDetails(BuildContext context, Evenement evenement) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(evenement.titre),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(evenement.description),
              const SizedBox(height: 16),
              Text('Lieu: ${evenement.lieu}'),
              Text('Date: ${_formatDate(evenement.dateDebut)}'),
              Text('Type: ${evenement.type}'),
              Text('Participants: ${evenement.participantsIds.length}/${evenement.placesMax}'),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Fermer'),
          ),
        ],
      ),
    );
  }
}