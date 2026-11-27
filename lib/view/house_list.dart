import 'package:carol_tracker/core/dummey.dart';
import 'package:flutter/material.dart';

class HouseList extends StatelessWidget {
  const HouseList({super.key});

  @override
  Widget build(BuildContext context) {
    final TotalFamily = dummeyText ?? 0;
    return Scaffold(
      appBar: AppBar(
        // backgroundColor: Colors.green,
        title: Column(
          children: [
            Text(
              "House",
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            RichText(
              text: TextSpan(
                text: "$TotalFamily families - $TotalFamily visited",
              ),
            ),
          ],
        ),
        actions: [
          ElevatedButton(
            onPressed: () {},
            child: RichText(
              text: TextSpan(
                children: [WidgetSpan(child: Icon(Icons.ios_share_rounded))],
                text: "import csv",
              ),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            SearchBar(
              onTap: () {
                
              },
              hintText: "Serach Name/Group",
            ),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  ElevatedButton(onPressed: (){}, child: Text("All")),
                  ElevatedButton(onPressed: (){}, child: Text("Group1")),
                  ElevatedButton(onPressed: (){}, child: Text("Group2")),
                  ElevatedButton(onPressed: (){}, child: Text("Group3")),
                  ElevatedButton(onPressed: (){}, child: Text("Group3")),
                  ElevatedButton(onPressed: (){}, child: Text("Group3")),
                ],
              ),
            ),
            ListView.builder(
              itemCount: 10,
              itemBuilder: (context,_){
                ListTile(
                  title: Text("Kuriakose family"),
                  subtitle: Text("Ward 1 · Unit 3 · 98•••• 4521"),
                );
            })
          ],
        ),
      ),
    );
  }
}
