// lib/src/features/home/home_page.dart
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:starsense/src/features/home/daily_tab.dart';
import 'package:starsense/src/features/home/weekly_tab.dart';

class HomePage extends StatelessWidget {
  const HomePage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          elevation: 0,
          backgroundColor: Colors.deepPurple,
          title: const Text(
            '✨ StarSense',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: Colors.white,
              fontSize: 22,
              letterSpacing: 1.2,
            ),
          ),

          actions: [
              IconButton(
                icon: const Icon(Icons.favorite, color: Colors.pink),
                onPressed: () {
                  context.push('/compatibility'); // using GoRouter
                },
              ),
            IconButton(
              tooltip: "View Birth Chart",
              icon: const Icon(Icons.pie_chart,color: Colors.white,),
              onPressed: () => context.push('/chart'),
            ),
            IconButton(
              tooltip: "Profile",
              icon: const Icon(Icons.person,color: Colors.white,),
              onPressed: () => context.push('/profile'),
            ),
            IconButton(
              tooltip: "Settings",
              icon: const Icon(Icons.settings,color: Colors.white,),
              onPressed: () => context.push('/settings'),
            ),
          ],
          bottom: const TabBar(
            indicatorColor: Colors.white,
            labelStyle: TextStyle(fontWeight: FontWeight.bold, fontSize: 16,color: Colors.white,),
            tabs: [
              Tab(text: '🌞 Daily'),
              Tab(text: '📅 Weekly'),
            ],
          ),
        ),
        body: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFFEDE7F6), Color(0xFFF3E5F5)],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
          ),
          child: const TabBarView(
            children: [
              DailyTab(),   // now dynamic per Firestore sign
              WeeklyTab(),  // we’ll also make this dynamic
            ],
          ),
        ),
      ),
    );
  }
}
