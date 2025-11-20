import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../controllers/materiel_controller.dart';
import '../models/materiel.dart';
import '../services/notification_service.dart';

class CatalogueView extends StatefulWidget {
  const CatalogueView({Key? key}) : super(key: key);

  @override
  State<CatalogueView> createState() => _CatalogueViewState();
}

class _CatalogueViewState extends State<CatalogueView> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<MaterielController>(context, listen: false).loadMateriels();
    });
  }

  @override
  Widget build(BuildContext context) {
    final materielController = Provider.of<MaterielController>(context);
    final notificationService = NotificationService(context);

    return Column(
      children: [
        // Barre de recherche
        Padding(
          padding: const EdgeInsets.all(16.0),
          child: TextField(
            controller: _searchController,
            decoration: InputDecoration(
              hintText: 'Rechercher du matériel...',
              prefixIcon: const Icon(Icons.search),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            onChanged: (value) {
              materielController.setSearchQuery(value);
            },
          ),
        ),

        // Filtres
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0),
          child: Row(
            children: [
              Expanded(
                child: DropdownButtonFormField<String>(
                  value: materielController.selectedCategory,
                  items: materielController.categories.map((String category) {
                    return DropdownMenuItem(
                      value: category,
                      child: Text(category),
                    );
                  }).toList(),
                  onChanged: (value) {
                    if (value != null) {
                      materielController.setSelectedCategory(value);
                    }
                  },
                  decoration: const InputDecoration(
                    labelText: 'Catégorie',
                    border: OutlineInputBorder(),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: DropdownButtonFormField<String>(
                  value: materielController.selectedSport,
                  items: materielController.sports.map((String sport) {
                    return DropdownMenuItem(
                      value: sport,
                      child: Text(sport),
                    );
                  }).toList(),
                  onChanged: (value) {
                    if (value != null) {
                      materielController.setSelectedSport(value);
                    }
                  },
                  decoration: const InputDecoration(
                    labelText: 'Sport',
                    border: OutlineInputBorder(),
                  ),
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 16),

        // Liste du matériel
        Expanded(
          child: materielController.isLoading
              ? const Center(child: CircularProgressIndicator())
              : materielController.materiels.isEmpty
                  ? const Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.sports_basketball,
                            size: 64,
                            color: Colors.grey,
                          ),
                          SizedBox(height: 16),
                          Text(
                            'Aucun matériel trouvé',
                            style: TextStyle(
                              fontSize: 18,
                              color: Colors.grey,
                            ),
                          ),
                        ],
                      ),
                    )
                  : GridView.builder(
                      padding: const EdgeInsets.all(8),
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        crossAxisSpacing: 8,
                        mainAxisSpacing: 8,
                        childAspectRatio: 0.8,
                      ),
                      itemCount: materielController.materiels.length,
                      itemBuilder: (context, index) {
                        final materiel = materielController.materiels[index];
                        return _buildMaterielCard(materiel, notificationService);
                      },
                    ),
        ),
      ],
    );
  }

  Widget _buildMaterielCard(Materiel materiel, NotificationService notificationService) {
    return Card(
      elevation: 2,
      child: InkWell(
        onTap: () {
          _showMaterielDetails(materiel, notificationService);
        },
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Image
              Container(
                height: 100,
                width: double.infinity,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8),
                  color: Colors.grey[200],
                  image: materiel.imageUrl.isNotEmpty
                      ? DecorationImage(
                          image: NetworkImage(materiel.imageUrl),
                          fit: BoxFit.cover,
                        )
                      : null,
                ),
                child: materiel.imageUrl.isEmpty
                    ? const Icon(
                        Icons.sports,
                        size: 40,
                        color: Colors.grey,
                      )
                    : null,
              ),
              const SizedBox(height: 8),

              // Nom
              Text(
                materiel.nom,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),

              // Catégorie
              Text(
                materiel.categorie,
                style: TextStyle(
                  color: Colors.grey[600],
                  fontSize: 12,
                ),
              ),

              const Spacer(),

              // État et disponibilité
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: _getEtatColor(materiel.etat),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      materiel.etat,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const Spacer(),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: materiel.disponible ? Colors.green : Colors.red,
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      materiel.disponible ? 'Dispo' : 'Indispo',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Color _getEtatColor(String etat) {
    switch (etat) {
      case 'Neuf': return Colors.green;
      case 'Bon': return Colors.blue;
      case 'Usé': return Colors.orange;
      case 'En réparation': return Colors.red;
      default: return Colors.grey;
    }
  }

  void _showMaterielDetails(Materiel materiel, NotificationService notificationService) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(materiel.nom),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                height: 150,
                width: double.infinity,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8),
                  color: Colors.grey[200],
                  image: materiel.imageUrl.isNotEmpty
                      ? DecorationImage(
                          image: NetworkImage(materiel.imageUrl),
                          fit: BoxFit.cover,
                        )
                      : null,
                ),
                child: materiel.imageUrl.isEmpty
                    ? const Icon(
                        Icons.sports,
                        size: 50,
                        color: Colors.grey,
                      )
                    : null,
              ),
              const SizedBox(height: 16),
              Text('Description: ${materiel.description}'),
              const SizedBox(height: 8),
              Text('Catégorie: ${materiel.categorie}'),
              Text('État: ${materiel.etat}'),
              Text('Référence: ${materiel.reference}'),
              const SizedBox(height: 8),
              Text('Sports: ${materiel.sports.join(", ")}'),
              const SizedBox(height: 8),
              Text('Disponible: ${materiel.disponible ? "Oui" : "Non"}'),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Fermer'),
          ),
          if (materiel.disponible)
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
                notificationService.showSuccessNotification(
                  'Réservation',
                  '${materiel.nom} réservé avec succès!',
                );
              },
              child: const Text('Réserver'),
            ),
        ],
      ),
    );
  }
}