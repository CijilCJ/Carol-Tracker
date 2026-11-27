import 'package:carol_tracker/core/dummey.dart';
import 'package:flutter/material.dart';

class HomePage extends StatelessWidget {
 const HomePage({super.key});
  
  @override
  Widget build(BuildContext context) {
    int totalAmount = dummeyText ?? 0;
    return Scaffold(
      appBar: AppBar(
        // backgroundColor: Colors.green,
        title: Text(
          "Dashboard",
          style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 8.0),
            child: CircleAvatar(
              backgroundColor: const Color.fromARGB(255, 17, 198, 23),
              child: Text(
                "AD",
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Container(
                height: 200,
                width: double.infinity,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                  color: const Color.fromARGB(255, 4, 160, 9),
                ),
                child: Column(
                  children: [
                    const Text("Total Collection"),
                    RichText(
                      text: TextSpan(
                        children: [
                          WidgetSpan(child: Icon(Icons.currency_rupee)),
                        ],
                        text: "$totalAmount",
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Container(
                          height: 100,
                          width: 50,
                          child: Column(
                            children: [
                              const Text("Expenses")
                            ],
                          ),
                        ),
                        Container(
                          height: 100,
                          width: 50,
                          child: Column( 
                            children: [
                              const Text("Expenses")
                          ],),
                        ),
                      ],
                    )
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
