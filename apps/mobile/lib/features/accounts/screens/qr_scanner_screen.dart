import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/totp/otpauth_parser.dart';
import '../models/account.dart';

/// Full-screen QR scanner that resolves with a parsed [Account] on success,
/// or pops with `null` if the user cancels.
class QrScannerScreen extends StatefulWidget {
  const QrScannerScreen({super.key});

  @override
  State<QrScannerScreen> createState() => _QrScannerScreenState();
}

class _QrScannerScreenState extends State<QrScannerScreen> {
  final MobileScannerController _controller = MobileScannerController(
    detectionSpeed: DetectionSpeed.noDuplicates,
    returnImage: false,
  );

  bool _detected = false;
  String? _errorMessage;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onDetect(BarcodeCapture capture) {
    if (_detected) return;

    for (final barcode in capture.barcodes) {
      final raw = barcode.rawValue;
      if (raw == null) continue;

      if (!raw.startsWith('otpauth://')) {
        setState(() => _errorMessage = 'Not a valid authenticator QR code.');
        continue;
      }

      final account = OtpAuthParser.parse(raw);
      if (account == null) {
        setState(
            () => _errorMessage = 'Could not parse the QR code. Try manually.');
        continue;
      }

      _detected = true;
      _controller.stop();
      Navigator.of(context).pop<Account>(account);
      return;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        iconTheme: const IconThemeData(color: Colors.white),
        title: const Text('Scan QR code',
            style: TextStyle(color: Colors.white)),
        actions: [
          IconButton(
            icon: ValueListenableBuilder(
              valueListenable: _controller,
              builder: (_, state, _) {
                return Icon(
                  state.torchState == TorchState.on
                      ? Icons.flash_on
                      : Icons.flash_off,
                  color: Colors.white,
                );
              },
            ),
            tooltip: 'Toggle torch',
            onPressed: () => _controller.toggleTorch(),
          ),
        ],
      ),
      body: Stack(
        children: [
          MobileScanner(
            controller: _controller,
            onDetect: _onDetect,
          ),
          // Viewfinder overlay
          _ScannerOverlay(),
          // Bottom hint + error
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: Container(
              color: Colors.black54,
              padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.xl, vertical: AppSpacing.lg),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (_errorMessage != null) ...[
                    Text(
                      _errorMessage!,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                          color: AppColors.codeExpiring, fontSize: 14),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                  ],
                  const Text(
                    'Point the camera at the QR code\nshown by your account provider.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.white70, fontSize: 13),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Darkens the screen around a centred transparent square.
class _ScannerOverlay extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, constraints) {
      final size = constraints.maxWidth * 0.68;
      final top = (constraints.maxHeight - size) / 2 - 40;
      final left = (constraints.maxWidth - size) / 2;

      return Stack(
        children: [
          // Dark tint
          ColorFiltered(
            colorFilter: const ColorFilter.mode(
              Color(0x99000000),
              BlendMode.srcOut,
            ),
            child: Stack(
              children: [
                Container(
                  decoration: const BoxDecoration(
                    color: Colors.black,
                    backgroundBlendMode: BlendMode.dstOut,
                  ),
                ),
                Positioned(
                  left: left,
                  top: top,
                  child: Container(
                    width: size,
                    height: size,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ],
            ),
          ),
          // Corner brackets
          Positioned(
            left: left,
            top: top,
            child: _CornerBrackets(size: size),
          ),
        ],
      );
    });
  }
}

class _CornerBrackets extends StatelessWidget {
  const _CornerBrackets({required this.size});
  final double size;

  @override
  Widget build(BuildContext context) {
    const len = 24.0;
    const thick = 4.0;
    const color = AppColors.primary;
    final r = BorderRadius.circular(3);

    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        children: [
          // Top-left
          Positioned(
              top: 0,
              left: 0,
              child: Container(
                  width: len,
                  height: thick,
                  decoration:
                      BoxDecoration(color: color, borderRadius: r))),
          Positioned(
              top: 0,
              left: 0,
              child: Container(
                  width: thick,
                  height: len,
                  decoration:
                      BoxDecoration(color: color, borderRadius: r))),
          // Top-right
          Positioned(
              top: 0,
              right: 0,
              child: Container(
                  width: len,
                  height: thick,
                  decoration:
                      BoxDecoration(color: color, borderRadius: r))),
          Positioned(
              top: 0,
              right: 0,
              child: Container(
                  width: thick,
                  height: len,
                  decoration:
                      BoxDecoration(color: color, borderRadius: r))),
          // Bottom-left
          Positioned(
              bottom: 0,
              left: 0,
              child: Container(
                  width: len,
                  height: thick,
                  decoration:
                      BoxDecoration(color: color, borderRadius: r))),
          Positioned(
              bottom: 0,
              left: 0,
              child: Container(
                  width: thick,
                  height: len,
                  decoration:
                      BoxDecoration(color: color, borderRadius: r))),
          // Bottom-right
          Positioned(
              bottom: 0,
              right: 0,
              child: Container(
                  width: len,
                  height: thick,
                  decoration:
                      BoxDecoration(color: color, borderRadius: r))),
          Positioned(
              bottom: 0,
              right: 0,
              child: Container(
                  width: thick,
                  height: len,
                  decoration:
                      BoxDecoration(color: color, borderRadius: r))),
        ],
      ),
    );
  }
}
