import 'package:flutter/material.dart';
import 'package:mycourses_admin_shop/services/auth_service.dart';
import 'package:mycourses_admin_shop/services/shop_service.dart';
import 'dart:convert';
import 'dart:math' as math;

import 'package:mycourses_admin_shop/utils/constants.dart';

class ProfilPage extends StatefulWidget {
  const ProfilPage({super.key});

  @override
  State<ProfilPage> createState() => _ProfilPageState();
}

class _ProfilPageState extends State<ProfilPage> {
  bool isEditing = false;
  bool isLoading = true;

  final ShopService _shopService = ShopService();
  final AuthService _authService = AuthService();

  Map<String, dynamic>? shopInfo;

  // Contrôleurs pour l'édition
  final TextEditingController _responsibleNameController =
      TextEditingController();
  final TextEditingController _storeNameController = TextEditingController();
  final TextEditingController _addressController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  final TextEditingController _openingHoursController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadShopInfo();
  }

  Future<void> _loadShopInfo() async {
    final info = await _shopService.getProfile();

    // 🔍 Affichage des informations de retour du serveur

    if (info != null) {
    } else {}

    if (mounted) {
      setState(() {
        shopInfo = info;
        isLoading = false;
      });
    }

    if (info != null) {
      _responsibleNameController.text = info['name'] ?? '';
      _storeNameController.text = info['store_name'] ?? '';
      _addressController.text = info['adresse'] ?? '';
      _phoneController.text = info['phone'] ?? '';
      _emailController.text = info['email'] ?? '';
      _descriptionController.text = info['description'] ?? '';
      _openingHoursController.text =
          info['opening_hours'] ?? 'Lun-Ven: 7h30-20h, Sam-Dim: 8h-17h';
    }
  }

  Future<void> _saveProfile() async {
    if (shopInfo == null) return;

    final success = await _shopService.updateProfile(
      name: _responsibleNameController.text,
      address: _addressController.text,
      phone: _phoneController.text,
      email: _emailController.text.isNotEmpty ? _emailController.text : null,
      description: _descriptionController.text.isNotEmpty
          ? _descriptionController.text
          : null,
      openingHours: _openingHoursController.text.isNotEmpty
          ? _openingHoursController.text
          : null,
      storeName: _storeNameController.text.isNotEmpty
          ? _storeNameController.text
          : null,
    );

    if (success) {
      if (mounted) {
        setState(() {
          isEditing = false;
        });
      }
      _loadShopInfo(); // Recharger les données
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Profil mis à jour avec succès'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Erreur lors de la mise à jour'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  void _showLogoutDialog() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Déconnexion'),
          content: const Text('Êtes-vous sûr de vouloir vous déconnecter ?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Annuler'),
            ),
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                _authService.signOutShop(context: context);
              },
              child: const Text('Déconnexion'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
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
                  "Profil du Supermarché",
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w400,
                    letterSpacing: -0.5,
                  ),
                ),
                Text(
                  "Gérez les informations de votre établissement",
                  style: TextStyle(fontSize: 12, color: Colors.grey.shade700),
                ),
                SizedBox(height: 20),
              ],
            ),
            SizedBox(height: 30),

            // Informations du supermarché
            if (isLoading)
              Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CircularProgressIndicator(
                      color: Colors.amber.shade900,
                      strokeWidth: 3,
                    ),
                    SizedBox(height: 20),
                    Text(
                      'Chargement du profil...',
                      style: TextStyle(
                        fontSize: 16,
                        color: Colors.grey.shade600,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    SizedBox(height: 10),
                    Text(
                      'Récupération des informations du magasin',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey.shade500,
                      ),
                    ),
                  ],
                ),
              )
            else if (shopInfo != null)
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      blurRadius: 10,
                      offset: const Offset(0, 5),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Logo et nom
                    Row(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(20),
                          child: Image.network(
                            '${Constants.uri}/images/${shopInfo!['profile_photo_path'].replaceAll('uploads/images/', '')}',
                            fit: BoxFit.cover,
                            width: 100,
                            height: 100,
                          ),
                        ),
                        SizedBox(width: 20),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                shopInfo!['store_name'] ??
                                    'Nom du magasin non défini',
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w600,
                                  letterSpacing: -0.5,
                                ),
                              ),
                              SizedBox(height: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 6,
                                ),
                                decoration: BoxDecoration(
                                  color: _getStatusColor(
                                    shopInfo!['status'],
                                  ).withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Text(
                                  _getStatusText(shopInfo!['status']),
                                  style: TextStyle(
                                    color: _getStatusColor(shopInfo!['status']),
                                    fontWeight: FontWeight.w600,
                                    fontSize: 10,
                                    letterSpacing: -0.25,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 30),

                    // Informations détaillées
                    _buildInfoSection('Informations générales', [
                      _buildInfoRow(
                        'Responsable',
                        _responsibleNameController,
                        'name',
                      ),
                      _buildInfoRow(
                        'Nom magasin',
                        _storeNameController,
                        'store_name',
                      ),
                      _buildInfoRow('Téléphone', _phoneController, 'phone'),
                      _buildInfoRow('Email', _emailController, 'email'),
                    ]),

                    SizedBox(height: 20),

                    _buildInfoSection('Localisation', [
                      _buildInfoRow('Adresse', _addressController, 'adresse'),
                      _buildInfoRow('Ville', null, 'ville', isReadOnly: true),
                    ]),

                    SizedBox(height: 20),

                    _buildInfoSection('Informations commerciales', [
                      _buildInfoRow(
                        'Horaires',
                        _openingHoursController,
                        'opening_hours',
                      ),
                      _buildInfoRow('Statut', null, 'status', isReadOnly: true),
                      _buildInfoRow(
                        'Créé le',
                        null,
                        'created_at',
                        isReadOnly: true,
                      ),
                    ]),
                  ],
                ),
              )
            else
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Center(
                  child: Text('Aucune information disponible'),
                ),
              ),

            // Boutons en bas de page
            SizedBox(height: 30),

            // Bouton Modifier/Sauvegarder
            SizedBox(
              width: double.infinity,
              height: 56,
              child: ElevatedButton.icon(
                onPressed: () {
                  if (isEditing) {
                    _saveProfile();
                  } else {
                    if (mounted) {
                      setState(() {
                        isEditing = true;
                      });
                    }
                  }
                },
                icon: Icon(isEditing ? Icons.save : Icons.edit),
                label: Text(isEditing ? "Sauvegarder" : "Modifier le profil"),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.amber,
                  foregroundColor: Colors.white,
                  elevation: 4,
                  shadowColor: Colors.amber.withOpacity(0.4),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
              ),
            ),

            SizedBox(height: 16),

            // Bouton Déconnexion
            SizedBox(
              width: double.infinity,
              height: 56,
              child: ElevatedButton.icon(
                onPressed: _showLogoutDialog,
                icon: const Icon(Icons.logout),
                label: const Text("Se déconnecter"),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red,
                  foregroundColor: Colors.white,
                  elevation: 4,
                  shadowColor: Colors.red.withOpacity(0.4),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoSection(String title, List<Widget> children) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            letterSpacing: -0.5,
          ),
        ),
        Divider(color: Colors.grey, thickness: 1),
        SizedBox(height: 15),
        ...children,
      ],
    );
  }

  Widget _buildInfoRow(
    String label,
    TextEditingController? controller,
    String field, {
    bool isReadOnly = false,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              label,
              style: TextStyle(
                fontWeight: FontWeight.w400,
                letterSpacing: -0.5,
                fontSize: 14,
                color: Colors.grey[600],
              ),
              overflow: TextOverflow.ellipsis,
              maxLines: 1,
            ),
          ),
          SizedBox(width: 15),
          Expanded(
            child: isEditing && !isReadOnly
                ? TextField(
                    controller: controller,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      letterSpacing: -0.5,
                    ),
                    decoration: InputDecoration(
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                    ),
                  )
                : Text(
                    _getDisplayValue(field, isReadOnly, controller),
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      letterSpacing: -0.5,
                    ),
                    overflow: TextOverflow.ellipsis,
                    maxLines: 1,
                  ),
          ),
        ],
      ),
    );
  }

  String _getDisplayValue(
    String field,
    bool isReadOnly,
    TextEditingController? controller,
  ) {
    if (isReadOnly) {
      switch (field) {
        case 'ville':
          return 'Ouagadougou';
        case 'status':
          return _getStatusText(shopInfo?[field]);
        case 'created_at':
          final date = shopInfo?[field];
          if (date != null) {
            try {
              final dateTime = DateTime.parse(date.toString());
              return '${dateTime.day}/${dateTime.month}/${dateTime.year}';
            } catch (e) {
              return 'Non défini';
            }
          }
          return 'Non défini';
        default:
          return shopInfo?[field]?.toString() ?? 'Non défini';
      }
    } else {
      return controller?.text.isNotEmpty == true
          ? controller!.text
          : 'Non défini';
    }
  }

  Color _getStatusColor(String? status) {
    switch (status) {
      case 'verifier':
      case 'active':
        return Colors.green;
      case 'en_attente':
      case 'pending':
        return Colors.orange;
      case 'suspendu':
      case 'suspended':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  String _getStatusText(String? status) {
    switch (status) {
      case 'verifier':
        return 'Vérifié';
      case 'active':
        return 'Actif';
      case 'en_attente':
        return 'En attente';
      case 'pending':
        return 'En attente';
      case 'suspendu':
        return 'Suspendu';
      case 'suspended':
        return 'Suspendu';
      default:
        return 'Inconnu';
    }
  }

  // Fonction pour construire le widget du logo du supermarché
}
