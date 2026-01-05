import 'dart:convert';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:robus/config.dart';
import 'package:robus/db/databaseHelper.dart';
import 'package:robus/widets/SendMoneyPage.dart';
import '../constant.dart';
import '../providers/combine.dart';

class Solde extends StatefulWidget {
  const Solde({super.key});

  @override
  State<Solde> createState() => _SoldeState();
}

class _SoldeState extends State<Solde> with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  MobileScannerController? _scannerController;
  final DatabaseHelper _databaseHelper = DatabaseHelper();
  bool _isScanning = false;
  bool _scannerActive = true;
  int _scanCount = 0;
  BuildContext? _scannerContext;
  String? _lastScannedCode; // Pour éviter les scans en double
  DateTime? _lastScanTime; // Dernier temps de scan

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );

    _initializeScanner();
  }

  void _initializeScanner() {
    _scannerController = MobileScannerController(
      detectionSpeed: DetectionSpeed.normal,
      facing: CameraFacing.back,
      torchEnabled: false,
      returnImage: false,
      detectionTimeoutMs: 2000, // Timeout pour éviter les blocages
    );
  }

  void _restartScanner() {
    if (_scannerController != null) {
      _scannerController!.dispose();
      _scannerController = null;
    }

    Future.delayed(const Duration(milliseconds: 300), () {
      if (mounted) {
        setState(() {
          _initializeScanner();
          _isScanning = true;
          _scannerActive = true;
        });
      }
    });
  }

  @override
  void dispose() {
    _animationController.dispose();
    _scannerController?.dispose();
    super.dispose();
  }

  void _toggleVisibility() {
    final combineProvider = Provider.of<CombineProvider>(
      context,
      listen: false,
    );
    combineProvider.toggleHidden();
  }

  void _showQrScanner() {
    setState(() {
      _scannerActive = true;
      _isScanning = true;
      _lastScannedCode = null; // Réinitialiser le dernier code scanné
    });

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      isDismissible: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        _scannerContext = context;
        return _buildQrScanner();
      },
    ).then((_) {
      setState(() {
        _scannerActive = false;
        _isScanning = false;
      });
    });
  }

  void _showMyQrCode() {
    final combineProvider = Provider.of<CombineProvider>(
      context,
      listen: false,
    );
    showDialog(
      context: context,
      builder: (context) => _buildMyQrCodeDialog(combineProvider),
    );
  }

  void _showInvalidQr() {
    if (_scannerContext != null && _scannerActive) {
      ScaffoldMessenger.of(_scannerContext!).showSnackBar(
        SnackBar(
          content: const Text(
            'QR Code invalide. Essayez avec un autre code.',
            textAlign: TextAlign.center,
          ),
          backgroundColor: Colors.red,
          duration: const Duration(seconds: 2),
          behavior: SnackBarBehavior.floating,
          margin: const EdgeInsets.all(20),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
      );
    }
  }

void _handleQrResult(String qrValue) {
  try {
    final Map<String, dynamic> data = jsonDecode(qrValue);

    if (!data.containsKey('wallet_id')) {
      throw const FormatException('wallet_id manquant');
    }

    final String walletId = (data['wallet_id'].toString()) ?? "";

    if (walletId == "") {
      throw const FormatException('wallet_id invalide');
    }

    // Fermer le scanner
    if (_scannerContext != null && mounted) {
      Navigator.pop(_scannerContext!);
    }

    _restartScanner();

    // 👉 ICI tu appelles ton API
    _fetchWalletInfo(walletId);

  } catch (e) {
    debugPrint('QR invalide: $e');
    _showInvalidQr();
  }
}

Future<void> _fetchWalletInfo(String walletId) async {
  final response =
      await _databaseHelper.searchUser("ROBUS", walletId);

  if (response == null || response['success'] != true) {
    _showInvalidQr();
    return;
  }

  final data = response['data'] as Map<String, dynamic>;

  _showParsedQrResult(
    walletId: walletId,
    user: data['user']?.toString() ?? 'Utilisateur inconnu',
    countrie: data['countrie']?.toString() ?? '—',
    currencie: data['currencie']?.toString() ?? '',
  );
}




  void _showParsedQrResult({
    required String walletId,
    required String user,
    required String countrie,
    required String currencie,
  }) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => _buildResultSheet(
        walletId: walletId.toString(),
        user: user,
        countrie: countrie,
        currencie: currencie,
      ),
    );
  }

  Widget _buildResultSheet({
    required String walletId,
    required String user,
    required String countrie,
    required String currencie,
  }) {
    return DraggableScrollableSheet(
      initialChildSize: 0.7,
      minChildSize: 0.5,
      maxChildSize: 0.9,
      builder: (context, scrollController) {
        return Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.2),
                blurRadius: 20,
                spreadRadius: 2,
              ),
            ],
          ),
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: CommonVariable.color,
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(24),
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'QR Code scanné',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.close, color: Colors.white),
                    ),
                  ],
                ),
              ),

              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 60,
                            height: 60,
                            decoration: BoxDecoration(
                              color: CommonVariable.color.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(30),
                            ),
                            child: const Icon(
                              Icons.person,
                              size: 32,
                              color: Colors.grey,
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  user,
                                  style: const TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  'Wallet ID: $walletId',
                                  style: TextStyle(
                                    color: Colors.grey[600],
                                    fontSize: 14,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 24),

                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.grey[50],
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: Colors.grey[200]!),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _buildDetailRow(
                              icon: Icons.public,
                              label: 'Pays',
                              value: countrie,
                            ),
                            const SizedBox(height: 12),
                            _buildDetailRow(
                              icon: Icons.currency_exchange,
                              label: 'Devise',
                              value: currencie,
                            ),
                            const SizedBox(height: 12),
                            _buildDetailRow(
                              icon: Icons.qr_code,
                              label: 'Type',
                              value: 'Portefeuille',
                            ),
                          ],
                        ),
                      ),

                      const Spacer(),

                      Column(
                        children: [
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton(
                              onPressed: () {
                                Navigator.pop(context);
                                _navigateToSendMoney(
                                  walletId: walletId.toString(),
                                  userName: user,
                                );
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: CommonVariable.color,
                                padding: const EdgeInsets.symmetric(
                                  vertical: 16,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              child: const Text(
                                'Envoyer de l\'argent',
                                style: TextStyle(fontSize: 16),
                              ),
                            ),
                          ),

                          const SizedBox(height: 12),

                          SizedBox(
                            width: double.infinity,
                            child: OutlinedButton.icon(
                              onPressed: () {
                                Navigator.pop(context);
                                Future.delayed(
                                  const Duration(milliseconds: 300),
                                  () {
                                    _showQrScanner();
                                  },
                                );
                              },
                              icon: const Icon(Icons.qr_code_scanner),
                              label: const Text('Scanner un autre code'),
                              style: OutlinedButton.styleFrom(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 16,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                side: BorderSide(color: CommonVariable.color),
                              ),
                            ),
                          ),

                          const SizedBox(height: 12),

                          TextButton(
                            onPressed: () => Navigator.pop(context),
                            child: Text(
                              'Fermer',
                              style: TextStyle(color: Colors.grey[600]),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildDetailRow({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Row(
      children: [
        Icon(icon, size: 20, color: Colors.grey[600]),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(fontSize: 12, color: Colors.grey[500]),
              ),
              const SizedBox(height: 4),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  void _navigateToSendMoney({
    required String walletId,
    required String userName,
  }) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => SendMoneyPage(walletId: walletId),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<CombineProvider>(context);
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    String myUrlQrCode = "$pathPublic${provider.qrCode ?? ''}";

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  CommonVariable.color,
                  CommonVariable.color.withOpacity(0.9),
                  CommonVariable.color.withOpacity(0.8),
                ],
              ),
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: colorScheme.primary.withOpacity(0.4),
                  blurRadius: 15,
                  spreadRadius: 2,
                  offset: const Offset(0, 5),
                ),
              ],
            ),
            child: Row(
              children: [
                GestureDetector(
                  onTap: _showMyQrCode,
                  onLongPress: _showQrScanner,
                  child: Column(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(14),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.06),
                              blurRadius: 8,
                              offset: const Offset(0, 3),
                            ),
                          ],
                        ),
                        child: provider.qrCode.isNotEmpty
                            ? Image.network(
                                myUrlQrCode,
                                width: 55,
                                height: 55,
                                errorBuilder: (context, error, stackTrace) =>
                                    const Icon(
                                      Icons.qr_code,
                                      size: 55,
                                      color: Colors.grey,
                                    ),
                              )
                            : const Icon(
                                Icons.qr_code,
                                size: 55,
                                color: Colors.grey,
                              ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(width: 16),

                Expanded(
                  child: GestureDetector(
                    onTap: _toggleVisibility,
                    child: Consumer<CombineProvider>(
                      builder: (context, provider, child) {
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Icon(
                                  Icons.account_balance_wallet_rounded,
                                  color: Colors.white.withOpacity(0.9),
                                  size: 18,
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  "Solde",
                                  style: TextStyle(
                                    color: Colors.white.withOpacity(0.9),
                                    fontWeight: FontWeight.w600,
                                    fontSize: 14,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            AnimatedSwitcher(
                              duration: const Duration(milliseconds: 250),
                              child: provider.hidden
                                  ? Container(
                                      key: const ValueKey("hidden"),
                                      height: 24,
                                      width: 90,
                                      decoration: BoxDecoration(
                                        color: Colors.white.withOpacity(0.2),
                                        borderRadius: BorderRadius.circular(6),
                                      ),
                                      child: Center(
                                        child: Text(
                                          '••••••••',
                                          style: TextStyle(
                                            color: Colors.white,
                                            fontSize: 12,
                                            letterSpacing: 2,
                                          ),
                                        ),
                                      ),
                                    )
                                  : Row(
                                      key: const ValueKey("visible"),
                                      children: [
                                        Text(
                                          provider.solde,
                                          style: const TextStyle(
                                            color: Colors.white,
                                            fontSize: 20,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                        const SizedBox(width: 4),
                                        Text(
                                          provider.currencie,
                                          style: TextStyle(
                                            color: Colors.white.withOpacity(
                                              0.7,
                                            ),
                                            fontSize: 14,
                                          ),
                                        ),
                                      ],
                                    ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              provider.hidden
                                  ? "Appuyez pour afficher"
                                  : "Appuyez pour masquer",
                              style: TextStyle(
                                color: Colors.white.withOpacity(0.6),
                                fontSize: 10,
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                  ),
                ),

                Consumer<CombineProvider>(
                  builder: (context, provider, child) {
                    return IconButton(
                      onPressed: _toggleVisibility,
                      icon: Icon(
                        provider.hidden
                            ? Icons.visibility_off
                            : Icons.visibility,
                        color: Colors.white.withOpacity(0.85),
                        size: 20,
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildQrScanner() {
    return DraggableScrollableSheet(
      initialChildSize: 0.9,
      minChildSize: 0.5,
      maxChildSize: 0.95,
      builder: (context, scrollController) {
        return Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
          ),
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: CommonVariable.color,
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(24),
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Scanner un QR Code',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    IconButton(
                      onPressed: () {
                        Navigator.pop(context);
                        setState(() {
                          _scannerActive = false;
                        });
                      },
                      icon: const Icon(Icons.close, color: Colors.white),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // SCANNER AVEC RECONSTRUCTION CONDITIONNELLE
              Expanded(
                child: Center(
                  child: Container(
                    width: 280,
                    height: 280,
                    decoration: BoxDecoration(
                      border: Border.all(color: CommonVariable.color, width: 3),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(13),
                      child: _scannerController != null
                          ? MobileScanner(
                              controller: _scannerController!,
                              onDetect: (capture) {
                                if (!_scannerActive || !_isScanning) return;

                                final List<Barcode> barcodes = capture.barcodes;
                                if (barcodes.isEmpty) return;

                                final String? code = barcodes.first.rawValue;
                                if (code == null || code.isEmpty) return;

                                // Temporairement désactiver le scanning
                                setState(() {
                                  _isScanning = false;
                                  _scanCount++;
                                });

                                // Traiter le résultat
                                _handleQrResult(code);
                              },
                            )
                          : Center(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  CircularProgressIndicator(
                                    color: CommonVariable.color,
                                  ),
                                  const SizedBox(height: 16),
                                  Text(
                                    'Initialisation du scanner...',
                                    style: TextStyle(color: Colors.grey[600]),
                                  ),
                                ],
                              ),
                            ),
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 24),

              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Text(
                  'Placez le QR Code dans le cadre',
                  style: TextStyle(
                    color: Colors.grey[600],
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),

              const SizedBox(height: 24),

              if (!_isScanning)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: () {
                        _restartScanner();
                      },
                      icon: const Icon(Icons.refresh),
                      label: const Text('Redémarrer le scanner'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: CommonVariable.color,
                        padding: const EdgeInsets.symmetric(vertical: 15),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ),
                ),

              const SizedBox(height: 24),

              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  IconButton(
                    onPressed: () => _scannerController?.toggleTorch(),
                    icon: const Icon(Icons.flashlight_on, size: 30),
                    color: CommonVariable.color,
                  ),
                  const SizedBox(width: 40),
                  IconButton(
                    onPressed: () => _scannerController?.switchCamera(),
                    icon: const Icon(Icons.cameraswitch, size: 30),
                    color: CommonVariable.color,
                  ),
                ],
              ),

              const SizedBox(height: 12),

              Text(
                'Scans effectués : $_scanCount',
                style: TextStyle(
                  color: Colors.grey[500],
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              ),

              const SizedBox(height: 16),

              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Text(
                  'Vous pouvez scanner plusieurs codes QR. En cas d\'erreur, le scanner reste actif.',
                  style: TextStyle(color: Colors.grey[600], fontSize: 12),
                  textAlign: TextAlign.center,
                ),
              ),

              const SizedBox(height: 20),
            ],
          ),
        );
      },
    );
  }

  Widget _buildMyQrCodeDialog(CombineProvider provider) {
    final qrData = jsonEncode({
      'wallet_id': provider.wallet_id
    });

    String myUrlQrCode = "$pathPublic${provider.qrCode ?? ''}";

    return Dialog(
      backgroundColor: Colors.transparent,
      elevation: 0,
      insetPadding: const EdgeInsets.all(20),
      child: SingleChildScrollView(
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(28),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.15),
                blurRadius: 30,
                spreadRadius: 2,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  vertical: 22,
                  horizontal: 24,
                ),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      CommonVariable.color,
                      CommonVariable.color.withOpacity(0.8),
                      CommonVariable.color,
                    ],
                  ),
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(28),
                    topRight: Radius.circular(28),
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: const Icon(
                            Icons.qr_code_2,
                            color: Colors.white,
                            size: 24,
                          ),
                        ),
                        const SizedBox(width: 14),
                        const Text(
                          'Mon QR Code',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.5,
                          ),
                        ),
                      ],
                    ),
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.2),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.close,
                          color: Colors.white,
                          size: 22,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [Colors.grey[50]!, Colors.white],
                        ),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: Colors.grey.shade100,
                          width: 1.5,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.grey.withOpacity(0.1),
                            blurRadius: 20,
                            spreadRadius: 5,
                            offset: const Offset(0, 5),
                          ),
                        ],
                      ),
                      child: Column(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(20),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: CommonVariable.color.withOpacity(0.2),
                                width: 2,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: CommonVariable.color.withOpacity(0.1),
                                  blurRadius: 15,
                                  spreadRadius: 2,
                                ),
                              ],
                            ),
                            child: provider.qrCode.isNotEmpty
                                ? ClipRRect(
                                    borderRadius: BorderRadius.circular(12),
                                    child: Image.network(
                                      myUrlQrCode,
                                      width: 180,
                                      height: 180,
                                      fit: BoxFit.cover,
                                      loadingBuilder:
                                          (context, child, loadingProgress) {
                                            if (loadingProgress == null)
                                              return child;
                                            return Container(
                                              width: 180,
                                              height: 180,
                                              padding: const EdgeInsets.all(40),
                                              child: CircularProgressIndicator(
                                                value:
                                                    loadingProgress
                                                            .expectedTotalBytes !=
                                                        null
                                                    ? loadingProgress
                                                              .cumulativeBytesLoaded /
                                                          loadingProgress
                                                              .expectedTotalBytes!
                                                    : null,
                                                color: CommonVariable.color,
                                              ),
                                            );
                                          },
                                      errorBuilder:
                                          (context, error, stackTrace) =>
                                              Column(
                                                mainAxisAlignment:
                                                    MainAxisAlignment.center,
                                                children: [
                                                  Icon(
                                                    Icons.qr_code,
                                                    size: 100,
                                                    color: CommonVariable.color
                                                        .withOpacity(0.5),
                                                  ),
                                                  const SizedBox(height: 12),
                                                  const Text(
                                                    'Erreur de chargement',
                                                    style: TextStyle(
                                                      color: Colors.grey,
                                                      fontSize: 12,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                    ),
                                  )
                                : Container(
                                    padding: const EdgeInsets.all(20),
                                    child: Column(
                                      children: [
                                        Icon(
                                          Icons.qr_code,
                                          size: 100,
                                          color: CommonVariable.color,
                                        ),
                                        const SizedBox(height: 12),
                                        const Text(
                                          'QR Code non disponible',
                                          style: TextStyle(
                                            color: Colors.grey,
                                            fontSize: 14,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                          ),

                          const SizedBox(height: 6),
                          Text(
                            'Solde: ${provider.solde} ${provider.currencie}',
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.grey[600],
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 24),

                    Column(
                      children: [
                        Container(
                          width: double.infinity,
                          height: 56,
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.centerLeft,
                              end: Alignment.centerRight,
                              colors: [
                                CommonVariable.color,
                                CommonVariable.color.withOpacity(0.9),
                              ],
                            ),
                            borderRadius: BorderRadius.circular(14),
                            boxShadow: [
                              BoxShadow(
                                color: CommonVariable.color.withOpacity(0.3),
                                blurRadius: 12,
                                offset: const Offset(0, 6),
                              ),
                            ],
                          ),
                          child: Material(
                            color: Colors.transparent,
                            child: InkWell(
                              onTap: () {
                                Navigator.pop(context);
                                Future.delayed(
                                  const Duration(milliseconds: 200),
                                  _showQrScanner,
                                );
                              },
                              borderRadius: BorderRadius.circular(14),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.qr_code_scanner,
                                    color: Colors.white,
                                    size: 22,
                                  ),
                                  const SizedBox(width: 12),
                                  const Text(
                                    'Scanner un autre code',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 16,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),

                        const SizedBox(height: 16),

                        Row(
                          children: [
                            Expanded(
                              child: Container(
                                height: 52,
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: Colors.grey.shade300,
                                    width: 1.5,
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.grey.withOpacity(0.08),
                                      blurRadius: 8,
                                      offset: const Offset(0, 3),
                                    ),
                                  ],
                                ),
                                child: Material(
                                  color: Colors.transparent,
                                  child: InkWell(
                                    onTap: () => Navigator.pop(context),
                                    borderRadius: BorderRadius.circular(12),
                                    child: Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        Icon(
                                          Icons.close,
                                          color: Colors.grey[700],
                                          size: 20,
                                        ),
                                        const SizedBox(width: 8),
                                        Text(
                                          'Fermer',
                                          style: TextStyle(
                                            color: Colors.grey[700],
                                            fontSize: 15,
                                            fontWeight: FontWeight.w500,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Container(
                                height: 52,
                                decoration: BoxDecoration(
                                  color: Colors.grey[850],
                                  borderRadius: BorderRadius.circular(12),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.grey.withOpacity(0.2),
                                      blurRadius: 8,
                                      offset: const Offset(0, 3),
                                    ),
                                  ],
                                ),
                                child: Material(
                                  color: Colors.transparent,
                                  child: InkWell(
                                    onTap: () {
                                      // Implémenter le partage
                                    },
                                    borderRadius: BorderRadius.circular(12),
                                    child: Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        Icon(
                                          Icons.share,
                                          color: Colors.white,
                                          size: 20,
                                        ),
                                        const SizedBox(width: 8),
                                        const Text(
                                          'Partager',
                                          style: TextStyle(
                                            color: Colors.white,
                                            fontSize: 15,
                                            fontWeight: FontWeight.w500,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),

                        // const SizedBox(height: 16),
                        // Container(
                        //   width: double.infinity,
                        //   height: 48,
                        //   decoration: BoxDecoration(
                        //     color: Colors.transparent,
                        //     borderRadius: BorderRadius.circular(12),
                        //     border: Border.all(
                        //       color: CommonVariable.color.withOpacity(0.2),
                        //     ),
                        //   ),
                        //   child: Material(
                        //     color: Colors.transparent,
                        //     child: InkWell(
                        //       onTap: () {
                        //         // Copier le lien
                        //       },
                        //       borderRadius: BorderRadius.circular(12),
                        //       child: Row(
                        //         mainAxisAlignment: MainAxisAlignment.center,
                        //         children: [
                        //           Icon(
                        //             Icons.copy,
                        //             color: CommonVariable.color,
                        //             size: 18,
                        //           ),
                        //           const SizedBox(width: 8),
                        //           Text(
                        //             'Copier les données',
                        //             style: TextStyle(
                        //               color: CommonVariable.color,
                        //               fontSize: 14,
                        //               fontWeight: FontWeight.w500,
                        //             ),
                        //           ),
                        //         ],
                        //       ),
                        //     ),
                        //   ),
                        // ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
