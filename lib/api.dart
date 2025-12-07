import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

// class ProductDetail extends ConsumerStatefulWidget {
//   final String productId;
//   const ProductDetail({required this.productId, super.key});

//   @override
//   ConsumerState<ProductDetail> createState() => _ProductDetailState();
// }

// class _ProductDetailState extends ConsumerState<ProductDetail> {
//   @override
//   Widget build(BuildContext context) {
//     return Text("ID: ${widget.productId}");
//   }
// }

final fetchProductsProvider =
    FutureProvider<List<Map<String, dynamic>>>((ref) async {
  final response = await http
      .get(Uri.parse("https://fakestoreapi.com/products"))
      .timeout(Duration(seconds: 10));

  if (response.statusCode == 200) {
    return List<Map<String, dynamic>>.from(jsonDecode(response.body));
  } else {
    throw Exception("Failed to load products");
  }
});

final fetchProductDetailProvider =
    FutureProvider.family<Map<String, dynamic>, int>((ref, id) async {
  final response = await http
      .get(Uri.parse("https://fakestoreapi.com/products/$id"))
      .timeout(Duration(seconds: 10));

  if (response.statusCode == 200) {
    return jsonDecode(response.body);
  } else {
    throw Exception("Failed to load product");
  }
});

class ProductListPage extends ConsumerWidget {
  const ProductListPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final productsAsync = ref.watch(fetchProductsProvider);

    return Scaffold(
      appBar: AppBar(title: Text("Products")),
      body: productsAsync.when(
        data: (products) => ListView.builder(
          itemCount: products.length,
          itemBuilder: (context, index) {
            final p = products[index];

            return ListTile(
              leading: Image.network(p['image'], width: 40, height: 40),
              title: Text(p['title']),
              subtitle: Text("\$${p['price']}"),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => ProductDetail(productId: p['id']),
                  ),
                );
              },
            );
          },
        ),
        loading: () => Center(child: CircularProgressIndicator()),
        error: (err, stack) => Center(child: Text("Error: $err")),
      ),
    );
  }
}

class ProductDetail extends ConsumerWidget {
  final int productId;
  const ProductDetail({required this.productId, super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final detailAsync = ref.watch(fetchProductDetailProvider(productId));

    return Scaffold(
      appBar: AppBar(title: Text("Product Detail")),
      body: detailAsync.when(
        data: (product) => Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Image.network(
                  product['image'],
                  height: 200,
                ),
              ),
              SizedBox(height: 20),
              Text(
                product['title'],
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 10),
              Text(
                "\$${product['price']}",
                style: TextStyle(fontSize: 20, color: Colors.green),
              ),
              SizedBox(height: 10),
              Text(product['description']),
            ],
          ),
        ),
        loading: () => Center(child: CircularProgressIndicator()),
        error: (error, stack) => Center(child: Text("Error: $error")),
      ),
    );
  }
}



// class ProductDetail extends ConsumerWidget {
//   final int productId;
//   const ProductDetail({required this.productId, super.key});

//   @override
//   Widget build(BuildContext context, WidgetRef ref) {
//     final productDetailAsyncValue =
//         ref.watch(fetchProductDetailProvider(productId));

//     return productDetailAsyncValue.when(
//       data: (product) => Text("Product Title: ${product['title']}"),
//       loading: () => CircularProgressIndicator(),
//       error: (error, stack) => Text("Error: $error"),
//     );
//   }
// }

// class ApiService {
//   // Simulate fetching product detail
//   final productDetailProvider =
//     FutureProvider.family<Map<String, dynamic>, int>((ref, id) async {
//   final response =
//       await http.get(Uri.parse("https://fakestoreapi.com/products/$id")).timeout(Duration(seconds: 10));

//   if (response.statusCode == 200) {
//     return jsonDecode(response.body);
//   } else {
//     throw Exception("Failed to load product");
//   }
// });

// }

// class _ProductDetail extends ConsumerStatefulWidget {
//   final String productId;
//   const _ProductDetail({required this.productId, super.key});

//   @override
//   ConsumerState<_ProductDetail> createState() => _ProductDetailState();
// }

// class _ProductDetailState extends ConsumerState<_ProductDetail> {
//   @override
//   Widget build(BuildContext context) {
//     return Text("ID: ${widget.productId}");
//   }
// }