import 'package:flutter/material.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:vital_signs_app/core/theme/app_theme.dart';

class SavingLoader extends StatelessWidget {
  final String? message;
  final Color? color;
  final double size;

  const SavingLoader({
    super.key,
    this.message,
    this.color,
    this.size = 50,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppTheme.blackColor.withValues(alpha: 0.7),
      child: Center(
        child: Container(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SpinKitPulsingGrid(
                color: color ?? AppTheme.accentColor,
                size: size,
              ),
              if (message != null) ...[
                const SizedBox(height: 24),
                Text(
                  message!,
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        color: AppTheme.accentColor,
                        decoration: TextDecoration.none,
                      ),
                  textAlign: TextAlign.center,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class ModernLoadingIndicator extends StatelessWidget {
  final String? text;
  final bool isOverlay;

  const ModernLoadingIndicator({
    super.key,
    this.text,
    this.isOverlay = true,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppTheme.blackColor.withValues(alpha: 0.7),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SpinKitFoldingCube(
              color: AppTheme.primaryColor,
              size: 40,
            ),
            if (text != null) ...[
              const SizedBox(height: 16),
              Text(
                text!,
                style: const TextStyle(
                  color: AppTheme.accentColor,
                  fontSize: 14,
                  fontWeight: FontWeight.w900,
                  decoration: TextDecoration.none,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class CircularProgressLoader extends StatefulWidget {
  final String? message;
  final double progress;
  final Color? color;

  const CircularProgressLoader({
    super.key,
    this.message,
    this.progress = 0.0,
    this.color,
  });

  @override
  State<CircularProgressLoader> createState() => _CircularProgressLoaderState();
}

class _CircularProgressLoaderState extends State<CircularProgressLoader>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );
    _animation = Tween<double>(
      begin: 0,
      end: widget.progress,
    ).animate(CurvedAnimation(
      parent: _controller,
      curve: Curves.easeInOut,
    ));
    _controller.forward();
  }

  @override
  void didUpdateWidget(CircularProgressLoader oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.progress != widget.progress) {
      _animation = Tween<double>(
        begin: _animation.value,
        end: widget.progress,
      ).animate(CurvedAnimation(
        parent: _controller,
        curve: Curves.easeInOut,
      ));
      _controller.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppTheme.blackColor.withValues(alpha: 0.7),
      child: Center(
        child: Container(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AnimatedBuilder(
                animation: _animation,
                builder: (context, child) {
                  return Stack(
                    alignment: Alignment.center,
                    children: [
                      SizedBox(
                        width: 80,
                        height: 80,
                        child: CircularProgressIndicator(
                          value: _animation.value,
                          strokeWidth: 6,
                          backgroundColor: Colors.grey.shade200,
                          valueColor: AlwaysStoppedAnimation<Color>(
                            widget.color ?? AppTheme.accentColor,
                          ),
                        ),
                      ),
                      Text(
                        '${(_animation.value * 100).toInt()}%',
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.backgroundColor,
                          decoration: TextDecoration.none,
                        ),
                      ),
                    ],
                  );
                },
              ),
              if (widget.message != null) ...[
                const SizedBox(height: 24),
                Text(
                  widget.message!,
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        color: AppTheme.backgroundColor,
                        decoration: TextDecoration.none,
                      ),
                  textAlign: TextAlign.center,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
