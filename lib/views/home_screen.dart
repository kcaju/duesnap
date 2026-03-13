import 'package:flutter/material.dart';
import 'expenses_tab.dart';
import 'pending_tab.dart';
import '../widgets/summary_table.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: Row(
            children: [
              Image.asset('assets/f5.jpeg', height: 40),
              const SizedBox(width: 12),
              RichText(
                text: const TextSpan(
                  children: [
                    TextSpan(
                      text: 'Due',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                        fontFamily: 'Outfit',
                        letterSpacing: 1.2,
                      ),
                    ),
                    TextSpan(
                      text: 'Snap',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF00C853),
                        fontFamily: 'Outfit',
                        letterSpacing: 1.2,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          elevation: 0,
        ),
        body: SafeArea(
          child: Column(
            children: [
              const SummaryTable(),
              const TabBar(
                tabs: [
                  Tab(
                    text: 'Expenses',
                    icon: Icon(
                      Icons.account_balance_wallet_outlined,
                      color: Colors.white,
                    ),
                  ),
                  Tab(
                    text: 'Pending',
                    icon: Icon(
                      Icons.pending_actions_outlined,
                      color: Colors.white,
                    ),
                  ),
                ],
                indicatorWeight: 3,
              ),
              const Expanded(
                child: TabBarView(children: [ExpensesTab(), PendingTab()]),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
