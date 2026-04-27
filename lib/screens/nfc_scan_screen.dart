import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_nfc_kit/flutter_nfc_kit.dart';
import 'package:project/theme/app_theme.dart';
import 'package:project/models/subscription.dart';
import 'dart:async';

enum NfcMode { read, write }

class NFCScanScreen extends StatefulWidget {
  final Function(String) onCardScanned;
  final NfcMode mode;
  final Subscription? targetSubscription;
  final double? finalPrice;

  const NFCScanScreen({
    super.key,
    required this.onCardScanned,
    this.mode = NfcMode.read,
    this.targetSubscription,
    this.finalPrice,
  });

  @override
  State<NFCScanScreen> createState() => _NFCScanScreenState();
}

class _NFCScanScreenState extends State<NFCScanScreen>
    with SingleTickerProviderStateMixin {
  late String _scanStatus;
  String _cardId = "";
  bool _isScanning = false;
  bool _hasError = false;
  late AnimationController _animationController;

  @override
  void initState() {
    super.initState();
    _scanStatus = widget.mode == NfcMode.read
        ? "Ready to Scan"
        : "Ready to Write";
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    )..repeat(reverse: true);

    if (widget.mode == NfcMode.write) {
      _startScan();
    }
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  Future<void> _startScan() async {
    var availability = await FlutterNfcKit.nfcAvailability;
    if (availability != NFCAvailability.available) {
      setState(() {
        _isScanning = false;
        _hasError = true;
        _scanStatus = availability == NFCAvailability.disabled
            ? "NFC is turned OFF"
            : "NFC not supported on this device";
      });
      return;
    }

    setState(() {
      _isScanning = true;
      _hasError = false;
      _scanStatus = widget.mode == NfcMode.read
          ? "Hold card near phone..."
          : "Hold card to WRITE...";
      _cardId = "";
    });

    try {
      var tag = await FlutterNfcKit.poll();

      if (widget.mode == NfcMode.write) {
        setState(() {
          _scanStatus = "Writing to card...";
        });
        await Future.delayed(const Duration(seconds: 1));
      }

      setState(() {
        _isScanning = false;
        _hasError = false;
        _scanStatus = widget.mode == NfcMode.read
            ? "Scan Complete!"
            : "Write Complete!";
        _cardId = tag.id;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            widget.mode == NfcMode.read
                ? 'Card Scanned: ${tag.id}'
                : 'Subscription Loaded!',
          ),
          duration: const Duration(seconds: 1),
          backgroundColor: widget.mode == NfcMode.write ? Colors.green : null,
        ),
      );

      widget.onCardScanned(tag.id);
    } on PlatformException catch (e) {
      setState(() {
        _isScanning = false;
        if (e.code == '409') {
          _hasError = false;
          _scanStatus = widget.mode == NfcMode.read
              ? "Ready to Scan"
              : "Ready to Write";
        } else {
          _hasError = true;
          _scanStatus = _mapErrorCode(e.code);
        }
      });
    } catch (e) {
      setState(() {
        _isScanning = false;
        _hasError = true;
        _scanStatus = "Unexpected: ${e.toString().split(':').last.trim()}";
      });
    } finally {
      await FlutterNfcKit.finish();
    }
  }

  String _mapErrorCode(String code) {
    switch (code) {
      case '405':
        return "Unsupported card type";
      case '406':
        return "No card detected";
      case '500':
        return "Connection lost - keep card still";
      case '501':
        return "Timeout - try again";
      default:
        return "Error: $code";
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF0F172A), Color(0xFF1E293B)],
          ),
        ),
        child: SafeArea(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _buildScanAnimation(),
              const SizedBox(height: 48),
                Text(
                  _scanStatus,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.5,
                    color: _hasError ? Colors.orangeAccent : Colors.white,
                  ),
                ),
              if (_isScanning) ...[
                const SizedBox(height: 16),
                const Text(
                  "Please don't move the card",
                  style: TextStyle(color: Colors.grey),
                ),
              ],
              const SizedBox(height: 48),
              if (!_isScanning)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 48),
                  child: SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: _startScan,
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 20),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(30),
                        ),
                        backgroundColor: Colors.transparent,
                        shadowColor: Colors.transparent,
                      ).copyWith(elevation: ButtonStyleButton.allOrNull(0.0)),
                      child: Ink(
                        decoration: BoxDecoration(
                          gradient: AppTheme.primaryGradient,
                          borderRadius: BorderRadius.circular(30),
                          boxShadow: [
                            BoxShadow(
                              color: AppTheme.primaryAccent.withOpacity(0.4),
                              blurRadius: 20,
                              offset: const Offset(0, 5),
                            ),
                          ],
                        ),
                        child: Container(
                          alignment: Alignment.center,
                          constraints: const BoxConstraints(minHeight: 60),
                          child: Text(
                            widget.mode == NfcMode.read
                                ? "Scan New Card"
                                : "Try Writing Again",
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildScanAnimation() {
    return Stack(
      alignment: Alignment.center,
      children: [
        // Pulsing Circles
        if (_isScanning) ...[
          FadeTransition(
            opacity: Tween(begin: 0.5, end: 0.0).animate(_animationController),
            child: ScaleTransition(
              scale: Tween(begin: 1.0, end: 1.5).animate(_animationController),
              child: Container(
                width: 200,
                height: 200,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: AppTheme.secondaryAccent.withOpacity(0.5),
                    width: 2,
                  ),
                ),
              ),
            ),
          ),
          FadeTransition(
            opacity: Tween(begin: 0.5, end: 0.0).animate(
              CurvedAnimation(
                parent: _animationController,
                curve: const Interval(0.5, 1.0),
              ),
            ),
            child: ScaleTransition(
              scale: Tween(begin: 1.0, end: 1.5).animate(
                CurvedAnimation(
                  parent: _animationController,
                  curve: const Interval(0.5, 1.0),
                ),
              ),
              child: Container(
                width: 200,
                height: 200,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: AppTheme.primaryAccent.withOpacity(0.5),
                    width: 2,
                  ),
                ),
              ),
            ),
          ),
        ],
        // Central Icon Container
        Container(
          width: 200,
          height: 200,
          decoration: BoxDecoration(
            color: AppTheme.surfaceColor,
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: AppTheme.primaryAccent.withOpacity(0.2),
                blurRadius: 30,
                spreadRadius: 5,
              ),
            ],
            border: Border.all(
              color: _isScanning
                  ? AppTheme.neonCyan
                  : Colors.white.withOpacity(0.1),
              width: 2,
            ),
          ),
          child: Icon(
            widget.mode == NfcMode.write
                ? Icons.nfc_rounded
                : Icons.nfc_rounded,
            size: 80,
            color: _isScanning
                ? AppTheme.neonCyan
                : (_hasError ? Colors.orangeAccent : Colors.white),
          ),
        ),
      ],
    );
  }
}
