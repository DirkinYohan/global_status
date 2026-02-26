import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'main.dart';
import 'cart_page.dart';

class OrderFormPage extends StatelessWidget {
  final TextEditingController tableController = TextEditingController();
  final TextEditingController nameController = TextEditingController();
  final TextEditingController cedulaController = TextEditingController();

  OrderFormPage({super.key});

  @override
  Widget build(BuildContext context) {
    final cart = Get.find<CartService>();

    return Scaffold(
      appBar: AppBar(
        title: const Text("📝 Nuevo Pedido"),
        backgroundColor: Colors.amber,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
         
            Center(
              child: Container(
                width: 100,
                height: 100,
                decoration: BoxDecoration(
                  color: Colors.amber.shade100,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.receipt_long,
                  size: 50,
                  color: Colors.amber,
                ),
              ),
            ),
            const SizedBox(height: 30),
            
            
            const Text(
              "Datos del Cliente",
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 20),

   
            _buildTextField(
              controller: tableController,
              label: "Número de Mesa",
              icon: Icons.table_restaurant,
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 15),

        
            _buildTextField(
              controller: nameController,
              label: "Nombre del Cliente",
              icon: Icons.person,
            ),
            const SizedBox(height: 15),

     
            _buildTextField(
              controller: cedulaController,
              label: "Número de Cédula",
              icon: Icons.credit_card,
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 30),

          
            Obx(() => cart.cartItems.isEmpty
                ? Container()
                : _buildOrderSummary(cart)),
            
            const SizedBox(height: 20),

            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Get.back(),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 15),
                      side: const BorderSide(color: Colors.amber),
                    ),
                    child: const Text(
                      "Cancelar",
                      style: TextStyle(fontSize: 16),
                    ),
                  ),
                ),
                const SizedBox(width: 15),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () => _createOrder(context, cart),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 15),
                    ),
                    child: const Text(
                      "Crear Pedido",
                      style: TextStyle(fontSize: 16),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    TextInputType? keyboardType,
  }) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, color: Colors.amber),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Colors.amber, width: 2),
        ),
      ),
    );
  }

  Widget _buildOrderSummary(CartService cart) {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.amber.shade50,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.amber.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "Resumen del Pedido:",
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 10),
          ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: cart.cartItems.length,
            itemBuilder: (context, index) {
              final item = cart.cartItems[index];
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        item["name"],
                        style: const TextStyle(fontSize: 14),
                      ),
                    ),
                    Text(
                      "\$${item["price"].toStringAsFixed(0)}",
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
          const Divider(),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                "Total:",
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                "\$${cart.total.toStringAsFixed(0)}",
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.green,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _createOrder(BuildContext context, CartService cart) {
    
    if (tableController.text.isEmpty ||
        nameController.text.isEmpty ||
        cedulaController.text.isEmpty) {
      Get.snackbar(
        'Error',
        'Por favor complete todos los campos',
        snackPosition: SnackPosition.TOP,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      return;
    }

    if (cart.cartItems.isEmpty) {
      Get.snackbar(
        'Error',
        'El carrito está vacío',
        snackPosition: SnackPosition.TOP,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      return;
    }

    // GUARDAR LOS VALORES ANTES DE CREAR EL PEDIDO
    double totalPedido = cart.total;
    String mesa = tableController.text;
    String nombre = nameController.text;
    String cedula = cedulaController.text;
    List<Map<String, dynamic>> itemsPedido = List.from(cart.cartItems);

    // Crear el objeto del pedido
    Map<String, dynamic> newOrder = {
      'id': DateTime.now().millisecondsSinceEpoch,
      'tableNumber': int.parse(tableController.text),
      'customerName': nombre,
      'customerId': cedula,
      'items': itemsPedido,
      'total': totalPedido,
      'date': DateTime.now(),
      'status': 'Pendiente',
    };

    
    cart.createOrder(newOrder);


    tableController.clear();
    nameController.clear();
    cedulaController.clear();

 
    Get.dialog(
      AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        title: const Text("✅ Pedido Creado"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("Mesa: $mesa"),
            Text("Cliente: $nombre"),
            Text("Cédula: $cedula"),
            const SizedBox(height: 10),
            Text("Productos: ${itemsPedido.length}"),
            const SizedBox(height: 5),
            const Divider(),
            Text(
              "Total: \$${totalPedido.toStringAsFixed(0)}",
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.green,
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Get.back(); 
              Get.back(); 
              Get.back(); 
            },
            child: const Text(
              "Aceptar",
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }
}