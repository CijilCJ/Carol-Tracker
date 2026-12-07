import 'package:carol_tracker/provider/auth_provider.dart';
import 'package:carol_tracker/provider/dashboardprovider.dart';
import 'package:carol_tracker/provider/houseprovider.dart';
import 'package:carol_tracker/provider/moneyprovider.dart';
import 'package:carol_tracker/provider/nav_provider.dart';
import 'package:carol_tracker/provider/schedulprovider.dart';
import 'package:carol_tracker/view/bottam_nav_bar.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

void main() async{
  WidgetsFlutterBinding.ensureInitialized();
  await Supabase.initialize( 
    url: "https://gdgdwagtlobtsxvbtkan.supabase.co",
    publishableKey: "sb_publishable_ZKfIiDrWHPkC3HdLpBJHEQ_s7jl-yB1"
  );
  runApp(MultiProvider(providers: 
  [ ChangeNotifierProvider( 
    create:(_)=> NavProvider()),
    ChangeNotifierProvider(create: (_)=>AuthProvider()),
    ChangeNotifierProvider(create: (_)=>DashboardProvider()),
    ChangeNotifierProvider(create: (_)=>HousesProvider()),
    ChangeNotifierProvider(create: (_)=>ScheduleProvider()),
    ChangeNotifierProvider(create: (_)=>MoneyAddProvider())
    ], 
    child: const MyApp()));
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Carol Tracker',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        scaffoldBackgroundColor: Colors.white
      ),
      home: const BottamNavBar(),
      // home: SignInScreen(),
    );
  }
}
