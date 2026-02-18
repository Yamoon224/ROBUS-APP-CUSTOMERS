import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:robus/config.dart';
import 'package:robus/providers/combine.dart';
import 'package:robus/views/layouts/navbar.dart';
import '../constant.dart';

class StatusDetail extends StatefulWidget {
  final String description;
  final String montant;
  final String status;
  final String? date;
  final String? reference;

  const StatusDetail({
    super.key,
    required this.description,
    required this.montant,
    required this.status,
    this.date,
    this.reference,
  });

  @override
  State<StatusDetail> createState() => _StatusDetailState();
}

class _StatusDetailState extends State<StatusDetail>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _pulseAnimation;
  late Animation<double> _fadeAnimation;
  bool _isLoading = false;
  final Color _primaryColor = Color.fromRGBO(203, 120, 13, 1);
  final Color _successColor = Color.fromRGBO(12, 105, 22, 1);
  final Color _pendingColor = Color.fromRGBO(255, 149, 0, 1);

  @override
  void initState() {
    super.initState();

    // Animation pour les statuts en attente
    _animationController = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    );

    if (widget.status == 'PENDING' || widget.status == 'PROCESSING') {
      _animationController.repeat(reverse: true);
    } else {
      _animationController.forward();
    }

    _pulseAnimation = Tween<double>(begin: 0.95, end: 1.05).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );

    _fadeAnimation = Tween<double>(begin: 0.5, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  Widget _buildStatusHeader() {
    final isPending =
        widget.status == 'PENDING' || widget.status == 'PROCESSING';
    final statusColor = isPending ? _pendingColor : _successColor;
    final statusText = isPending ? 'EN COURS' : 'TERMINÉ';
    final statusSubtext = isPending
        ? 'Transaction en traitement'
        : 'Transaction complétée';
    final statusIcon = isPending
        ? Icons.access_time_filled
        : Icons.check_circle_rounded;

    return AnimatedBuilder(
      animation: _animationController,
      builder: (context, child) {
        return Opacity(
          opacity: _fadeAnimation.value,
          child: Column(
            children: [
              // Indicateur de statut animé
              ScaleTransition(
                scale: isPending
                    ? _pulseAnimation
                    : AlwaysStoppedAnimation(1.0),
                child: Container(
                  width: 120,
                  height: 120,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      center: Alignment.center,
                      radius: 0.8,
                      colors: [
                        statusColor.withOpacity(0.15),
                        statusColor.withOpacity(0.05),
                      ],
                    ),
                    border: Border.all(
                      color: statusColor.withOpacity(0.3),
                      width: 3,
                    ),
                  ),
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      // Cercle intérieur
                      Container(
                        width: 90,
                        height: 90,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: statusColor.withOpacity(0.1),
                          border: Border.all(
                            color: statusColor.withOpacity(0.2),
                            width: 2,
                          ),
                        ),
                      ),

                      // Icône
                      Icon(statusIcon, size: 48, color: statusColor),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 24),

              // Texte de statut
              Text(
                statusText,
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  color: statusColor,
                  letterSpacing: 1.5,
                  fontFamily: 'Roboto-Bold',
                ),
              ),

              const SizedBox(height: 8),

              // Sous-titre
              Text(
                statusSubtext,
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.grey.shade700,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildProgressTimeline() {
    final isPending =
        widget.status == 'PENDING' || widget.status == 'PROCESSING';

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 24),
      child: Column(
        children: [
          // Barre de progression
          Container(
            height: 4,
            decoration: BoxDecoration(
              color: Colors.grey.shade200,
              borderRadius: BorderRadius.circular(2),
            ),
            child: Row(
              children: [
                Expanded(
                  flex: isPending ? 1 : 2,
                  child: Container(
                    decoration: BoxDecoration(
                      color: isPending ? _pendingColor : _successColor,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                if (isPending)
                  Expanded(
                    flex: 1,
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.grey.shade200,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // Étiquettes des étapes
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                children: [
                  Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: _pendingColor,
                      border: Border.all(color: Colors.white, width: 3),
                      boxShadow: [
                        BoxShadow(
                          color: _pendingColor.withOpacity(0.3),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: const Icon(
                      Icons.access_time_rounded,
                      size: 16,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'En cours',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: Colors.grey.shade800,
                    ),
                  ),
                ],
              ),

              Column(
                children: [
                  Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: isPending ? Colors.grey.shade300 : _successColor,
                      border: Border.all(color: Colors.white, width: 3),
                      boxShadow: isPending
                          ? []
                          : [
                              BoxShadow(
                                color: _successColor.withOpacity(0.3),
                                blurRadius: 8,
                                offset: const Offset(0, 2),
                              ),
                            ],
                    ),
                    child: Icon(
                      Icons.check_rounded,
                      size: 16,
                      color: isPending ? Colors.grey.shade500 : Colors.white,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Terminé',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: Colors.grey.shade800,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTransactionDetails(BuildContext context) {
    final combineProvider = Provider.of<CombineProvider>(context);
    final isPending =
        widget.status == 'PENDING' || widget.status == 'PROCESSING';

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 5,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Titre section
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: _primaryColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  Icons.receipt_long_rounded,
                  color: _primaryColor,
                  size: 22,
                ),
              ),
              const SizedBox(width: 12),
              Text(
                'Détails de la transaction',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: Colors.grey.shade900,
                  letterSpacing: -0.3,
                ),
              ),
            ],
          ),

          const SizedBox(height: 24),

          // Montant
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [_primaryColor, _primaryColor.withOpacity(0.7)],
              ),
              borderRadius: BorderRadius.circular(24),
              boxShadow: [
                BoxShadow(
                  color: _primaryColor.withOpacity(0.3),
                  blurRadius: 15,
                  offset: const Offset(0, 8),
                ),
                BoxShadow(
                  color: Colors.white.withOpacity(0.2),
                  blurRadius: 5,
                  offset: const Offset(-2, -2),
                  spreadRadius: -2,
                ),
              ],
            ),
            child: Column(
              children: [
                // Badge "Montant"
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(30),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.account_balance_wallet_rounded,
                        color: Colors.white,
                        size: 16,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        'Montant total',
                        style: TextStyle(
                          fontSize: 13,
                          color: Colors.white.withOpacity(0.9),
                          fontWeight: FontWeight.w600,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // Montant
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: [
                    Text(
                      '${widget.montant}',
                      style: const TextStyle(
                        fontSize: 40,
                        fontWeight: FontWeight.w900,
                        color: Colors.white,
                        fontFamily: 'Roboto-Bold',
                        letterSpacing: -0.5,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      combineProvider.currencie,
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                        color: Colors.white.withOpacity(0.8),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 8),

                // Séparateur décoratif
                Container(
                  height: 3,
                  width: 60,
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.3),
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          // Détails
          Column(
            children: [
              _buildDetailItem(
                icon: Icons.description_rounded,
                label: 'Description',
                value: widget.description,
              ),

              const SizedBox(height: 16),

              if (widget.reference != null) ...[
                _buildDetailItem(
                  icon: Icons.confirmation_number_rounded,
                  label: 'Référence',
                  value: widget.reference!,
                ),
                const SizedBox(height: 16),
              ],

              if (widget.date != null) ...[
                _buildDetailItem(
                  icon: Icons.calendar_today_rounded,
                  label: 'Date',
                  value: widget.date!,
                ),
                const SizedBox(height: 16),
              ],

              _buildDetailItem(
                icon: Icons.info_outline_rounded,
                label: 'Statut',
                value: isPending ? 'En attente' : 'Terminé',
                valueColor: isPending ? _pendingColor : _successColor,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildDetailItem({
    required IconData icon,
    required String label,
    required String value,
    Color? valueColor,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: Colors.grey.shade50,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, size: 18, color: Colors.grey.shade600),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey.shade600,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                value,
                style: TextStyle(
                  fontSize: 16,
                  color: valueColor ?? Colors.grey.shade900,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildInfoCard({
    required IconData icon,
    required String title,
    required String description,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withOpacity(0.05),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withOpacity(0.1), width: 1),
      ),
      child: Row(
        children: [
          Icon(icon, size: 24, color: color),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: color,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  description,
                  style: TextStyle(fontSize: 13, color: color.withOpacity(0.8)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final isPending =
        widget.status == 'PENDING' || widget.status == 'PROCESSING';

    return Scaffold(
      appBar: const NavBar(back: true),
      body: Container(
        width: size.width,
        height: size.height,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color.fromRGBO(255, 250, 245, 1),
              Color.fromRGBO(255, 240, 225, 1),
            ],
            stops: [0.0, 0.8],
          ),
        ),
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                // En-tête avec indicateur de statut
                _buildStatusHeader(),

                // Timeline de progression
                _buildProgressTimeline(),

                // Détails de la transaction
                _buildTransactionDetails(context),

                const SizedBox(height: 24),

                // Message d'information
                if (isPending) ...[
                  _buildInfoCard(
                    icon: Icons.notifications_active_rounded,
                    title: 'Notification à venir',
                    description:
                        'Vous serez notifié lorsque le statut de votre transaction changera.',
                    color: Color.fromRGBO(16, 162, 228, 1),
                  ),
                  const SizedBox(height: 16),
                ],

                // Message de confirmation
                _buildInfoCard(
                  icon: Icons.verified_rounded,
                  title:
                      widget.status == 'PENDING' ||
                          widget.status == 'PROCESSING'
                      ? 'Traitement en cours'
                      : 'Transaction sécurisée',
                  description: widget.status == 'PENDING'
                      ? 'Votre transaction est en cours de traitement et sera bientôt complétée.'
                      : 'Votre transaction a été traitée avec succès et de manière sécurisée.',
                  color: widget.status == 'PENDING'
                      ? _pendingColor
                      : _successColor,
                ),

                const SizedBox(height: 32),

                // Bouton de retour
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _isLoading
                        ? null
                        : () async {
                            setState(() => _isLoading = true);
                            await Future.delayed(
                              const Duration(milliseconds: 300),
                            );
                            Navigator.pop(context);
                          },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _primaryColor,
                      foregroundColor: Colors.white,
                      elevation: 6,
                      shadowColor: _primaryColor.withOpacity(0.4),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                      padding: const EdgeInsets.symmetric(
                        vertical: 18,
                        horizontal: 24,
                      ),
                    ),
                    child: _isLoading
                        ? SizedBox(
                            height: 24,
                            width: 24,
                            child: CircularProgressIndicator(
                              strokeWidth: 3,
                              valueColor: AlwaysStoppedAnimation<Color>(
                                Colors.white,
                              ),
                            ),
                          )
                        : Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.arrow_back_rounded, size: 22),
                              const SizedBox(width: 12),
                              Text(
                                'Retour à l\'accueil',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 0.3,
                                ),
                              ),
                            ],
                          ),
                  ),
                ),

                const SizedBox(height: 24),

                // Message de remerciement
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: Colors.grey.shade200, width: 1),
                  ),
                  child: Center(
                    child: Text(
                      '$appTitle vous remercie de votre confiance !',
                      style: TextStyle(
                        color: Colors.grey.shade700,
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),

                const SizedBox(height: 40),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
