import 'package:flutter/material.dart';
import 'package:camera/camera.dart';
import 'package:permission_handler/permission_handler.dart';

class QrCodeScreen extends StatefulWidget {
  const QrCodeScreen({super.key});

  @override
  State<QrCodeScreen> createState() => _QrCodeScreenState();
}

class _QrCodeScreenState extends State<QrCodeScreen> {
  CameraController? _controller;
  bool _isCameraInitialized = false;
  bool _isCameraActive = false;
  bool _showScanFrame = false;

  //cette methode va initialise le camera
  Future<void> _initializeCamera() async {
    final status = await Permission.camera.request();
    if (!status.isGranted) {
      print("Permission caméra refusée");
      return;
    }

    try {
      final cameras = await availableCameras();
      if (cameras.isEmpty) {
        print("Aucune caméra disponible");
        return;
      }

      // Créer un nouveau contrôleur
      final newController = CameraController(
        cameras.first,
        ResolutionPreset.medium,
      );

      await newController.initialize();

      // Vérifier que le widget est toujours monté
      if (!mounted) {
        newController.dispose();
        return;
      }

      // Mettre à jour l'état avec le nouveau contrôleur
      setState(() {
        _controller = newController;
        _isCameraInitialized = true;
      });

    } catch (e) {
      print("Erreur d'initialisation de la caméra: $e");
    }
  }

  // Méthode pour libérer la caméra
  Future<void> _disposeCamera() async {
    if (_controller != null) {
      await _controller!.dispose();
      // Vérifier que le widget est toujours monté avant setState
      if (mounted) {
        setState(() {
          _controller = null;
          _isCameraInitialized = false;
        });
      }
    }
  }

  @override
  void dispose() {
    _disposeCamera();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text(
          "Scanner le QR Code de votre application",
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 20,
            color: Colors.white,
          ),
        ),
        centerTitle: true,
        backgroundColor: Colors.blue,
        actions: [
          IconButton(
            onPressed: () async {
              if (_isCameraActive) {
                // awel haja camera desactivié
                print("iconne de qr code est cliqué");
                setState(() {
                  _isCameraActive = false;
                  _showScanFrame = false;
                });
                await _disposeCamera();
              } else {
                // on active le camera la
                setState(() {
                  _isCameraActive = true;
                  _showScanFrame = true;
                });
                await _initializeCamera();
              }
            },
            icon: Icon(
              _isCameraActive ? Icons.close : Icons.qr_code_scanner,
              color: Colors.white,
            ),
          )
        ],
      ),
      body: Stack(
        // kaal ahsen haja mr te3 el youtube hiya widget stack khater thot plusuieurs elements maa badhhom
        children: [
          // Vérifier que le contrôleur n'est pas null avant de l'utiliser
          if (_controller != null && _isCameraInitialized && _isCameraActive)
            CameraPreview(_controller!)
          else
            Container(
              color: _isCameraActive ? Colors.black87 : Colors.white70,
              child: Center(
                child: _isCameraActive
                    ? const Text(
                  "Initialisation de la caméra...",
                  style: TextStyle(
                    fontSize: 18,
                    color: Colors.white,
                  ),
                )
                    : const Text(
                  "hello dans mon application",
                  style: TextStyle(
                    fontSize: 18,
                    color: Colors.black,
                  ),
                ),
              ),
            ),

          // le cadre de scan on va l afficher
          if (_showScanFrame)
            Center(
              child: Container(
                width: 250,
                height: 250,
                decoration: BoxDecoration(
                  border: Border.all(
                    color: Colors.blue,
                    width: 2,
                  ),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Center(
                  child: Text(
                    "Zone de scan de QR Code",
                    style: TextStyle(color: Colors.white),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}