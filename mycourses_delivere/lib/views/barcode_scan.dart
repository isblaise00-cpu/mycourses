import 'dart:convert';
import 'dart:math';
import 'package:http/http.dart' as http;
import 'package:flutter/material.dart';
import 'package:mycourses_delivere/services/order_service.dart';
import 'package:mycourses_delivere/utils/constants.dart';
import 'package:mycourses_delivere/views/trip_road/trip_road_toclient.dart';

import 'package:qr_code_scanner_plus/qr_code_scanner_plus.dart';

class BarcodeScannerPage extends StatefulWidget {
  const BarcodeScannerPage({
    Key? key,
    required this.order,
  }) : super(key: key);
  final Order order;

  @override
  State<BarcodeScannerPage> createState() => _BarcodeScannerPageState();
}

class _BarcodeScannerPageState extends State<BarcodeScannerPage> {
  final GlobalKey qrKey = GlobalKey(debugLabel: 'QR');
  QRViewController? controller;
  bool isFlashOn = false;
  bool isScanned = false;
  bool isMatch = false;
  bool isLoading = false;
  String? result;
  Map<String, dynamic>? scannedData;
  bool _statusUpdated = false;

  Future<void> updateStatusAndPass(String status) async {
    setState(() {
      isLoading = true;
    });

    Random random = Random();
    int code = 100000 + random.nextInt(900000);

    try {
      final url = Uri.parse('${OrdersConstants.uri}/serve/${widget.order.id}');
      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'code': code}),
      );

      final responseData = jsonDecode(response.body);

      setState(() {
        isLoading = false;
      });

      if (response.statusCode == 200 && responseData['success'] == true) {
        // ✅ La commande a bien été servie
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => TripRoadToclient(order: widget.order),
          ),
        );
      } else {
        // ❌ Commande déjà servie ou autre erreur
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content:
                  Text(responseData['message'] ?? 'Une erreur est survenue')),
        );
      }
    } catch (e) {
      setState(() {
        isLoading = false;
      });
      print('Erreur réseau: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erreur réseau: $e')),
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
        updateStatusAndPass('Récuperer');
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
                ? 'Informations validées !'
                : 'Informations non conformes !',
            style: TextStyle(
              fontSize: 16,
              letterSpacing: -1,
              fontWeight: FontWeight.bold,
              color: isMatch ? Colors.green : Colors.red,
            ),
          ),
          isMatch
              ? const SizedBox()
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

        // Vérification du code de retrait et de la référence
        bool codeMatch = data['codeRetrait'] == widget.order.codeRetrait;
        bool refMatch = data['ref'] == widget.order.ref;
        bool nameMatch = data['client'] == widget.order.products[0].userName;
        bool phoneMatch = data['phone'] == widget.order.products[0].userPhone;

        isMatch = codeMatch && refMatch && nameMatch && phoneMatch;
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
