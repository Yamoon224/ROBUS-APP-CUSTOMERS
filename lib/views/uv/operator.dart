import 'package:flutter/material.dart';
import 'package:robus/constant.dart';
import 'package:robus/helpers/navigate.dart';
import 'package:robus/views/layouts/navbar.dart';
import 'package:robus/views/uv/send.dart';
import 'package:robus/widets/solde.dart';

class UvOperatorPage extends StatefulWidget {
  final List items;
  const UvOperatorPage({super.key, required this.items});

  @override
  State<UvOperatorPage> createState() => _UvOperatorPageState();
}

class _UvOperatorPageState extends State<UvOperatorPage> {
  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Scaffold(
      appBar: const NavBar(back: true),
      body: SizedBox(
        width: size.width,
        height: size.height / 1.2,
        child: Column(
          children: [
            const Solde(),
            Padding(
              padding: const EdgeInsets.fromLTRB(10, 20, 0, 20),
              child: Row(
                children: [
                  Image.asset(
                    '${CommonVariable.imgRoute}rechargement.png',
                    width: 30,
                    height: 30,
                  ),
                  const Padding(
                    padding: EdgeInsets.only(left: 10.0),
                    child: Text(
                      "Rechargement d'UV Wave",
                      style: TextStyle(fontSize: 18, fontFamily: 'Roboto-Bold'),
                    ),
                  ),
                ],
              ),
            ),
            Card(
              elevation: 0,
              color: Colors.grey.shade200,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(15),
              ),
              child: SizedBox(
                width: size.width,
                height: widget.items.length > 3 && widget.items.length < 7
                    ? size.height / 2.8
                    : widget.items.length > 6
                    ? size.height / 2.2
                    : size.height / 5.5,
                child: NotificationListener<OverscrollIndicatorNotification>(
                  onNotification: (overScroll) {
                    overScroll.disallowIndicator();
                    return false;
                  },
                  child: GridView.builder(
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: widget.items.length,
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 3,
                        ),
                    itemBuilder: (itemBuilder, i) {
                      return InkWell(
                        onTap: () => Helper.nextPage(
                          context,
                          SendOperatorPage(item: widget.items[i]),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(4, 10, 4, 5),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Image.network(
                                '${widget.items[i]['image']}',
                                width: size.width / 6,
                                height: size.width / 6,
                                fit: BoxFit.cover,
                              ),
                              Padding(
                                padding: const EdgeInsets.only(top: 8),
                                child: Text(
                                  widget.items[i]['name'],
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
