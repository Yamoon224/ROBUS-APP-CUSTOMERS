import 'package:robus/models/VersmentModel.dart';
import 'package:robus/models/bankSend.dart';
import 'package:robus/models/command.dart';
import 'package:robus/models/commission.dart';
import 'package:robus/models/credit.dart';
import 'package:robus/models/djamoModel.dart';
import 'package:robus/models/envoi.dart';
import 'package:robus/models/facture.dart';
import 'package:robus/models/game.dart';
import 'package:robus/models/rechargement.dart';
import 'package:robus/models/transfert.dart';
import 'package:robus/models/tresortModel.dart';
import 'package:robus/models/uv.dart';
import 'package:robus/models/virement.dart';
typedef HistoryParser = dynamic Function(dynamic);

final Map<String, HistoryParser> historyMappers = {
  "Rechargement d'UV": (e) => UvModel.fromJson(e),
  "Transactions": (e) => EnvoiModel.fromJson(e),
  "Tresort Money": (e) => TresortModel.fromJson(e),
  "Push": (e) => TresortModel.fromJson(e),
  "Djamo": (e) => DjamoModel.fromJson(e),
  "Paiements": (e) => FactureModel.fromJson(e),
  "Transfers inter": (e) => TransfertModel.fromJson(e),
  "Versements": (e) => VirementModel.fromJson(e),
  "Virements": (e) => VersmentModel.fromJson(e),
  "Bank send": (e) => BankSend.fromJson(e),
  "Rechargement de carte": (e) => FactureModel.fromJson(e),
  "Credit telephoniques": (e) => CreditModel.fromJson(e),
  "Commande de carte": (e) => CommandModel.fromJson(e),
  "Commission remonté": (e) => CommissionModel.fromJson(e),
  "1xbet": (e) => SameModel.fromJson(e),
  "Achat UV wave": (e) => SameModel.fromJson(e),
};
