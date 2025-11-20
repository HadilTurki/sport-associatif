import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../controllers/auth_controller.dart';
import '../controllers/materiel_controller.dart';
import '../controllers/emprunt_controller.dart';
import '../controllers/evenement_controller.dart';
import '../services/notification_service.dart';

class AdminView extends StatefulWidget {
  const AdminView({Key? key}) : super(key: key);

  @override
  State<AdminView> createState() => _AdminViewState();
}

class _AdminViewState extends State<AdminView> {
  int _selectedTab = 0;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  void _loadData() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<MaterielController>(context, listen: false).loadMateriels();
      Provider.of<EmpruntController>(context, listen: false).loadEmprunts();
      Provider.of<EvenementController>(context, listen: false).loadEvenements();
    });
  }

  @override
  Widget build(BuildContext context) {
    final authController = Provider.of<AuthController>(context);
    final materielController = Provider.of<MaterielController>(context);
    final empruntController = Provider.of<EmpruntController>(context);
    final evenementController = Provider.of<EvenementController>(context);
    final notificationService = NotificationService(context);

    // Vérifier si l'utilisateur est admin
    if (authController.currentMembre?.role != 'admin') {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.admin_panel_settings, size: 64, color: Colors.red),
            SizedBox(height: 16),
            Text(
              'Accès réservé aux administrateurs',
              style: TextStyle(fontSize: 18, color: Colors.red),
            ),
          ],
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Administration'),
        backgroundColor: Colors.purple,
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          // Navigation tabs
          Container(
            color: Colors.grey[100],
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _buildAdminTab('Tableau de bord', 0),
                  _buildAdminTab('Matériel', 1),
                  _buildAdminTab('Emprunts', 2),
                  _buildAdminTab('Événements', 3),
                  _buildAdminTab('Membres', 4),
                ],
              ),
            ),
          ),

          // Contenu
          Expanded(
            child: _selectedTab == 0
                ? _buildDashboard(materielController, empruntController, evenementController)
                : _selectedTab == 1
                    ? _buildMaterielAdmin(materielController, notificationService)
                    : _selectedTab == 2
                        ? _buildEmpruntsAdmin(empruntController)
                        : _selectedTab == 3
                            ? _buildEvenementsAdmin(evenementController)
                            : _buildMembresAdmin(),
          ),
        ],
      ),
    );
  }

  Widget _buildAdminTab(String title, int index) {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: ChoiceChip(
        label: Text(title),
        selected: _selectedTab == index,
        onSelected: (selected) {
          setState(() {
            _selectedTab = index;
          });
        },
      ),
    );
  }

  Widget _buildDashboard(
    MaterielController materielController,
    EmpruntController empruntController,
    EvenementController evenementController,
  ) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Text(
          'Tableau de bord',
          style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 20),

        // Statistiques
        GridView.count(
          shrinkWrap: true,
          crossAxisCount: 2,
          crossAxisSpacing: 16,
          mainAxisSpacing: 16,
          children: [
            _buildStatCard(
              'Matériel total',
              materielController.allMateriels.length.toString(),
              Icons.sports,
              Colors.blue,
            ),
            _buildStatCard(
              'Emprunts en cours',
              empruntController.emprunts.where((e) => e.estEnCours).length.toString(),
              Icons.history,
              Colors.green,
            ),
            _buildStatCard(
              'Emprunts en retard',
              empruntController.emprunts.where((e) => e.estEnRetard).length.toString(),
              Icons.warning,
              Colors.red,
            ),
            _buildStatCard(
              'Événements à venir',
              evenementController.getEvenementsAVenir().length.toString(),
              Icons.event,
              Colors.orange,
            ),
          ],
        ),

        const SizedBox(height: 20),

        // Actions rapides
        const Text(
          'Actions rapides',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 10),
        GridView.count(
          shrinkWrap: true,
          crossAxisCount: 2,
          crossAxisSpacing: 16,
          mainAxisSpacing: 16,
          children: [
            _buildActionCard('Ajouter du matériel', Icons.add, Colors.blue, () {}),
            _buildActionCard('Gérer les emprunts', Icons.history, Colors.green, () {}),
            _buildActionCard('Créer un événement', Icons.event, Colors.orange, () {}),
            _buildActionCard('Voir les rapports', Icons.analytics, Colors.purple, () {}),
          ],
        ),
      ],
    );
  }

  Widget _buildStatCard(String title, String value, IconData icon, Color color) {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 40, color: color),
            const SizedBox(height: 8),
            Text(
              value,
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionCard(String title, IconData icon, Color color, VoidCallback onTap) {
    return Card(
      elevation: 2,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 30, color: color),
              const SizedBox(height: 8),
              Text(
                title,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 12),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMaterielAdmin(MaterielController controller, NotificationService notificationService) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              const Text(
                'Gestion du matériel',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const Spacer(),
              ElevatedButton.icon(
                onPressed: () {
                  notificationService.showInfoNotification(
                    'Ajout de matériel',
                    'Fonctionnalité à implémenter',
                  );
                },
                icon: const Icon(Icons.add),
                label: const Text('Ajouter'),
              ),
            ],
          ),
        ),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.all(8),
            itemCount: controller.allMateriels.length,
            itemBuilder: (context, index) {
              final materiel = controller.allMateriels[index];
              return ListTile(
                leading: const Icon(Icons.sports),
                title: Text(materiel.nom),
                subtitle: Text('${materiel.categorie} - ${materiel.etat}'),
                trailing: Text(materiel.disponible ? 'Disponible' : 'Indisponible'),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildEmpruntsAdmin(EmpruntController controller) {
    return Column(
      children: [
        const Padding(
          padding: EdgeInsets.all(16),
          child: Text(
            'Gestion des emprunts',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
        ),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.all(8),
            itemCount: controller.emprunts.length,
            itemBuilder: (context, index) {
              final emprunt = controller.emprunts[index];
              return ListTile(
                leading: Icon(
                  emprunt.estEnRetard ? Icons.warning : Icons.history,
                  color: emprunt.estEnRetard ? Colors.red : Colors.blue,
                ),
                title: Text('Emprunt #${emprunt.id.substring(0, 8)}'),
                subtitle: Text('Membre: ${emprunt.membreId.substring(0, 8)}'),
                trailing: Text(emprunt.statut),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildEvenementsAdmin(EvenementController controller) {
    return Column(
      children: [
        const Padding(
          padding: EdgeInsets.all(16),
          child: Text(
            'Gestion des événements',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
        ),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.all(8),
            itemCount: controller.evenements.length,
            itemBuilder: (context, index) {
              final evenement = controller.evenements[index];
              return ListTile(
                leading: const Icon(Icons.event),
                title: Text(evenement.titre),
                subtitle: Text('${evenement.type} - ${evenement.participantsIds.length} participants'),
                trailing: Text(evenement.statut),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildMembresAdmin() {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.people, size: 64, color: Colors.grey),
          SizedBox(height: 16),
          Text(
            'Gestion des membres',
            style: TextStyle(fontSize: 18, color: Colors.grey),
          ),
          Text('Fonctionnalité en développement'),
        ],
      ),
    );
  }
}