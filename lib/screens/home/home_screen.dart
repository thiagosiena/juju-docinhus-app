import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../services/auth_service.dart';
import '../../services/api_service.dart';
import '../../providers/cart_provider.dart';
import '../cart/cart_screen.dart';
import '../about/about_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final ApiService _apiService = ApiService();
  // Lido uma vez: o getter loga um aviso a cada chamada quando nada foi
  // configurado, e a foto de cada cartão o chamaria de novo.
  late final String _apiBase = _apiService.baseUrl;
  late Future<List<dynamic>> _categoriasFuture;
  String? _categoriaAtivaId;
  final Map<String, Uint8List> _imageCache = {};

  @override
  void initState() {
    super.initState();
    _categoriasFuture = _apiService.getCategorias();
  }

  /// A foto tem URL própria na API (`imagem_url`, relativa). O base64 fica
  /// como reserva para a API antiga e para itens que já estavam no carrinho.
  String? _fonteDaImagem(dynamic produto) {
    final url = produto['imagem_url'];
    if (url is String && url.isNotEmpty) return '$_apiBase$url';
    return produto['imagem_base64'] as String?;
  }

  Widget _buildImagem(String itemId, String? fonte) {
    if (fonte == null || fonte.trim().isEmpty) {
      return const Icon(Icons.image_not_supported, size: 50, color: Colors.grey);
    }

    if (fonte.startsWith('http')) {
      return Image.network(
        fonte,
        fit: BoxFit.cover,
        gaplessPlayback: true,
        errorBuilder: (_, __, ___) => const Icon(Icons.broken_image, size: 50, color: Colors.grey),
      );
    }

    final base64String = fonte;

    if (_imageCache.containsKey(itemId)) {
      return Image.memory(
        _imageCache[itemId]!,
        fit: BoxFit.cover,
        gaplessPlayback: true,
        errorBuilder: (_, __, ___) => const Icon(Icons.broken_image, size: 50, color: Colors.grey),
      );
    }

    try {
      String cleanBase64 = base64String.replaceAll(RegExp(r'\s+'), '');
      int padding = cleanBase64.length % 4;
      if (padding > 0) {
        cleanBase64 += '=' * (4 - padding);
      }

      final bytes = base64Decode(cleanBase64);
      _imageCache[itemId] = bytes;

      return Image.memory(
        bytes,
        fit: BoxFit.cover,
        gaplessPlayback: true,
        errorBuilder: (_, __, ___) => const Icon(Icons.broken_image, size: 50, color: Colors.grey),
      );
    } catch (e) {
      return const Icon(Icons.broken_image, size: 50, color: Colors.grey);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Juju Docinhus'),
        actions: [
          IconButton(
            icon: const Icon(Icons.info_outline),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const AboutScreen()),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.shopping_cart_outlined),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const CartScreen()),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.exit_to_app),
            onPressed: () => context.read<AuthService>().logout(),
          ),
        ],
      ),
      body: FutureBuilder<List<dynamic>>(
        future: _categoriasFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Center(child: Text('Erro: ${snapshot.error}'));
          } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text('Nenhum dado encontrado.'));
          }

          final categorias = snapshot.data!;
          final todosProdutos = categorias.expand((cat) => cat['produtos'] ?? []).toList();
          final produtosFiltrados = _categoriaAtivaId == null
              ? todosProdutos
              : categorias.firstWhere(
                  (c) => c['id'].toString() == _categoriaAtivaId,
                  orElse: () => {'produtos': []},
                )['produtos'] ?? [];

          return Column(
            children: [
              SizedBox(
                height: 60,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        label: Text(
                          'Todos',
                          style: TextStyle(
                            color: _categoriaAtivaId == null ? Colors.white : theme.textTheme.bodyLarge?.color,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        selected: _categoriaAtivaId == null,
                        selectedColor: theme.primaryColor,
                        onSelected: (_) => setState(() => _categoriaAtivaId = null),
                      ),
                    ),
                    ...categorias.map((cat) {
                      final isSelected = _categoriaAtivaId == cat['id'].toString();
                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          label: Text(
                            cat['nome'],
                            style: TextStyle(
                              color: isSelected ? Colors.white : theme.textTheme.bodyLarge?.color,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          selected: isSelected,
                          selectedColor: theme.primaryColor,
                          onSelected: (_) => setState(() => _categoriaAtivaId = cat['id'].toString()),
                        ),
                      );
                    }).toList(),
                  ],
                ),
              ),
              Expanded(
                child: produtosFiltrados.isEmpty
                    ? const Center(child: Text('Nenhum produto nesta categoria.'))
                    : GridView.builder(
                        padding: const EdgeInsets.all(16),
                        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          childAspectRatio: 0.70,
                          crossAxisSpacing: 16,
                          mainAxisSpacing: 16,
                        ),
                        itemCount: produtosFiltrados.length,
                        itemBuilder: (context, index) {
                          final produto = produtosFiltrados[index];
                          return Container(
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(18),
                              boxShadow: const [
                                BoxShadow(
                                  color: Color.fromRGBO(0, 0, 0, 0.05),
                                  blurRadius: 18,
                                  offset: Offset(0, 4),
                                ),
                              ],
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Expanded(
                                  child: ClipRRect(
                                    borderRadius: const BorderRadius.vertical(top: Radius.circular(18)),
                                    child: _buildImagem(
                                      produto['id'].toString(),
                                      _fonteDaImagem(produto),
                                    ),
                                  ),
                                ),
                                Padding(
                                  padding: const EdgeInsets.all(12),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        produto['nome'] ?? 'Produto',
                                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        'R\$ ${produto['preco']?.toStringAsFixed(2).replaceAll('.', ',') ?? '0,00'}',
                                        style: TextStyle(
                                          color: theme.primaryColor,
                                          fontWeight: FontWeight.bold,
                                          fontSize: 16,
                                        ),
                                      ),
                                      const SizedBox(height: 8),
                                      SizedBox(
                                        width: double.infinity,
                                        child: ElevatedButton(
                                          style: ElevatedButton.styleFrom(
                                            padding: const EdgeInsets.symmetric(vertical: 8),
                                            shape: RoundedRectangleBorder(
                                              borderRadius: BorderRadius.circular(14),
                                            ),
                                          ),
                                          onPressed: () {
                                            context.read<CartProvider>().addItem(
                                              produto['id'].toString(),
                                              produto['nome'],
                                              (produto['preco'] as num).toDouble(),
                                              _fonteDaImagem(produto) ?? '',
                                            );
                                            ScaffoldMessenger.of(context).showSnackBar(
                                              SnackBar(
                                                content: Text('${produto['nome']} adicionado ao carrinho!'),
                                                duration: const Duration(seconds: 1),
                                                backgroundColor: theme.primaryColor,
                                              ),
                                            );
                                          },
                                          child: const Text('ADICIONAR', style: TextStyle(fontSize: 12)),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
              ),
            ],
          );
        },
      ),
    );
  }
}