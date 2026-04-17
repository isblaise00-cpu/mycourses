import 'dart:convert';
import 'dart:math';
import 'package:http/http.dart' as http;
import 'package:flutter/material.dart';
import 'package:mycourse_app/services/order_service.dart';
import 'package:mycourse_app/utils/constant.dart';
import 'package:mycourse_app/views/livreur/home_delivere.dart';
import 'package:mycourse_app/views/livreur/trip_road/trip_road_toclient.dart';
import 'package:qr_code_scanner_plus/qr_code_scanner_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';

class DeliverBarCode extends StatefulWidget {
  const DeliverBarCode({
    Key? key,
    required this.orderId,
  }) : super(key: key);
  final int orderId;

  @override
  State<DeliverBarCode> createState() => _DeliverBarCodeState();
}

class _DeliverBarCodeState extends State<DeliverBarCode> {
  final GlobalKey qrKey = GlobalKey(debugLabel: 'QR');
  QRViewController? controller;
  bool isFlashOn = false;
  bool isScanned = false;
  bool isMatch = false;
  String token ="";
  bool isLoading = false;
  String? result;
  int validatPass =0;
  Map<String, dynamic>? scannedData;
  bool _statusUpdated = false;
 final OrderService _orderService = OrderService();


   Future<bool> verifiedCode(int code) async {
    setState(() {
      isLoading = true;
    });
    try {
      final url = Uri.parse(
          '${DeliveryConstants.uri}/delivere/verified/${widget.orderId}');
      final response = await http.patch(
        url,
        headers: {
          'Content-Type': 'application/json',
        },
        body: jsonEncode({'code': code}),
      );
      final data = jsonDecode(response.body);
      print(data);
      if (response.statusCode == 200) {
         setState(() {
      isLoading = false;
    });
        return true;
      } else {
         setState(() {
      isLoading = false;
    });
        throw Exception(data['message'] ?? 'Erreur de vérification');
      }
    } catch (e) {
      throw Exception('Erreur réseau: $e');
    }
  }


   Future<void> _checkTokenDelivere() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
       token = prefs.getString('delivere_token') ?? '';
    });
   }

   @override
  void initState() {
    super.initState();
    _checkTokenDelivere();
    fetchClientCode();
 
  }

  void fetchClientCode() async {
  try {
    
    final clientCode = await _orderService.getClientRetrieveCode(widget.orderId);
    if (clientCode != null) {
      setState(() {
       validatPass = clientCode;
       print(validatPass);
      });
    }} catch (e) {
    // Gestion des erreurs
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Erreur: $e')),
    );
  }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: Row(
          children: [
            GestureDetector(
              onTap: () {
                Navigator.pop(context);
              },
              child: Container(
                decoration: BoxDecoration(
                    color: Colors.amber.shade900,
                    borderRadius: BorderRadius.circular(10)),
                child: const Padding(
                  padding: EdgeInsets.all(5.0),
                  child: Icon(Icons.keyboard_arrow_left_outlined,
                      color: Colors.white),
                ),
              ),
            ),
            SizedBox(width: 20),
            Text(
              'Scanner QR code',
              style: TextStyle(
                  letterSpacing: -1, fontWeight: FontWeight.bold, fontSize: 18),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: Icon(isFlashOn ? Icons.flash_on : Icons.flash_off),
            onPressed: () {
              if (controller != null) {
                controller!.toggleFlash();
                setState(() {
                  isFlashOn = !isFlashOn;
                });
              }
            },
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            flex: 5,
            child: QRView(
              key: qrKey,
              onQRViewCreated: _onQRViewCreated,
              overlay: QrScannerOverlayShape(
                borderColor: Colors.green,
                borderRadius: 10,
                borderLength: 30,
                borderWidth: 10,
                cutOutSize: MediaQuery.of(context).size.width * 0.8,
              ),
            ),
          ),
          Expanded(
            flex: 2,
            child: isScanned
                ? _buildResultWidget()
                : const Center(
                    child: Text(
                    'Veuillez scanner un code QR',
                      style: TextStyle(fontSize: 16, letterSpacing: -1),
                    ),
                  ),
          ),
          if (isLoading)
            Container(
              color: Colors.black.withOpacity(0.5),
              child: Center(
                child: CircularProgressIndicator(
                  valueColor:
                      AlwaysStoppedAnimation<Color>(Colors.amber.shade900),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildResultWidget() {
    if (isMatch && !_statusUpdated) {
      Future.microtask(() {
        verifiedCode(validatPass);
        setState(() {
          _statusUpdated = true;
        });
      });
    }
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Icon(
            isMatch ? Icons.check_circle : Icons.cancel,
            color: isMatch ? Colors.green : Colors.red,
            size: 48,
          ),
          const SizedBox(height: 8),
          Text(
            isMatch
                ? 'Livraison terminé'
                : 'Informations non conformes !',
            style: TextStyle(
              fontSize: 16,
              letterSpacing: -1,
              fontWeight: FontWeight.bold,
              color: isMatch ? Colors.green : Colors.red,
            ),
          ),
          isMatch
              ? ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.amber.shade900,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15.0),
                    ),
                  ),
                  onPressed: () {
                  Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => HomeDelivere(token: token)),
                );
                  },
                  child: Padding(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 20, vertical: 5),
                    child: const Text(
                      'Acceuil',
                      style: TextStyle(
                          color: Colors.white,
                          letterSpacing: -1,
                          fontSize: 16,
                          fontWeight: FontWeight.bold),
                    ),
                  ),
                )
              : ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.amber.shade900,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15.0),
                    ),
                  ),
                  onPressed: () {
                    setState(() {
                      isScanned = false;
                      scannedData = null;
                    });
                    controller?.resumeCamera();
                  },
                  child: Padding(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 20, vertical: 5),
                    child: const Text(
                      'Scanner à nouveau',
                      style: TextStyle(
                          color: Colors.white,
                          letterSpacing: -1,
                          fontSize: 16,
                          fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
        ],
      ),
    );
  }

  void _onQRViewCreated(QRViewController controller) {
    this.controller = controller;
    controller.scannedDataStream.listen((scanData) {
      if (!isScanned) {
        setState(() {
          isScanned = true;
          result = scanData.code;
          _compareData(result);
        });
        controller.pauseCamera();
      }
    });
  }

  void _compareData(String? qrData) {
    if (qrData == null) {
      setState(() {
        isMatch = false;
        scannedData = null;
      });
      return;
    }

    try {
      // Tentative de parser les données JSON du QR
      Map<String, dynamic> data = jsonDecode(qrData);
      setState(() {
        scannedData = data;  
        bool code= data['code'] == validatPass.toString();
        isMatch = code ;     
      });
    } catch (e) {
      setState(() {
        isMatch = false;
        scannedData = null;
      });
      // Afficher une notification d'erreur de format
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Format de QR code invalide'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  void dispose() {
    controller?.dispose();
    super.dispose();
  }
}
