import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'product_page.dart';

void main() {
  runApp(const MyApp());
}


class CartService extends GetxService {
  var cartItems = <Map<String, dynamic>>[].obs;
  var orders = <Map<String, dynamic>>[].obs; 

  void addProduct(Map<String, dynamic> product) {
    cartItems.add(product);
    Get.snackbar(
      'Producto agregado',
      '${product["name"]} añadido al carrito',
      snackPosition: SnackPosition.TOP,
      backgroundColor: Colors.green,
      colorText: Colors.white,
      margin: const EdgeInsets.all(10),
      borderRadius: 10,
      duration: const Duration(seconds: 2),
    );
  }

  void removeProduct(int index) {
    cartItems.removeAt(index);
  }

  double get total =>
      cartItems.fold(0.0, (sum, item) => sum + item["price"]);

  int get itemCount => cartItems.length;

  void clearCart() {
    cartItems.clear();
  }

  
  void createOrder(Map<String, dynamic> orderData) {
    orders.add(orderData);
    clearCart();
    
    Get.snackbar(
      '✅ Pedido Creado',
      'Pedido #${orders.length} creado para ${orderData['customerName']} - Total: \$${orderData['total'].toStringAsFixed(0)}',
      snackPosition: SnackPosition.TOP,
      backgroundColor: Colors.green,
      colorText: Colors.white,
      duration: const Duration(seconds: 3),
    );
  }


  List<Map<String, dynamic>> getOrdersByCustomer(String cedula) {
    return orders.where((order) => order['customerId'] == cedula).toList();
  }
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    Get.put(CartService());

    return GetMaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Restaurante GetX',
      theme: ThemeData(
        primaryColor: Colors.amber,
        scaffoldBackgroundColor: Colors.grey.shade100,
        appBarTheme: const AppBarTheme(
          elevation: 0,
          centerTitle: true,
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.amber,
            foregroundColor: Colors.black,
            minimumSize: const Size(double.infinity, 45),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),
      ),
      home: const ProductPage(),
    );
  }
}