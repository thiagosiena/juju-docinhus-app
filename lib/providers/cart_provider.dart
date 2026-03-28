import 'package:flutter/material.dart';

class CartItem {
  final String id;
  final String nome;
  final double preco;
  int quantidade;
  final String imagem;

  CartItem({
    required this.id,
    required this.nome,
    required this.preco,
    this.quantidade = 1,
    required this.imagem,
  });
}

class CartProvider extends ChangeNotifier {
  final Map<String, CartItem> _items = {};

  Map<String, CartItem> get items => _items;

  int get itemCount => _items.length;

  double get totalAmount {
    var total = 0.0;
    _items.forEach((key, cartItem) {
      total += cartItem.preco * cartItem.quantidade;
    });
    return total;
  }

  void addItem(String productId, String nome, double preco, String imagem) {
    if (_items.containsKey(productId)) {
      _items.update(
        productId,
        (existingCartItem) => CartItem(
          id: existingCartItem.id,
          nome: existingCartItem.nome,
          preco: existingCartItem.preco,
          quantidade: existingCartItem.quantidade + 1,
          imagem: existingCartItem.imagem,
        ),
      );
    } else {
      _items.putIfAbsent(
        productId,
        () => CartItem(
          id: productId,
          nome: nome,
          preco: preco,
          imagem: imagem,
        ),
      );
    }
    notifyListeners();
  }

  void removeItem(String productId) {
    _items.remove(productId);
    notifyListeners();
  }

  void updateQuantity(String productId, int newQuantity) {
    if (!_items.containsKey(productId)) return;

    if (newQuantity <= 0) {
      removeItem(productId);
    } else {
      _items.update(
        productId,
        (existing) => CartItem(
          id: existing.id,
          nome: existing.nome,
          preco: existing.preco,
          quantidade: newQuantity,
          imagem: existing.imagem,
        ),
      );
      notifyListeners();
    }
  }

  void clear() {
    _items.clear();
    notifyListeners();
  }
}