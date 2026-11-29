import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/product_provider.dart';

class ProductListScreen extends StatefulWidget {
  const ProductListScreen({super.key});

  @override
  State<ProductListScreen> createState() => _ProductListScreenState();
}

class _ProductListScreenState extends State<ProductListScreen> {
  @override
  void initState() {
    super.initState();
    // on attend la fin du 1er affichage avant de charger
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ProductProvider>().loadProducts();
    });
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ProductProvider>();

    return Scaffold(
      appBar: AppBar(
        title: Text('Produits (${provider.products.length})'),
      ),
      body: _buildBody(provider),
    );
  }

  Widget _buildBody(ProductProvider provider) {
    switch (provider.status) {
      case LoadStatus.loading:
        return const Center(child: CircularProgressIndicator());

      case LoadStatus.error:
        return Center(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.error_outline, size: 48, color: Colors.red),
                const SizedBox(height: 8),
                Text(
                  provider.errorMessage ?? 'Erreur inconnue',
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () => context.read<ProductProvider>().loadProducts(),
                  child: const Text('Réessayer'),
                ),
              ],
            ),
          ),
        );

      case LoadStatus.success:
        return Column(
          children: [
            // ── Ex. 6 : recherche ──
            Padding(
              padding: const EdgeInsets.all(12),
              child: TextField(
                decoration: const InputDecoration(
                  labelText: 'Rechercher un produit',
                  prefixIcon: Icon(Icons.search),
                  border: OutlineInputBorder(),
                ),
                onChanged: (value) =>
                    context.read<ProductProvider>().setQuery(value),
              ),
            ),

            // ── Ex. 5 : filtre par catégorie ──
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Row(
                children: [
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: const Text('Toutes'),
                      selected: provider.selectedCategory == null,
                      onSelected: (_) =>
                          context.read<ProductProvider>().setCategory(null),
                    ),
                  ),
                  for (final c in provider.categories)
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        label: Text(c),
                        selected: provider.selectedCategory == c,
                        onSelected: (_) =>
                            context.read<ProductProvider>().setCategory(c),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 8),

            // ── Liste filtrée ──
            Expanded(
              child: provider.filtered.isEmpty
                  ? const Center(child: Text('Aucun produit trouvé'))
                  : ListView.builder(
                itemCount: provider.filtered.length,
                itemBuilder: (context, index) {
                  final p = provider.filtered[index];
                  return Card(
                    margin: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 6),
                    child: ListTile(
                      leading: CircleAvatar(child: Text(p.name[0])),
                      title: Text(p.name),
                      subtitle: Text('${p.category} • ${p.description}'),
                      trailing: Text('${p.price} MAD'),
                    ),
                  );
                },
              ),
            ),
          ],
        );
    }
  }
}