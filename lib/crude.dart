import 'dart:convert';

import 'package:class_3/models/product_model.dart';
import 'package:class_3/product_controller.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class CRUD extends StatefulWidget {
  const CRUD({super.key});

  @override
  State<CRUD> createState() => _CRUDState();
}

class _CRUDState extends State<CRUD> {
  ProductController productController = ProductController();

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    fetchData();
  }

  ///Fetch Product Data
  Future fetchData() async {
    await productController.fetchProduct();
    if (mounted) setState(() {});
  }

  /// Add Product Dialog
  productDialog({Data? product}) {
    bool isEdit = product != null;

    TextEditingController productNameController = TextEditingController(
      text: product?.productName ?? '',
    );
    TextEditingController productImgController = TextEditingController(
      text: product?.img ?? '',
    );
    TextEditingController productQtyController = TextEditingController(
      text: product?.qty?.toString() ?? '',
    );
    TextEditingController productUnitPriceController = TextEditingController(
      text: product?.unitPrice?.toString() ?? '',
    );
    TextEditingController productTotalPriceController = TextEditingController(
      text: product?.totalPrice?.toString() ?? '',
    );

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(isEdit ? 'Update Product' : 'Add Product'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: productNameController,
                decoration: InputDecoration(labelText: 'Name'),
              ),
              SizedBox(height: 10),
              TextField(
                controller: productImgController,
                decoration: InputDecoration(labelText: 'Image'),
              ),
              SizedBox(height: 10),
              TextField(
                controller: productQtyController,
                decoration: InputDecoration(labelText: 'Qty'),
              ),
              SizedBox(height: 10),
              TextField(
                controller: productUnitPriceController,
                decoration: InputDecoration(labelText: 'Unit Price'),
              ),
              SizedBox(height: 10),
              TextField(
                controller: productTotalPriceController,
                decoration: InputDecoration(labelText: 'Total Price'),
              ),
              SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  TextButton(
                    onPressed: () {
                      Navigator.pop(context);
                    },
                    child: Text(
                      'Cancel',
                      style: TextStyle(color: Colors.deepPurple),
                    ),
                  ),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.deepPurple,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    onPressed: () async {
                      Data data = Data(
                        sId: product?.sId, // keep for update
                        productName: productNameController.text,
                        img: productImgController.text,
                        qty: int.parse(productQtyController.text),
                        unitPrice: int.parse(productUnitPriceController.text),
                        totalPrice: int.parse(productTotalPriceController.text),
                        productCode: product?.productCode, // keep original code
                      );

                      if (isEdit) {
                        await productController.updateProduct(data);
                      } else {
                        await productController.createProduct(data);
                      }

                      await fetchData();
                      Navigator.pop(context);
                    },
                    child: Text(isEdit ? 'Update' : 'Save'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          "API Call",
          style: TextStyle(
            color: Colors.white,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
        backgroundColor: Colors.deepPurple,
      ),
      body: productController.isLoading
          ? Center(child: CircularProgressIndicator())
          : GridView.builder(
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 10,
                childAspectRatio: 0.8,
              ),
              itemCount: productController.products.length,
              itemBuilder: (context, index) {
                final item = productController.products[index];
                return Card(
                  child: Container(
                    child: Column(
                      children: [
                        SizedBox(
                          height: 140,
                          child: Image.network(item.img.toString()),
                        ),
                        Text(
                          item.productName.toString(),
                          style: TextStyle(
                            fontSize: 19,
                            color: Colors.black,
                            fontWeight: FontWeight.bold,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                        Text(
                          'Price: \$${item.unitPrice} / QTY: ${item.qty} ',
                          style: TextStyle(
                            fontSize: 15,
                            color: Colors.black,
                            fontWeight: FontWeight.bold,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: [
                            IconButton(
                              onPressed: () {
                                productDialog(
                                  product: productController.products[index],
                                );
                              },
                              icon: Icon(Icons.edit, color: Colors.blue),
                            ),
                            IconButton(
                              onPressed: () async {
                                await productController
                                    .deleteProduct(item.sId.toString())
                                    .then((value) async {
                                      if (value) {
                                        await fetchData();
                                        ScaffoldMessenger.of(
                                          context,
                                        ).showSnackBar(
                                          SnackBar(
                                            content: Text('Product Deleted'),
                                          ),
                                        );
                                      } else {
                                        ScaffoldMessenger.of(
                                          context,
                                        ).showSnackBar(
                                          SnackBar(
                                            content: Text('Something Wrong..!'),
                                          ),
                                        );
                                      }
                                    });
                              },
                              icon: Icon(Icons.delete, color: Colors.red),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.deepPurple,
        onPressed: () {
          productDialog();
        },
        child: Icon(Icons.add, color: Colors.white, size: 32),
      ),
    );
  }
}
