import 'package:carol_tracker/provider/nav_provider.dart';
import 'package:carol_tracker/view/home_page.dart';
import 'package:carol_tracker/view/house_list.dart';
import 'package:carol_tracker/view/money.dart';
import 'package:carol_tracker/view/schedule.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class BottamNavBar extends StatefulWidget {
  const BottamNavBar({super.key});

  @override
  State<BottamNavBar> createState() => _BottamNavBarState();
}

class _BottamNavBarState extends State<BottamNavBar> {

  final List<Widget> _list= const[
    DashboardScreen(),
    HousesList(),
    ScheduleScreen(),
    AddMoneyScreen()
  ];
  @override
  Widget build(BuildContext context) {
    final nav= context.watch<NavProvider>();
    return Scaffold(
      body: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 720),
        child: IndexedStack(
          index: nav.currentIndex,
          children: _list 
        ),
      ),
      bottomNavigationBar: BottomNavigationBar(
        backgroundColor: const Color.fromARGB(255, 210, 195, 195),
        selectedItemColor: const Color.fromARGB(255, 12, 144, 17),
            currentIndex: nav.currentIndex,
            onTap: (value) => context.read<NavProvider>().setIndex(value),
            type: BottomNavigationBarType.fixed,
            items:[
            BottomNavigationBarItem(icon: Icon(Icons.home,),label: "Home"),
            BottomNavigationBarItem(icon: Icon(Icons.list),label: "House"),
            BottomNavigationBarItem(icon: Icon(Icons.calendar_month_outlined,),label: "Schedule"),
            BottomNavigationBarItem(icon: Icon(Icons.account_balance_wallet,),label: "Money"),
          ]),
    );
  }
}