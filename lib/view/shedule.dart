import 'package:flutter/material.dart';

class Shedule extends StatelessWidget {
  const Shedule({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        // backgroundColor: Colors.green,
        title: Text("Shedule",style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
        actions: [
          ElevatedButton(onPressed: (){}, child: Text("New Group"))
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            ListView.builder(itemCount: 10,itemBuilder: (context,_){
              ListTile();
            })
          ],
        ),
      ),
    );
  }
}