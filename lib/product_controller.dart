import 'dart:convert';

import 'package:class_3/models/product_model.dart';
import 'package:class_3/utils/urls.dart';
import 'package:http/http.dart' as http;

class ProductController {
  List<Data> products = [];
  bool isLoading = true;

  ///fetch product api call
  Future fetchProduct() async {
    final response = await http.get(Uri.parse(Urls.readProduct));
    if (response.statusCode == 200) {
      isLoading = false;
      final data = jsonDecode(response.body);

      ProductModel model = ProductModel.fromJson(data);
      products = model.data ?? [];
    }
  }

  /// Create Product api call
  Future<bool> createProduct(Data data) async {
    final response = await http.post(
      Uri.parse(Urls.createProduct),
      headers: {
        'Content-Type': 'application/json'
      },
      body: jsonEncode({
        "ProductName": data.productName,
        "ProductCode": DateTime.now().microsecondsSinceEpoch,
        "Img": data.img,
        "Qty": data.qty,
        "UnitPrice": data.unitPrice,
        "TotalPrice": data.totalPrice,
      }),
    );
    print(response.body);
    if (response.statusCode == 200) {
      return true;
    } else {
      return false;
    }
  }
  /// Update Product api call
  Future<bool> updateProduct(Data data) async {
    final response = await http.post(
      Uri.parse(Urls.updateProduct(data.sId.toString())),
      headers: {
        'Content-Type': 'application/json',
      },
      body: jsonEncode({
        "ProductId": data.sId,
        "ProductName": data.productName,
        "ProductCode": data.productCode,
        "Img": data.img,
        "Qty": data.qty,
        "UnitPrice": data.unitPrice,
        "TotalPrice": data.totalPrice,
      }),
    );

    print("UPDATE RESPONSE: ${response.body}");

    return response.statusCode == 200;
  }





  /// Delete Product api call
  Future<bool> deleteProduct(String ProductId) async {
    final response = await http.get(Uri.parse(Urls.deleteProduct(ProductId)));
    print(Urls.deleteProduct(ProductId));
    if (response.statusCode == 200) {
      return true;
    } else {
      return false;
    }
  }
}
