import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import '../Utils/colors.dart';
import '../Utils/admin_styles.dart';

import '../config/size_config.dart';
import 'package:mycourse_app/services/rayon_service.dart';
import 'package:mycourse_app/services/categorie_service.dart';

class RayonsPage extends StatefulWidget {
  const RayonsPage({super.key});

  @override
  State<RayonsPage> createState() => _RayonsPageState();
}

class _RayonsPageState extends State<RayonsPage> {
  final RayonService _rayonService = RayonService();
  final CategorieService _categorieService = CategorieService();
  List<Map<String, dynamic>> _rayons = [];
  Map<int, int> _categoriesCountByRayon = {};
  bool _isLoading = true;
  bool _isCreating = false;
  bool _isUpdating = false;

  // Contrôleurs pour les formulaires
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _editNameController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadRayons();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _editNameController.dispose();
    super.dispose();
  }

  Future<void> _loadRayons() async {
    setState(() {
      _isLoading = true;
    });

    final rayons = await _rayonService.getRayons();
    final categoriesCount = await _categorieService.getCategoriesCountByRayon();

    if (mounted) {
      setState(() {
        _rayons = rayons ?? [];
        _categoriesCountByRayon = categoriesCount;
        _isLoading = false;
      });
    }
  }

  void _showCreateDialog() {
    _nameController.clear();
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Créer un nouveau rayon'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: _nameController,
                decoration: const InputDecoration(
                  labelText: 'Nom du rayon',
                  hintText: 'Ex: Fruits et Légumes',
                  border: OutlineInputBorder(),
                ),
                textCapitalization: TextCapitalization.words,
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Annuler'),
            ),
            ElevatedButton(
              onPressed: _isCreating ? null : _createRayon,
              child: _isCreating
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text('Créer'),
            ),
          ],
        );
      },
    );
  }

  Future<void> _createRayon() async {
    final name = _nameController.text.trim();
    if (name.isEmpty) {
      _showSnackBar('Veuillez saisir un nom pour le rayon', Colors.red);
      return;
    }

    setState(() {
      _isCreating = true;
    });

    final result = await _rayonService.createRayon(name);

    if (mounted) {
      setState(() {
        _isCreating = false;
      });

      if (result != null && result['error'] == null) {
        Navigator.of(context).pop();
        _showSnackBar('Rayon créé avec succès', Colors.green);
        _loadRayons();
      } else {
        final errorMessage = result?['error'] ?? 'Erreur lors de la création';
        _showSnackBar(errorMessage, Colors.red);
      }
    }
  }

  void _showEditDialog(Map<String, dynamic> rayon) {
    _editNameController.text = rayon['name'] ?? '';
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Modifier le rayon'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: _editNameController,
                decoration: const InputDecoration(
                  labelText: 'Nom du rayon',
                  hintText: 'Ex: Fruits et Légumes',
                  border: OutlineInputBorder(),
                ),
                textCapitalization: TextCapitalization.words,
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Annuler'),
            ),
            ElevatedButton(
              onPressed: _isUpdating ? null : () => _updateRayon(rayon['id']),
              child: _isUpdating
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text('Modifier'),
            ),
          ],
        );
      },
    );
  }

  Future<void> _updateRayon(int rayonId) async {
    final name = _editNameController.text.trim();
    if (name.isEmpty) {
      _showSnackBar('Veuillez saisir un nom pour le rayon', Colors.red);
      return;
    }

    setState(() {
      _isUpdating = true;
    });

    final success = await _rayonService.updateRayon(rayonId, name);

    if (mounted) {
      setState(() {
        _isUpdating = false;
      });

      if (success) {
        Navigator.of(context).pop();
        _showSnackBar('Rayon modifié avec succès', Colors.green);
        _loadRayons();
      } else {
        _showSnackBar('Erreur lors de la modification', Colors.red);
      }
    }
  }

  void _showDeleteDialog(Map<String, dynamic> rayon) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Supprimer le rayon'),
          content: Text(
            'Êtes-vous sûr de vouloir supprimer le rayon "${rayon['name']}" ?\n\nCette action est irréversible.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Annuler'),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.of(context).pop();
                _deleteRayon(rayon['id']);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
              ),
              child: const Text('Supprimer'),
            ),
          ],
        );
      },
    );
  }

  Future<void> _deleteRayon(int rayonId) async {
    final success = await _rayonService.deleteRayon(rayonId);

    if (mounted) {
      if (success) {
        _showSnackBar('Rayon supprimé avec succès', Colors.green);
        _loadRayons();
      } else {
        _showSnackBar('Erreur lors de la suppression', Colors.red);
      }
    }
  }

  void _showSnackBar(String message, Color color) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: color,
          duration: const Duration(seconds: 3),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    SizeConfig().init(context);
    return SafeArea(
      child: SingleChildScrollView(
        padding: EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Rayons",
                  style: AdminStyles.navTitleStyle.copyWith(
                    fontSize: 20,
                    letterSpacing: -1,
                  ),
                ),
                Text(
                  "Organisez vos produits par rayons",
                  style: AdminStyles.bodySecondaryStyle.copyWith(
                    fontSize: 12,
                    letterSpacing: -0.5,
                  ),
                ),
                SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: _showCreateDialog,
                    icon: const Icon(Icons.add),
                    label: const Text("Nouveau Rayon"),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: MyAppColor.amberPrimary,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 20, vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),
              ],
            ),

            SizedBox(height: SizeConfig.blockSizeVertical * 4),

            // Statistiques des rayons
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: MyAppColor.cardColor,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.grey.withValues(alpha: 0.1),
                    blurRadius: 10,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
              child: Column(
                children: [
                  _buildStatItem(
                    'Total Rayons',
                    _rayons.length.toString(),
                    Iconsax.category,
                    MyAppColor.amberPrimary,
                  ),
                  SizedBox(height: 20),
                  _buildStatItem(
                    'Rayons Actifs',
                    _rayons
                        .where((r) => r['status'] != 'inactive')
                        .length
                        .toString(),
                    Iconsax.tick_circle,
                    MyAppColor.successColor,
                  ),
                  SizedBox(height: 20),
                  _buildStatItem(
                    'Total Catégories',
                    _categoriesCountByRayon.values
                        .fold(0, (sum, count) => sum + count)
                        .toString(),
                    Iconsax.box,
                    MyAppColor.infoColor,
                  ),
                ],
              ),
            ),
            SizedBox(height: SizeConfig.blockSizeVertical * 4),

            // Grille des rayons
            if (_isLoading)
              const Center(child: CircularProgressIndicator())
            else if (_rayons.isEmpty)
              _buildEmptyState()
            else
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 1,
                  crossAxisSpacing: 20,
                  mainAxisSpacing: 20,
                  childAspectRatio: 2.5,
                ),
                itemCount: _rayons.length,
                itemBuilder: (context, index) {
                  return _buildRayonCard(_rayons[index]);
                },
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatItem(
      String title, String value, IconData icon, Color color) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: color, size: 24),
        ),
        const SizedBox(width: 15),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              value,
              style: AdminStyles.headingStyle.copyWith(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                letterSpacing: -0.5,
              ),
            ),
            Text(
              title,
              style: AdminStyles.bodySecondaryStyle.copyWith(
                fontSize: 12,
                letterSpacing: -0.5,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildEmptyState() {
    return Container(
      padding: const EdgeInsets.all(40),
      decoration: BoxDecoration(
        color: MyAppColor.cardColor,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        children: [
          Icon(
            Icons.category_outlined,
            size: 80,
            color: MyAppColor.textSecondary.withValues(alpha: 0.5),
          ),
          const SizedBox(height: 20),
          Text(
            'Aucun rayon créé',
            style: AdminStyles.headingStyle.copyWith(
              fontSize: 20,
              color: MyAppColor.textSecondary,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            'Commencez par créer votre premier rayon pour organiser vos produits',
            style: AdminStyles.bodySecondaryStyle.copyWith(
              fontSize: 14,
              color: MyAppColor.textSecondary,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 20),
          ElevatedButton.icon(
            onPressed: _showCreateDialog,
            icon: const Icon(Icons.add),
            label: const Text('Créer un rayon'),
            style: ElevatedButton.styleFrom(
              backgroundColor: MyAppColor.amberPrimary,
              foregroundColor: Colors.white,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRayonCard(Map<String, dynamic> rayon) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: MyAppColor.cardColor,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withValues(alpha: 0.08),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        children: [
          // Header du rayon
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: MyAppColor.amberPrimary.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(
                    _getIconForRayon(rayon['name']),
                    color: MyAppColor.amberPrimary,
                    size: 18,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        rayon['name'] ?? 'Sans nom',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: MyAppColor.textPrimary,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      Text(
                        '${_categoriesCountByRayon[rayon['id']] ?? 0} catégorie${(_categoriesCountByRayon[rayon['id']] ?? 0) > 1 ? 's' : ''}',
                        style: TextStyle(
                          fontSize: 10,
                          color: MyAppColor.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                PopupMenuButton<String>(
                  icon: Icon(Icons.more_vert,
                      color: MyAppColor.textSecondary, size: 18),
                  onSelected: (value) {
                    _handleRayonAction(value, rayon);
                  },
                  itemBuilder: (context) => [
                    const PopupMenuItem(
                      value: 'view',
                      child: Row(
                        children: [
                          Icon(Icons.visibility, size: 16),
                          SizedBox(width: 8),
                          Text('Voir catégories'),
                        ],
                      ),
                    ),
                    const PopupMenuItem(
                      value: 'edit',
                      child: Row(
                        children: [
                          Icon(Icons.edit, size: 16),
                          SizedBox(width: 8),
                          Text('Modifier'),
                        ],
                      ),
                    ),
                    const PopupMenuItem(
                      value: 'delete',
                      child: Row(
                        children: [
                          Icon(Icons.delete, size: 16),
                          SizedBox(width: 8),
                          Text('Supprimer'),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // Statut et action
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: Row(
              children: [
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color:
                        _getStatusColor(rayon['status']).withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    _getStatusText(rayon['status']),
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                      color: _getStatusColor(rayon['status']),
                    ),
                  ),
                ),
                const Spacer(),
                Icon(
                  Icons.arrow_forward_ios,
                  color: MyAppColor.textSecondary,
                  size: 12,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  IconData _getIconForRayon(String? nom) {
    if (nom == null) return Icons.category;

    switch (nom.toLowerCase()) {
      case 'alimentation':
        return Icons.restaurant;
      case 'boissons':
        return Icons.local_drink;
      case 'hygiène':
        return Icons.cleaning_services;
      case 'entretien':
        return Icons.home;
      case 'fruits et légumes':
      case 'fruits':
      case 'légumes':
        return Icons.eco;
      case 'viandes':
      case 'poissons':
        return Icons.set_meal;
      case 'produits laitiers':
        return Icons.egg;
      default:
        return Icons.category;
    }
  }

  void _handleRayonAction(String action, Map<String, dynamic> rayon) {
    switch (action) {
      case 'view':
        // Navigation vers les catégories du rayon
        break;
      case 'edit':
        _showEditDialog(rayon);
        break;
      case 'delete':
        _showDeleteDialog(rayon);
        break;
    }
  }

  Color _getStatusColor(String? status) {
    switch (status) {
      case 'active':
        return MyAppColor.successColor;
      case 'inactive':
        return MyAppColor.errorColor;
      default:
        return MyAppColor.textSecondary;
    }
  }

  String _getStatusText(String? status) {
    switch (status) {
      case 'active':
        return 'Actif';
      case 'inactive':
        return 'Inactif';
      default:
        return 'Inconnu';
    }
  }
}
