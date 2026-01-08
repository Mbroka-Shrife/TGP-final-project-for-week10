import 'package:flutter/material.dart'; 
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';
import 'package:saees_cards/helpers/consts.dart';
import 'package:saees_cards/helpers/functions_helper.dart';
import 'package:saees_cards/models/wallet_model.dart';
import 'package:saees_cards/providers/auth_provider.dart';
import 'package:saees_cards/providers/transaction_provider.dart';
import 'package:saees_cards/models/transaction_model.dart';
import 'package:saees_cards/widgets/statics/shimmer_widget.dart';

class WalletContent extends StatefulWidget {
  const WalletContent({super.key});

  @override
  State<WalletContent> createState() => _WalletContentState();
}

class _WalletContentState extends State<WalletContent> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<AuthProvider>(context, listen: false).getWallet();
      Provider.of<TransactionsProvider>(context, listen: false).fetchTransactions();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Consumer2<AuthProvider, TransactionsProvider>(
      builder: (context, authConsumer, transConsumer, _) {
        return SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AnimatedSwitcher(
                duration: 300.ms,
                child: authConsumer.busy || authConsumer.walletModel == null
                    ? SizedBox(
                        height: getSize(context).height * 0.24,
                        child: const Padding(
                          padding: EdgeInsets.all(16.0),
                          child: ShimmerWidget(),
                        ),
                      )
                    : DigitalCard(walletModel: authConsumer.walletModel!),
              ),

              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                child: Text(
                  "Last Opreations ",
                  style: TextStyle(
                    fontSize: 18, 
                    fontWeight: FontWeight.bold,
                    fontFamily: 'Tajawal', 
                  ),
                ),
              ),
              Expanded(
                child: transConsumer.busy
                    ? const Padding(
                        padding: EdgeInsets.symmetric(horizontal: 16.0),
                        child: ShimmerWidget(),
                      )
                    : transConsumer.transactions.isEmpty
                        ? const Center(child: Text("No Opreation"))
                        : RefreshIndicator(
                            onRefresh: () => transConsumer.fetchTransactions(),
                            child: ListView.builder(
                              padding: const EdgeInsets.symmetric(horizontal: 16),
                              itemCount: transConsumer.transactions.length,
                              itemBuilder: (context, index) {
                                final transaction = transConsumer.transactions[index];
                                return TransactionRow(item: transaction);
                              },
                            ),
                          ),
              ),
            ],
          ),
        );
      },
    );
  }
}



class DigitalCard extends StatelessWidget {
  const DigitalCard({super.key, required this.walletModel});
  final WalletModel walletModel;@override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Container(
        padding: const EdgeInsets.all(20.0),
        decoration: BoxDecoration(
          color: primaryColor,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: primaryColor.withOpacity(0.3),
              blurRadius: 10,
              offset: const Offset(0, 5),
            )
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Image.asset(
                  "assets/chip.png",
                  width: getSize(context).width * 0.12,
                ),
                Text(
                  walletModel.name,
                  style: labelMedium.copyWith(color: whiteColor),
                ),
              ],
            ),
            const SizedBox(height: 50),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  DateTime.now().add(const Duration(days: 365)).toString().substring(2, 7).replaceAll("-", "/"),
                  style: labelMedium.copyWith(color: whiteColor),
                ),
                Text(
                  "${walletModel.balance} LYD",
                  style: labelLarge.copyWith(color: whiteColor, fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class TransactionRow extends StatelessWidget {
  final TransactionModel item;
  const TransactionRow({super.key, required this.item});

  @override
  Widget build(BuildContext context) {
    final bool isCredit = item.type == "credit";

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: Colors.grey.shade100),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: isCredit ? Colors.green.withOpacity(0.1) : Colors.red.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(
              isCredit ? Icons.add : Icons.remove,
              color: isCredit ? Colors.green : Colors.red,
              size: 20,
            ),
          ),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.reference,
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                ),
                Text(
                  item.userName,
                  style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                ),
              ],
            ),
          ),
          Text(
            "${isCredit ? '+' : '-'}${item.amount}",
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 15,
              color: isCredit ? Colors.green : Colors.red,
            ),
          ),
        ],
      ),
    );
  }
}