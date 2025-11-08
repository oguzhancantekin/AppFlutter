import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

// Yeni barkod okuma sayfamız
class ScanPage extends StatefulWidget {
  const ScanPage({Key? key}) : super(key: key);

  @override
  State<ScanPage> createState() => _ScanPageState();
}

class _ScanPageState extends State<ScanPage> {
  // Tarayıcıyı kontrol etmek için bir controller
  final MobileScannerController _controller = MobileScannerController(
    facing: CameraFacing.back, // Arka kamera
    detectionSpeed: DetectionSpeed.normal, // Normal hızda okusun
  );
  bool _isScanCompleted = false; // Barkod okundu mu?

  @override
  void dispose() {
    _controller.dispose(); // Sayfa kapanırken kamerayı kapatalım
    super.dispose();
  }

  // Barkod bulunduğunda çalışacak fonksiyon
  void _onBarcodeFound(BarcodeCapture capture) {
    // Eğer zaten bir barkod bulup dialog gösterdiysek, tekrar gösterme
    if (_isScanCompleted) return;

    final List<Barcode> barcodes = capture.barcodes;
    if (barcodes.isNotEmpty) {
      final String? code = barcodes.first.rawValue;
      if (code != null) {
        print('Barkod bulundu: $code');
        setState(() {
          _isScanCompleted = true; // Okundu olarak işaretle
        });
        _controller.stop(); // Kamerayı durdur

        // Ekrana bir uyarı (Dialog) göster
        _showBarcodeDialog(code);
      }
    }
  }

  // Barkod bulunduğunda ekranda gösterilecek uyarı penceresi
  void _showBarcodeDialog(String code) {
    showDialog(
      context: context,
      barrierDismissible: false, // Dışarı tıklayınca kapanmasın
      builder: (context) {
        return AlertDialog(
          title: const Text("Barkod Bulundu!"),
          content: Text("Okunan Kod: $code\n\nBu kod ile ürün bilgisi aranacak."),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop(); // Dialogu kapat
                // Kamerayı tekrar başlat
                setState(() {
                  _isScanCompleted = false;
                  _controller.start();
                });
              },
              child: const Text("Tekrar Tara"),
            ),
            TextButton(
              onPressed: () {
                // TODO: Normalde burada ürün detay sayfasına gidilir
                Navigator.of(context).pop(); // Dialogu kapat
                Navigator.of(context).pop(); // Barkod sayfasını da kapat
              },
              child: const Text("Tamam"),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Ürün Barkodu Okut')),
      body: MobileScanner(
        controller: _controller,
        onDetect: _onBarcodeFound, // Barkod bulunca bu fonksiyonu çağır
      ),
    );
  }
}