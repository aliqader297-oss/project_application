import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/theme_providers.dart'; 
import 'providers/local_provider.dart'; 
import 'screens/main_scren.dart'; 

void main() {
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (context) => ThemeProvider()),
        ChangeNotifierProvider(create: (context) => LocaleProvider()), 
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final localeProvider = Provider.of<LocaleProvider>(context);

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Movie App',
      themeMode: themeProvider.themeMode,
      theme: ThemeData.light(),
      darkTheme: ThemeData.dark(),
      builder: (context, child) {
        return Directionality(
          textDirection: localeProvider.locale.languageCode == 'ckb' 
              ? TextDirection.rtl 
              : TextDirection.ltr,
          child: child!,
        );
      },
      home: const MainScreen(),
    );
  }
}