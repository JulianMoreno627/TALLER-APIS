import 'package:flutter/material.dart';
import 'rest_screen.dart';
import 'graphql_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text(
            'Taller APIs Flutter',
            style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
          ),
          backgroundColor: const Color(0xFF1A237E),
          bottom: const TabBar(
            indicatorColor: Colors.white,
            indicatorWeight: 3,
            labelColor: Colors.white,
            unselectedLabelColor: Colors.white60,
            tabs: [
              Tab(
                icon: Icon(Icons.catching_pokemon),
                text: 'REST API',
              ),
              Tab(
                icon: Icon(Icons.hub),
                text: 'GraphQL',
              ),
            ],
          ),
        ),
        body: const TabBarView(
          children: [
            RestScreen(),
            GraphQLScreen(),
          ],
        ),
      ),
    );
  }
}