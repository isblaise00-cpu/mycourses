// lib/widgets/product_card.dart
import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import 'package:mycourses_admin_shop/components/error_icon_widget.dart';
import 'package:mycourses_admin_shop/models/produit.dart';
import 'package:mycourses_admin_shop/utils/constants.dart';
import 'package:mycourses_admin_shop/utils/price_formatter.dart';
import 'package:mycourses_admin_shop/views/products/modifier_produit_page.dart';

class ProductCard extends StatelessWidget {
  final Produit produit;
  final VoidCallback onRefresh;

  const ProductCard({
    required this.produit,
    required this.onRefresh,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final imageData = produit.photoUrl ?? produit.imgPath;

    return GestureDetector(
      onTap: () => _navigateToEditProduct(context),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.grey.shade300,
              blurRadius: 10,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Stack(
          children: [
            Column(
              children: [
                Expanded(
                  flex: 2,
                  child: ClipRRect(
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(20),
                    ),
                    child: imageData != null
                        ? Image.network(
                            '${Constants.uri}/images/${imageData.replaceAll('uploads/images/', '')}',
                            fit: BoxFit.cover,
                          )
                        : ErrorIconWidget(),
                  ),
                ),
                Expanded(
                  flex: 2,
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Text(
                          produit.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            letterSpacing: -0.5,
                            fontWeight: FontWeight.w500,
                            fontSize: 14,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Stock : ${produit.stock}',
                          style: TextStyle(
                            color: produit.stock > 0
                                ? Colors.green
                                : Colors.red,
                            fontSize: 12,
                          ),
                        ),
                        SizedBox(height: 10),
                        Text(
                          produit.isSolde && produit.newPrice != null
                              ? formatPriceWithSale(
                                  produit.price,
                                  newPrice: produit.newPrice,
                                )
                              : formatPrice(produit.price),
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 12,
                            color: Colors.amber.shade900,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            // Bouton d'édition
            Positioned(
              top: 8,
              right: 8,
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.black,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      blurRadius: 4,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: IconButton(
                  onPressed: () => _navigateToEditProduct(context),
                  icon: Icon(Iconsax.edit_2, size: 16, color: Colors.white),
                  padding: const EdgeInsets.all(8),
                  constraints: const BoxConstraints(
                    minWidth: 32,
                    minHeight: 32,
                  ),
                ),
              ),
            ),
            // Badge de solde si applicable
            if (produit.isSolde)
              Positioned(
                top: 8,
                left: 8,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.red,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Text(
                    'SOLDE',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Future<void> _navigateToEditProduct(BuildContext context) async {
    final result = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (context) => ModifierProduitPage(produit: produit),
      ),
    );

    if (result == true) {
      onRefresh();
    }
  }
}
