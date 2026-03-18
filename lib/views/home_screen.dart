import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/expense_provider.dart';
import 'expenses_tab.dart';
import 'pending_tab.dart';
import '../widgets/summary_table.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Builder(
        builder: (context) {
          final bool isMobile = MediaQuery.of(context).size.width < 600;
          final tabController = DefaultTabController.of(context);

          return Scaffold(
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
                  Consumer<ExpenseProvider>(
                    builder: (context, provider, child) {
                      return Column(
                        children: [
                          Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16.0,
                            ),
                            child: Align(
                              alignment: Alignment.center,
                              child: TextButton.icon(
                                onPressed: () {
                                  provider.toggleTableVisibility();
                                },
                                icon: Icon(
                                  provider.isTableVisible
                                      ? Icons.visibility_off
                                      : Icons.visibility,
                                  color: const Color(0xFF00C853),
                                  size: 20,
                                ),
                                label: Text(
                                  provider.isTableVisible
                                      ? 'Hide Summary'
                                      : 'Show Summary',
                                  style: const TextStyle(
                                    color: Color(0xFF00C853),
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          if (provider.isTableVisible) const SummaryTable(),
                        ],
                      );
                    },
                  ),
                  if (!isMobile)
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
            bottomNavigationBar: isMobile
                ? AnimatedBuilder(
                    animation: tabController,
                    builder: (context, _) {
                      return BottomNavigationBar(
                        currentIndex: tabController.index,
                        onTap: (index) => tabController.animateTo(index),
                        selectedItemColor: const Color(0xFF00C853),
                        unselectedItemColor: Colors.grey,
                        items: const [
                          BottomNavigationBarItem(
                            icon: Icon(
                              Icons.account_balance_wallet_outlined,
                              color: Colors.white,
                            ),
                            label: 'Expenses',
                          ),
                          BottomNavigationBarItem(
                            icon: Icon(
                              Icons.pending_actions_outlined,
                              color: Colors.white,
                            ),
                            label: 'Pending',
                          ),
                        ],
                      );
                    },
                  )
                : null,
          );
        },
      ),
    );
  }
}
