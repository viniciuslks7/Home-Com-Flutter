import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_boer/features/auth/data/auth_service.dart';
import 'package:flutter_boer/features/cart/data/shipping_service.dart';
import 'package:flutter_boer/features/products/product.dart';
import 'package:flutter_boer/features/products/product_repository.dart';
import 'package:flutter_boer/features/profile/data/profile_repository.dart';

Product productOf(String id, String name, {double price = 10, String? brand}) =>
    Product(
      id: id,
      name: name,
      description: 'desc $name',
      price: price,
      brand: brand,
      createdAt: null,
      updatedAt: null,
    );

const payloadFixture = ProductFormPayload(
  name: 'Produto',
  brand: 'Marca',
  description: 'Descricao',
  price: 9.9,
);

/// Repositório de produtos falso, sem rede/Firebase, para testes.
class FakeProductRepository extends ProductRepository {
  FakeProductRepository({
    this.products = const [],
    this.throwOnList = false,
    this.throwOnWrite = false,
  });

  List<Product> products;
  bool throwOnList;
  bool throwOnWrite;

  int createCalls = 0;
  int updateCalls = 0;
  int deleteCalls = 0;

  @override
  Future<List<Product>> listProducts() async {
    if (throwOnList) throw StateError('falha de rede');
    return products;
  }

  @override
  Future<void> createProduct(ProductFormPayload payload) async {
    if (throwOnWrite) throw StateError('falha ao criar');
    createCalls++;
  }

  @override
  Future<void> updateProduct(Product product, ProductFormPayload payload) async {
    if (throwOnWrite) throw StateError('falha ao atualizar');
    updateCalls++;
  }

  @override
  Future<void> deleteProduct(Product product) async {
    if (throwOnWrite) throw StateError('falha ao excluir');
    deleteCalls++;
  }
}

/// AuthService falso (implements, sem tocar no Firebase) para testes de UI.
class FakeAuthService implements AuthService {
  @override
  Stream<User?> authStateChanges() => const Stream.empty();

  @override
  User? get currentUser => null;

  @override
  Future<void> signIn({required String email, required String password}) async {}

  @override
  Future<User> register({required String email, required String password}) =>
      throw UnimplementedError();

  @override
  Future<void> updateDisplayName(String name) async {}

  @override
  Future<void> signOut() async {}

  @override
  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {}
}

/// ProfileRepository falso (implements, sem Firestore) para testes de UI.
class FakeProfileRepository implements ProfileRepository {
  @override
  Stream<Map<String, dynamic>> watch(String uid) =>
      Stream.value(const <String, dynamic>{});

  @override
  Future<void> create({
    required String uid,
    required String nome,
    required String telefone,
    required String email,
  }) async {}

  @override
  Future<void> upsert({
    required String uid,
    required String nome,
    required String telefone,
    required String email,
  }) async {}
}

/// ShippingService falso, sem rede, para testes do checkout.
class FakeShippingService implements ShippingService {
  FakeShippingService({this.quoteResult, this.error});

  ShippingQuote? quoteResult;
  ShippingException? error;

  @override
  Future<ShippingQuote> quote(String cep, {required double subtotal}) async {
    if (error != null) throw error!;
    return quoteResult ??
        const ShippingQuote(cost: 15, city: 'Cidade', uf: 'SP', freeShipping: false);
  }
}
