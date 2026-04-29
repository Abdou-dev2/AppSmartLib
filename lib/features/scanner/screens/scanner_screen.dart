import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:permission_handler/permission_handler.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/network/api_client.dart';
import '../../../core/constants/app_constants.dart';

class ScannerScreen extends StatefulWidget {
  const ScannerScreen({super.key});

  @override
  State<ScannerScreen> createState() => _ScannerScreenState();
}

class _ScannerScreenState extends State<ScannerScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _scanAnim;
  bool _isEmprunt = true;
  bool _isProcessing = false;
  String? _userRole;
  String? _cameraError;
  bool _torchOn = false;  // État manuel de la lampe

  final MobileScannerController _scannerController = MobileScannerController(
    facing: CameraFacing.back,
    torchEnabled: false,
    detectionSpeed: DetectionSpeed.noDuplicates,
  );
  final _storage = const FlutterSecureStorage();

  @override
  void initState() {
    super.initState();
    _scanAnim = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);
    _loadUserRole();
    _initCamera();
  }

  Future<void> _loadUserRole() async {
    final role = await _storage.read(key: AppConstants.userRoleKey);
    setState(() => _userRole = role);
  }

  Future<void> _initCamera() async {
    final status = await Permission.camera.request();
    if (!status.isGranted) {
      setState(() => _cameraError = 'Permission caméra refusée');
    } else {
      try {
        await _scannerController.start();
      } catch (e) {
        setState(() => _cameraError = e.toString());
      }
    }
  }

  void _toggleTorch() {
    _scannerController.toggleTorch();
    setState(() {
      _torchOn = !_torchOn;
    });
  }

  Future<void> _handleBarcode(String code) async {
    if (_isProcessing) return;
    setState(() => _isProcessing = true);
    await _scannerController.stop();

    try {
      if (_isEmprunt) {
        await ApiClient.instance.post(
          AppConstants.emprunterEndpoint ,
          data: {'code_inventaire': code},
        );
        _showSuccess('📖 Emprunt réussi');
      } else {
        if (_userRole == 'BIBLIOTHECAIRE' || _userRole == 'ADMIN') {
          await ApiClient.instance.post(
            AppConstants.demanderRetourEndpoint,
            data: {'code_inventaire': code},
          );
          _showSuccess('↩ Retour validé');
        } else {
          await ApiClient.instance.post(
            AppConstants.demanderRetourEndpoint,
            data: {'code_inventaire': code},
          );
          _showSuccess('📤 Demande envoyée');
        }
      }
    } catch (e) {
      String msg = e.toString().replaceFirst('Exception: ', '');
      if (msg.contains('404')) msg = 'Code introuvable';
      if (msg.contains('400')) msg = 'Action impossible';
      if (msg.contains('403')) msg = 'Non autorisé';
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(msg), backgroundColor: Colors.red),
        );
      }
    } finally {
      await _scannerController.start();
      if (mounted) setState(() => _isProcessing = false);
    }
  }

  void _showSuccess(String message) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: AppColors.green,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  @override
  void dispose() {
    _scanAnim.dispose();
    _scannerController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          if (_cameraError != null)
            Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error, color: Colors.white, size: 48),
                  const SizedBox(height: 16),
                  Text(_cameraError!, style: const TextStyle(color: Colors.white)),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: _initCamera,
                    child: const Text('Réessayer'),
                  ),
                ],
              ),
            )
          else
            MobileScanner(
              controller: _scannerController,
              onDetect: (capture) {
                if (_isProcessing) return;
                final barcode = capture.barcodes.first;
                if (barcode.rawValue != null) {
                  _handleBarcode(barcode.rawValue!);
                }
              },
            ),
          if (_cameraError == null) _buildScannerOverlay(),
        ],
      ),
    );
  }

  Widget _buildScannerOverlay() {
    return Stack(
      children: [
        // Cadre de scan animé
        Center(
          child: AnimatedBuilder(
            animation: _scanAnim,
            builder: (_, __) => Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 250,
                  height: 250,
                  decoration: BoxDecoration(
                    border: Border.all(color: AppColors.primary.withOpacity(0.8), width: 2),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Stack(
                    children: [
                      ..._buildCorners(),
                      Positioned(
                        top: _scanAnim.value * 230,
                        left: 0,
                        right: 0,
                        child: Container(
                          height: 2,
                          decoration: const BoxDecoration(
                            gradient: LinearGradient(colors: [
                              Colors.transparent,
                              AppColors.primary,
                              AppColors.primary,
                              Colors.transparent,
                            ]),
                          ),
                        ),
                      ),
                      if (_isProcessing)
                        const Center(child: CircularProgressIndicator(color: AppColors.primary)),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                Text(
                  _isProcessing ? '⏳ Traitement...' : 'Placez le QR Code dans le cadre',
                  style: const TextStyle(color: Colors.white, fontSize: 14),
                ),
              ],
            ),
          ),
        ),
        // Barre supérieure (retour + lampe)
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              child: Row(
                children: [
                  _GlassBtn(
                    icon: Icons.arrow_back,
                    onTap: () => Navigator.pop(context),
                  ),
                  const Expanded(
                    child: Center(
                      child: Text(
                        'Scanner QR Code',
                        style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 16),
                      ),
                    ),
                  ),
                  _GlassBtn(
                    icon: _torchOn ? Icons.flash_on : Icons.flash_off,
                    onTap: _toggleTorch,
                  ),
                ],
              ),
            ),
          ),
        ),
        // Sélecteur Emprunt / Retour
        Positioned(
          top: 110,
          left: 0,
          right: 0,
          child: Center(
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.1),
                borderRadius: BorderRadius.circular(20),
              ),
              padding: const EdgeInsets.all(3),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _ModeChip(
                    label: '📖 Emprunt',
                    active: _isEmprunt,
                    onTap: () => setState(() => _isEmprunt = true),
                  ),
                  const SizedBox(width: 4),
                  _ModeChip(
                    label: '↩️ Retour',
                    active: !_isEmprunt,
                    onTap: () => setState(() => _isEmprunt = false),
                  ),
                ],
              ),
            ),
          ),
        ),
        // Bouton décoratif en bas
        Positioned(
          bottom: 0,
          left: 0,
          right: 0,
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(32),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (_isProcessing)
                    const SizedBox(width: 76, height: 76, child: CircularProgressIndicator(color: Colors.white))
                  else
                    Container(
                      width: 76,
                      height: 76,
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(colors: AppColors.gradientPrimary),
                        shape: BoxShape.circle,
                        boxShadow: [BoxShadow(color: AppColors.primary.withOpacity(0.5), blurRadius: 24)],
                      ),
                      child: const Center(child: Text('📷', style: TextStyle(fontSize: 30))),
                    ),
                  const SizedBox(height: 12),
                  const Text('Scannez un QR Code', style: TextStyle(color: Colors.white70, fontSize: 12)),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  List<Widget> _buildCorners() {
    const c = AppColors.primary;
    const w = 22.0;
    const t = 3.0;
    return [
      Positioned(top: 0, left: 0, child: Container(width: w, height: t, color: c)),
      Positioned(top: 0, left: 0, child: Container(width: t, height: w, color: c)),
      Positioned(top: 0, right: 0, child: Container(width: w, height: t, color: c)),
      Positioned(top: 0, right: 0, child: Container(width: t, height: w, color: c)),
      Positioned(bottom: 0, left: 0, child: Container(width: w, height: t, color: c)),
      Positioned(bottom: 0, left: 0, child: Container(width: t, height: w, color: c)),
      Positioned(bottom: 0, right: 0, child: Container(width: w, height: t, color: c)),
      Positioned(bottom: 0, right: 0, child: Container(width: t, height: w, color: c)),
    ];
  }
}

// ──────────────── Widgets auxiliaires ────────────────
class _GlassBtn extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  const _GlassBtn({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.12),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(icon, color: Colors.white, size: 20),
      ),
    );
  }
}

class _ModeChip extends StatelessWidget {
  final String label;
  final bool active;
  final VoidCallback onTap;
  const _ModeChip({required this.label, required this.active, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
        decoration: BoxDecoration(
          color: active ? AppColors.primary : Colors.transparent,
          borderRadius: BorderRadius.circular(17),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: active ? Colors.white : Colors.white70,
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}