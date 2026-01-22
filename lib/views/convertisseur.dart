import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:robus/db/databaseHelper.dart';
import 'package:robus/views/layouts/navbar.dart';
import 'package:robus/widets/solde.dart';
import '../constant.dart';
import '../providers/combine.dart';
import '../widets/decimal.dart';

class Convertisseur extends StatefulWidget {
  static const routeName = '/convertisseur';

  const Convertisseur({super.key});

  @override
  State<Convertisseur> createState() => _ConvertisseurState();
}

class _ConvertisseurState extends State<Convertisseur> {
  final _formKey = GlobalKey<FormState>();
  final DatabaseHelper _databaseHelper = DatabaseHelper();
  TextEditingController amount = TextEditingController();
  late String devise;
  List deviseItems = [];
  List items = [];
  var exchange;
  String _previousDevise = '';
  bool _isCalculating = false;

  Future<void> getDevise() async {
    final data = await _databaseHelper.getCurrencie();
    final combineProvider = Provider.of<CombineProvider>(
      context,
      listen: false,
    );
    setState(() {
      data.forEach((element) {
        if (element['code'] != combineProvider.currencie) items.add(element);
      });
    });
    var seen = <String>{};
    setState(
      () => deviseItems = items
          .where((element) => seen.add(element['code']))
          .toList(),
    );
  }

  void getCurrencie() {
    final combineProvider = Provider.of<CombineProvider>(
      context,
      listen: false,
    );
    setState(() {
      devise = combineProvider.currencie;
      _previousDevise = combineProvider.currencie;
    });
  }

  void choiceDevise(String choice) async {
    if (choice == devise) return;

    setState(() {
      _previousDevise = devise;
      devise = choice;
      _isCalculating = true;
    });

    if (amount.text.isNotEmpty) {
      final data = await _databaseHelper.convertisseur(amount.text, devise);
      setState(() {
        exchange = data['data']['valeur_converter'];
        _isCalculating = false;
      });
    } else {
      setState(() => _isCalculating = false);
    }
  }

  void getValue(value) async {
    if (value.isEmpty) {
      setState(() => exchange = null);
      return;
    }

    setState(() => _isCalculating = true);

    final data = await _databaseHelper.convertisseur(value, devise);
    setState(() {
      exchange = data['data']['valeur_converter'];
      _isCalculating = false;
    });
  }

  void swapCurrencies() {
    final combineProvider = Provider.of<CombineProvider>(
      context,
      listen: false,
    );

    if (devise != combineProvider.currencie) {
      // Inverser les devises
      final temp = devise;
      setState(() {
        devise = combineProvider.currencie;
        _previousDevise = temp;
      });

      // Recalculer le taux
      if (amount.text.isNotEmpty) {
        getValue(amount.text);
      }
    }
  }

  @override
  void initState() {
    super.initState();
    getDevise();
    getCurrencie();
  }

