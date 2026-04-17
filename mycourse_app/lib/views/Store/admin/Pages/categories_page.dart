import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';

import '../Utils/colors.dart';
import '../Utils/admin_styles.dart';

import '../config/size_config.dart';
import 'package:mycourse_app/services/categorie_service.dart';
import 'package:mycourse_app/services/rayon_service.dart';

class CategoriesPage extends StatefulWidget {
  const CategoriesPage({super.key});

  @override
  State<CategoriesPage> createState() => _CategoriesPageState();
}

class _CategoriesPageState extends State<CategoriesPage> {
  final CategorieService _categorieService = CategorieService();
  final RayonService _rayonService = RayonService();
  List<Map<String, dynamic>> _categories = [];
  List<Map<String, dynamic>> _rayons = [];
  bool _isLoading = true;
  bool _isCreating = false;
  bool _isUpdating = false;

  // Contrôleurs pour les formulaires
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _editNameController = TextEditingController();
  int? _selectedRayonId;
  int? _selectedEditRayonId;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _editNameController.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    setState(() {
      _isLoading = true;
    });

    final categories = await _categorieService.getCategories();
    final rayons = await _rayonService.getRayons();

    if (mounted) {
      setState(() {
        _categories = categories ?? [];
        _rayons = rayons ?? [];
        _isLoading = false;
      });
    }
  }

  void _showCreateDialog() {
    _nameController.clear();
    _selectedRayonId = null;
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Créer une nouvelle catégorie'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: _nameController,
                decoration: const InputDecoration(
                  labelText: 'Nom de la catégorie',
                  hintText: 'Ex: Pommes',
                  border: OutlineInputBorder(),
                ),
                textCapitalization: TextCapitalization.words,
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<int>(
                value: _selectedRayonId,
                decoration: const InputDecoration(
                  labelText: 'Rayon',
                  border: OutlineInputBorder(),
                ),
                items: _rayons.map((rayon) {
                  return DropdownMenuItem<int>(
                    value: rayon['id'],
                    child: Text(rayon['name'] ?? 'Sans nom'),
                  );
                }).toList(),
                onChanged: (value) {
                  setState(() {
                    _selectedRayonId = value;
                  });
                },
                validator: (value) {
                  if (value == null) {
                    return 'Veuillez sélectionner un rayon';
                  }
                  return null;
                },
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Annuler'),
            ),
            ElevatedButton(
              onPressed: _isCreating ? null : _createCategorie,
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

  Future<void> _createCategorie() async {
    final name = _nameController.text.trim();
    if (name.isEmpty) {
      _showSnackBar('Veuillez saisir un nom pour la catégorie', Colors.red);
      return;
    }

    if (_selectedRayonId == null) {
      _showSnackBar('Veuillez sélectionner un rayon', Colors.red);
      return;
    }

    setState(() {
      _isCreating = true;
    });

    final result =
        await _categorieService.createCategorie(name, _selectedRayonId!);

    if (mounted) {
      setState(() {
        _isCreating = false;
      });

      if (result != null && result['error'] == null) {
        Navigator.of(context).pop();
        _showSnackBar('Catégorie créée avec succès', Colors.green);
        _loadData();
      } else {
        final errorMessage = result?['error'] ?? 'Erreur lors de la création';
        _showSnackBar(errorMessage, Colors.red);
      }
    }
  }

  void _showEditDialog(Map<String, dynamic> categorie) {
    _editNameController.text = categorie['name'] ?? '';
    _selectedEditRayonId = categorie['rayon_id'];
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Modifier la catégorie'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: _editNameController,
                decoration: const InputDecoration(
                  labelText: 'Nom de la catégorie',
                  hintText: 'Ex: Pommes',
                  border: OutlineInputBorder(),
                ),
                textCapitalization: TextCapitalization.words,
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<int>(
                value: _selectedEditRayonId,
                decoration: const InputDecoration(
                  labelText: 'Rayon',
                  border: OutlineInputBorder(),
                ),
                items: _rayons.map((rayon) {
                  return DropdownMenuItem<int>(
                    value: rayon['id'],
                    child: Text(rayon['name'] ?? 'Sans nom'),
                  );
                }).toList(),
                onChanged: (value) {
                  setState(() {
                    _selectedEditRayonId = value;
                  });
                },
                validator: (value) {
                  if (value == null) {
                    return 'Veuillez sélectionner un rayon';
                  }
                  return null;
                },
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Annuler'),
            ),
            ElevatedButton(
              onPressed:
                  _isUpdating ? null : () => _updateCategorie(categorie['id']),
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

  Future<void> _updateCategorie(int categorieId) async {
    final name = _editNameController.text.trim();
    if (name.isEmpty) {
      _showSnackBar('Veuillez saisir un nom pour la catégorie', Colors.red);
      return;
    }

    if (_selectedEditRayonId == null) {
      _showSnackBar('Veuillez sélectionner un rayon', Colors.red);
      return;
    }

    setState(() {
      _isUpdating = true;
    });

    final success = await _categorieService.updateCategorie(
        categorieId, name, _selectedEditRayonId!);

    if (mounted) {
      setState(() {
        _isUpdating = false;
      });

      if (success) {
        Navigator.of(context).pop();
        _showSnackBar('Catégorie modifiée avec succès', Colors.green);
        _loadData();
      } else {
        _showSnackBar('Erreur lors de la modification', Colors.red);
      }
    }
  }

  void _showDeleteDialog(Map<String, dynamic> categorie) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Supprimer la catégorie'),
          content: Text(
            'Êtes-vous sûr de vouloir supprimer la catégorie "${categorie['name']}" ?\n\nCette action est irréversible.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Annuler'),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.of(context).pop();
                _deleteCategorie(categorie['id']);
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

  Future<void> _deleteCategorie(int categorieId) async {
    final success = await _categorieService.deleteCategorie(categorieId);

    if (mounted) {
      if (success) {
        _showSnackBar('Catégorie supprimée avec succès', Colors.green);
        _loadData();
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
                  "Catégories",
                  style: AdminStyles.navTitleStyle.copyWith(
                    fontSize: 20,
                    letterSpacing: -1,
                  ),
                ),
                Text(
                  "Organisez vos produits par catégories",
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
                    label: const Text("Nouvelle Catégorie"),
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

            // Statistiques des catégories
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
                    'Total Catégories',
                    _categories.length.toString(),
                    Iconsax.category,
                    MyAppColor.amberPrimary,
                  ),
                  SizedBox(height: 20),
                  _buildStatItem(
                    'Rayons Utilisés',
                    _categories
                        .map((c) => c['rayon_id'])
                        .toSet()
                        .length
                        .toString(),
                    Iconsax.box,
                    MyAppColor.successColor,
                  ),
                  SizedBox(height: 20),
                  _buildStatItem(
                    'Produits',
                    '0', // À remplacer par le vrai nombre de produits
                    Iconsax.shopping_bag,
                    MyAppColor.infoColor,
                  ),
                ],
              ),
            ),
            SizedBox(height: SizeConfig.blockSizeVertical * 4),

            // Grille des catégories
            if (_isLoading)
              const Center(child: CircularProgressIndicator())
            else if (_categories.isEmpty)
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
                itemCount: _categories.length,
                itemBuilder: (context, index) {
                  return _buildCategorieCard(_categories[index]);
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
            'Aucune catégorie créée',
            style: AdminStyles.headingStyle.copyWith(
              fontSize: 20,
              color: MyAppColor.textSecondary,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            'Commencez par créer votre première catégorie pour organiser vos produits',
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
            label: const Text('Créer une catégorie'),
            style: ElevatedButton.styleFrom(
              backgroundColor: MyAppColor.amberPrimary,
              foregroundColor: Colors.white,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategorieCard(Map<String, dynamic> categorie) {
    final rayon = _rayons.firstWhere(
      (r) => r['id'] == categorie['rayon_id'],
      orElse: () => {'name': 'Rayon inconnu'},
    );

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(16),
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
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // En-tête avec icône et actions
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: MyAppColor.amberPrimary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  _getIconForCategorie(categorie['name']),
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
                      categorie['name'] ?? 'Sans nom',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: MyAppColor.textPrimary,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      rayon['name'] ?? 'Rayon inconnu',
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
                  _handleCategorieAction(value, categorie);
                },
                itemBuilder: (context) => [
                  const PopupMenuItem(
                    value: 'view',
                    child: Row(
                      children: [
                        Icon(Icons.visibility, size: 14),
                        SizedBox(width: 6),
                        Text('Voir produits', style: TextStyle(fontSize: 12)),
                      ],
                    ),
                  ),
                  const PopupMenuItem(
                    value: 'edit',
                    child: Row(
                      children: [
                        Icon(Icons.edit, size: 14),
                        SizedBox(width: 6),
                        Text('Modifier', style: TextStyle(fontSize: 12)),
                      ],
                    ),
                  ),
                  const PopupMenuItem(
                    value: 'delete',
                    child: Row(
                      children: [
                        Icon(Icons.delete, size: 14),
                        SizedBox(width: 6),
                        Text('Supprimer', style: TextStyle(fontSize: 12)),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),

          SizedBox(height: 12),

          // Statut et action
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: MyAppColor.successColor.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  'Active',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    color: MyAppColor.successColor,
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
        ],
      ),
    );
  }

  IconData _getIconForCategorie(String? nom) {
    if (nom == null) return Icons.category;

    switch (nom.toLowerCase()) {
      case 'pommes':
      case 'oranges':
      case 'bananes':
      case 'fruits':
        return Icons.eco;
      case 'lait':
      case 'yaourt':
      case 'fromage':
      case 'produits laitiers':
        return Icons.egg;
      case 'pain':
      case 'biscuits':
      case 'céréales':
        return Icons.grain;
      case 'eau':
      case 'jus':
      case 'sodas':
      case 'boissons':
        return Icons.local_drink;
      case 'viande':
      case 'poisson':
      case 'volaille':
        return Icons.set_meal;
      case 'légumes':
      case 'tomates':
      case 'carottes':
        return Icons.eco;
      default:
        return Icons.category;
    }
  }

  void _handleCategorieAction(String action, Map<String, dynamic> categorie) {
    switch (action) {
      case 'view':
        // Navigation vers les produits de la catégorie
        break;
      case 'edit':
        _showEditDialog(categorie);
        break;
      case 'delete':
        _showDeleteDialog(categorie);
        break;
    }
  }
}
