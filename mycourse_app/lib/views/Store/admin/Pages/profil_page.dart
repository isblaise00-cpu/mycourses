import 'package:flutter/material.dart';
import 'dart:convert';
import 'dart:math' as math;
import '../Utils/colors.dart';
import '../Utils/admin_styles.dart';

import '../config/size_config.dart';
import 'package:mycourse_app/services/shop_service.dart';
import 'package:mycourse_app/services/auth_service.dart';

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
    print('🔍 === INFORMATIONS RETOURNÉES PAR LE SERVEUR ===');
    print('📦 Données complètes: $info');
    if (info != null) {
      print('📋 Nom du responsable: ${info['name']}');
      print('🏪 Nom du magasin: ${info['store_name']}');
      print('📍 Adresse: ${info['address']}');
      print('📞 Téléphone: ${info['phone']}');
      print('📧 Email: ${info['email']}');
      print('📝 Description: ${info['description']}');
      print('🏙️ Ville: ${info['city']}');
      print('📮 Code postal: ${info['postal_code']}');
      print('🕒 Horaires: ${info['opening_hours']}');
      print('📊 Statut: ${info['status']}');
      print('🆔 ID: ${info['id']}');
      print('📅 Date création: ${info['created_at']}');
      print('🔍 === FIN DES INFORMATIONS ===');
    } else {
      print('❌ Aucune information reçue du serveur');
    }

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
                  "Profil du Supermarché",
                  style: AdminStyles.navTitleStyle.copyWith(
                    fontSize: 20,
                    letterSpacing: -1,
                  ),
                ),
                Text(
                  "Gérez les informations de votre établissement",
                  style: AdminStyles.bodySecondaryStyle.copyWith(
                    fontSize: 12,
                  ),
                ),
                SizedBox(height: 20),
              ],
            ),
            SizedBox(height: SizeConfig.blockSizeVertical * 4),

            // Informations du supermarché
            if (isLoading)
              const Center(child: CircularProgressIndicator())
            else if (shopInfo != null)
              Container(
                padding: const EdgeInsets.all(20),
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
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Logo et nom
                    Row(
                      children: [
                        _buildStoreLogo(shopInfo!['logo']?.toString()),
                        SizedBox(width: 20),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                shopInfo!['store_name'] ??
                                    'Nom du magasin non défini',
                                style: AdminStyles.headingStyle.copyWith(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w600,
                                  letterSpacing: -0.5,
                                ),
                              ),
                              SizedBox(height: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 12, vertical: 6),
                                decoration: BoxDecoration(
                                  color: _getStatusColor(shopInfo!['status'])
                                      .withValues(alpha: 0.1),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Text(
                                  _getStatusText(shopInfo!['status']),
                                  style: AdminStyles.bodyStyle.copyWith(
                                      color:
                                          _getStatusColor(shopInfo!['status']),
                                      fontWeight: FontWeight.w600,
                                      fontSize: 10,
                                      letterSpacing: -0.25),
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
                          'Responsable', _responsibleNameController, 'name'),
                      _buildInfoRow(
                          'Nom magasin', _storeNameController, 'store_name'),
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
                          'Horaires', _openingHoursController, 'opening_hours'),
                      _buildInfoRow('Statut', null, 'status', isReadOnly: true),
                      _buildInfoRow('Créé le', null, 'created_at',
                          isReadOnly: true),
                    ]),
                  ],
                ),
              )
            else
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: MyAppColor.cardColor,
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
                  backgroundColor: MyAppColor.amberPrimary,
                  foregroundColor: Colors.white,
                  elevation: 4,
                  shadowColor: MyAppColor.amberPrimary.withValues(alpha: 0.4),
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
                  backgroundColor: MyAppColor.errorColor,
                  foregroundColor: Colors.white,
                  elevation: 4,
                  shadowColor: MyAppColor.errorColor.withValues(alpha: 0.4),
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
          style: AdminStyles.sectionTitleStyle.copyWith(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            letterSpacing: -0.5,
          ),
        ),
        Divider(
          color: MyAppColor.secondary,
          thickness: 1,
        ),
        SizedBox(height: 15),
        ...children,
      ],
    );
  }

  Widget _buildInfoRow(
      String label, TextEditingController? controller, String field,
      {bool isReadOnly = false}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              label,
              style: AdminStyles.bodyStyle.copyWith(
                fontWeight: FontWeight.w400,
                letterSpacing: -0.5,
                fontSize: 14,
                color: MyAppColor.textSecondary,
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
                    style: AdminStyles.bodyStyle.copyWith(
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
                    style: AdminStyles.bodyStyle.copyWith(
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
      String field, bool isReadOnly, TextEditingController? controller) {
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
        return MyAppColor.successColor;
      case 'en_attente':
      case 'pending':
        return MyAppColor.warningColor;
      case 'suspendu':
      case 'suspended':
        return MyAppColor.errorColor;
      default:
        return MyAppColor.textSecondary;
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
  Widget _buildStoreLogo(String? logoData) {
    return Container(
      width: 80,
      height: 80,
      decoration: BoxDecoration(
        color: MyAppColor.amberPrimary.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: MyAppColor.amberPrimary.withValues(alpha: 0.2),
          width: 2,
        ),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(18),
        child: _buildLogoImage(logoData),
      ),
    );
  }

  // Fonction pour construire l'image du logo
  Widget _buildLogoImage(String? logoData) {
    print('🏪 Construction du logo du supermarché...');

    if (logoData == null || logoData.trim().isEmpty) {
      print('❌ Aucun logo disponible - affichage de l\'icône par défaut');
      return Icon(
        Icons.store,
        size: 40,
        color: MyAppColor.amberPrimary,
      );
    }

    print('📊 Logo disponible - Longueur: ${logoData.length} caractères');
    print(
        '🔍 Début des données: ${logoData.substring(0, math.min(50, logoData.length))}...');

    try {
      String base64Data = logoData;

      // Si c'est un data URL, extraire la partie base64
      if (logoData.startsWith('data:image/')) {
        print('🔄 Traitement Data URL détecté...');
        final commaIndex = logoData.indexOf(',');
        if (commaIndex != -1 && commaIndex < logoData.length - 1) {
          base64Data = logoData.substring(commaIndex + 1);
          print(
              '✅ Extraction base64 réussie - Nouvelle longueur: ${base64Data.length}');
        } else {
          print('❌ Format Data URL invalide');
          return _buildDefaultIcon();
        }
      }

      // Nettoyer les données base64
      base64Data = base64Data.trim().replaceAll(RegExp(r'\s+'), '');

      // Corriger le padding si nécessaire
      final remainder = base64Data.length % 4;
      if (remainder != 0) {
        final padding = 4 - remainder;
        base64Data += '=' * padding;
        print('🔧 Padding ajouté: $padding caractères');
      }

      // Décoder les données base64
      final bytes = base64Decode(base64Data);
      print('✅ Décodage réussi: ${bytes.length} bytes');

      return Image.memory(
        bytes,
        fit: BoxFit.cover,
        width: 80,
        height: 80,
        errorBuilder: (context, error, stackTrace) {
          print('❌ Erreur affichage logo: $error');
          return _buildDefaultIcon();
        },
        frameBuilder: (context, child, frame, wasSynchronouslyLoaded) {
          if (wasSynchronouslyLoaded) {
            return child;
          }
          return AnimatedOpacity(
            opacity: frame == null ? 0 : 1,
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeOut,
            child: child,
          );
        },
      );
    } catch (e) {
      print('❌ Erreur lors du traitement du logo: $e');
      return _buildDefaultIcon();
    }
  }

  // Widget d'icône par défaut
  Widget _buildDefaultIcon() {
    return Icon(
      Icons.store,
      size: 40,
      color: MyAppColor.amberPrimary,
    );
  }
}