  @override
  void dispose() {
    amount.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    Size size = MediaQuery.of(context).size;
    final combineProvider = Provider.of<CombineProvider>(context);
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      appBar: const NavBar(back: true),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              colorScheme.primary.withOpacity(0.05),
              colorScheme.primary.withOpacity(0.02),
              Colors.transparent,
            ],
          ),
        ),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Solde(),

              // En-tête
              Padding(
                padding: EdgeInsets.fromLTRB(
                  MediaQuery.of(context).size.width *
                      0.05, // gauche 5% de l'écran
                  MediaQuery.of(context).size.height *
                      0.04, // top 4% de l'écran
                  MediaQuery.of(context).size.width * 0.05, // droite 5%
                  MediaQuery.of(context).size.height * 0.015, // bottom 1.5%
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: EdgeInsets.all(
                            MediaQuery.of(context).size.width * 0.03,
                          ), // padding adaptatif
                          decoration: BoxDecoration(
                            color: colorScheme.primary.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Icon(
                            Icons.currency_exchange,
                            color: colorScheme.primary,
                            size:
                                MediaQuery.of(context).size.width *
                                0.07, // icône responsive
                          ),
                        ),
                        SizedBox(
                          width: MediaQuery.of(context).size.width * 0.03,
                        ), // spacing responsive
                        Flexible(
                          child: Text(
                            'Convertisseur de devise',
                            style: TextStyle(
                              fontSize:
                                  MediaQuery.of(context).size.width *
                                  0.06, // texte responsive
                              fontWeight: FontWeight.w700,
                              color: colorScheme.onSurface,
                            ),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(
                      height: MediaQuery.of(context).size.height * 0.01,
                    ), // espacement vertical responsive
                    Text(
                      'Convertissez instantanément vos montants',
                      style: TextStyle(
                        fontSize:
                            MediaQuery.of(context).size.width *
                            0.035, // texte plus petit mais lisible
                        color: Colors.grey.shade600,
                      ),
                    ),
                  ],
                ),
              ),

              // Card de conversion
              Padding(
                padding: const EdgeInsets.all(20),
                child: Card(
                  elevation: 4,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                    side: BorderSide(color: Colors.grey.shade200, width: 1),
                  ),
                  child: Container(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      children: [
                        // Section "De"
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: Colors.grey.shade50,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: Colors.grey.shade200),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'DE',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.grey.shade600,
                                  letterSpacing: 1,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      combineProvider.currencie,
                                      style: const TextStyle(
                                        fontSize: 18,
                                        fontWeight: FontWeight.w700,
                                        fontFamily: 'Roboto-Bold',
                                      ),
                                    ),
                                  ),
                                  Container(
                                    width: 40,
                                    height: 40,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: colorScheme.primary.withOpacity(
                                        0.1,
                                      ),
                                    ),
                                    alignment: Alignment.center,
                                    child: Text(
                                      combineProvider.currencie == 'FCFA'
                                          ? 'F'
                                          : combineProvider.currencie.substring(
                                              0,
                                              1,
                                            ),
                                      style: TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w700,
                                        color: colorScheme.primary,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),

                        // Bouton d'échange
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          child: GestureDetector(
                            onTap: swapCurrencies,
                            child: Container(
                              width: 40,
                              height: 40,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: colorScheme.primary,
                                boxShadow: [
                                  BoxShadow(
                                    color: colorScheme.primary.withOpacity(0.3),
                                    blurRadius: 8,
                                    offset: const Offset(0, 4),
                                  ),
                                ],
                              ),
                              child: Icon(
                                Icons.swap_vert,
                                color: Colors.white,
                                size: 22,
                              ),
                            ),
                          ),
                        ),

                        // Section "À"
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: Colors.grey.shade50,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: Colors.grey.shade200),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    'À',
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                      color: Colors.grey.shade600,
                                      letterSpacing: 1,
                                    ),
                                  ),
                                  if (_isCalculating)
                                    SizedBox(
                                      height: 16,
                                      width: 16,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        valueColor:
                                            AlwaysStoppedAnimation<Color>(
                                              colorScheme.primary,
                                            ),
                                      ),
                                    ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Row(
                                children: [
                                  Expanded(
                                    child: PopupMenuButton<String>(
                                      surfaceTintColor: Colors.white,
                                      shadowColor: Colors.black26,
                                      elevation: 4,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      onSelected: choiceDevise,
                                      itemBuilder: (BuildContext context) {
                                        return [
                                          PopupMenuItem<String>(
                                            value: combineProvider.currencie,
                                            child: Text(
                                              combineProvider.currencie,
                                              style: const TextStyle(
                                                fontWeight: FontWeight.w600,
                                              ),
                                            ),
                                          ),
                                          const PopupMenuDivider(height: 1),
                                          ...deviseItems.map((choice) {
                                            return PopupMenuItem<String>(
                                              value: choice['code'],
                                              child: Text(
                                                choice['code'],
                                                style: const TextStyle(
                                                  fontWeight: FontWeight.w500,
                                                ),
                                              ),
                                            );
                                          }),
                                        ];
                                      },
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(
                                          vertical: 8,
                                          horizontal: 12,
                                        ),
                                        decoration: BoxDecoration(
                                          color: Colors.white,
                                          borderRadius: BorderRadius.circular(
                                            8,
                                          ),
                                          border: Border.all(
                                            color: Colors.grey.shade300,
                                          ),
                                        ),
                                        child: Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.spaceBetween,
                                          children: [
                                            Text(
                                              devise,
                                              style: const TextStyle(
                                                fontSize: 18,
                                                fontWeight: FontWeight.w700,
                                                fontFamily: 'Roboto-Bold',
                                              ),
                                            ),
                                            Icon(
                                              Icons.arrow_drop_down,
                                              color: Colors.grey.shade600,
                                              size: 24,
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Container(
                                    width: 40,
                                    height: 40,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: colorScheme.secondary.withOpacity(
                                        0.1,
                                      ),
                                    ),
                                    alignment: Alignment.center,
                                    child: Text(
                                      devise == 'FCFA'
                                          ? 'F'
                                          : devise.substring(0, 1),
                                      style: TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w700,
                                        color: colorScheme.secondary,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),

                        // Champ de montant
                        Padding(
                          padding: const EdgeInsets.only(top: 24),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Montant à convertir',
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.grey.shade700,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Container(
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(12),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withOpacity(0.05),
                                      blurRadius: 8,
                                      offset: const Offset(0, 4),
                                    ),
                                  ],
                                ),
                                child: TextFormField(
                                  controller: amount,
                                  keyboardType: Decimal().keyboardType,
                                  inputFormatters: Decimal().inputFormatters,
                                  onChanged: getValue,
                                  style: const TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.w700,
                                    fontFamily: 'Roboto-Bold',
                                  ),
                                  decoration: InputDecoration(
                                    filled: true,
                                    fillColor: Colors.white,
                                    hintText:
                                        'Entrez le montant en ${combineProvider.currencie}',
                                    hintStyle: TextStyle(
                                      fontSize: 16,
                                      color: Colors.grey.shade400,
                                    ),
                                    prefixIcon: Container(
                                      width: 50,
                                      padding: const EdgeInsets.only(left: 16),
                                      alignment: Alignment.centerLeft,
                                      child: Text(
                                        combineProvider.currencie,
                                        style: TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.w700,
                                          color: colorScheme.primary,
                                        ),
                                      ),
                                    ),
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(12),
                                      borderSide: BorderSide.none,
                                    ),
                                    enabledBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(12),
                                      borderSide: BorderSide.none,
                                    ),
                                    focusedBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(12),
                                      borderSide: BorderSide(
                                        color: colorScheme.primary,
                                        width: 2,
                                      ),
                                    ),
                                    contentPadding: const EdgeInsets.symmetric(
                                      vertical: 18,
                                      horizontal: 16,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),

                        // Résultat de conversion
                        if (exchange != null && amount.text.isNotEmpty)
                          Padding(
                            padding: const EdgeInsets.only(top: 24),
                            child: Container(
                              padding: const EdgeInsets.all(20),
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                  colors: [
                                    colorScheme.primary.withOpacity(0.1),
                                    colorScheme.secondary.withOpacity(0.05),
                                  ],
                                ),
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(
                                  color: colorScheme.primary.withOpacity(0.2),
                                ),
                              ),
                              child: Column(
                                children: [
                                  Text(
                                    'Résultat de la conversion',
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w600,
                                      color: Colors.grey.shade600,
                                    ),
                                  ),
                                  const SizedBox(height: 12),
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    crossAxisAlignment:
                                        CrossAxisAlignment.baseline,
                                    textBaseline: TextBaseline.alphabetic,
                                    children: [
                                      Text(
                                        amount.text,
                                        style: TextStyle(
                                          fontSize: 28,
                                          fontWeight: FontWeight.w800,
                                          fontFamily: 'Roboto-Bold',
                                          color: colorScheme.onSurface,
                                        ),
                                      ),
                                      const SizedBox(width: 4),
                                      Text(
                                        combineProvider.currencie,
                                        style: TextStyle(
                                          fontSize: 18,
                                          fontWeight: FontWeight.w600,
                                          color: Colors.grey.shade600,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 8),
                                  Icon(
                                    Icons.arrow_downward,
                                    color: colorScheme.primary,
                                    size: 24,
                                  ),
                                  const SizedBox(height: 8),
                                  FittedBox(
                                    fit: BoxFit.scaleDown,
                                    child: Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      crossAxisAlignment:
                                          CrossAxisAlignment.baseline,
                                      textBaseline: TextBaseline.alphabetic,
                                      children: [
                                        Text(
                                          exchange.toString(),
                                          style: TextStyle(
                                            fontSize: 32,
                                            fontWeight: FontWeight.w900,
                                            fontFamily: 'Roboto-Black',
                                            color: colorScheme.primary,
                                          ),
                                        ),
                                        const SizedBox(width: 4),
                                        Text(
                                          devise,
                                          style: TextStyle(
                                            fontSize: 20,
                                            fontWeight: FontWeight.w700,
                                            color: colorScheme.primary,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),

                                  const SizedBox(height: 4),
                                  Text(
                                    'Taux de change actuel',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: Colors.grey.shade500,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          )
                        else if (amount.text.isEmpty)
                          Padding(
                            padding: const EdgeInsets.only(top: 24),
                            child: Container(
                              padding: const EdgeInsets.all(20),
                              decoration: BoxDecoration(
                                color: Colors.grey.shade50,
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(color: Colors.grey.shade200),
                              ),
                              child: Column(
                                children: [
                                  Icon(
                                    Icons.calculate_outlined,
                                    size: 48,
                                    color: Colors.grey.shade400,
                                  ),
                                  const SizedBox(height: 12),
                                  Text(
                                    'Entrez un montant pour voir la conversion',
                                    style: TextStyle(
                                      fontSize: 14,
                                      color: Colors.grey.shade600,
                                    ),
                                    textAlign: TextAlign.center,
                                  ),
                                ],
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),

              // Info taux de change
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade50,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.info_outline,
                        color: colorScheme.primary,
                        size: 20,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'Les taux de change sont mis à jour en temps réel',
                          style: TextStyle(
                            fontSize: 13,
                            color: Colors.grey.shade600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
