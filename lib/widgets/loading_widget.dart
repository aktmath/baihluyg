import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class LoadingWidget extends StatefulWidget {
  final String? message;
  final bool showMessage;
  final Color? color;
  final double size;

  const LoadingWidget({
    Key? key,
    this.message,
    this.showMessage = true,
    this.color,
    this.size = 36.0,
  }) : super(key: key);

  @override
  _LoadingWidgetState createState() => _LoadingWidgetState();
}

class _LoadingWidgetState extends State<LoadingWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: Duration(seconds: 1),
      vsync: this,
    )..repeat();

    _animation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(_animationController);
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        SizedBox(
          width: widget.size,
          height: widget.size,
          child: CircularProgressIndicator(
            strokeWidth: 3,
            valueColor: AlwaysStoppedAnimation<Color>(
              widget.color ?? AppTheme.primaryColor,
            ),
          ),
        ),
        if (widget.showMessage) ...[
          SizedBox(height: 16),
          Text(
            widget.message ?? 'Yükleniyor...',
            style: TextStyle(
              color: AppTheme.textSecondary,
              fontSize: 14,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ],
    );
  }
}

// Minimal loading widget for buttons
class ButtonLoadingWidget extends StatelessWidget {
  final Color? color;
  final double size;

  const ButtonLoadingWidget({
    Key? key,
    this.color,
    this.size = 20.0,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CircularProgressIndicator(
        strokeWidth: 2,
        valueColor: AlwaysStoppedAnimation<Color>(
          color ?? Colors.white,
        ),
      ),
    );
  }
}

// Full screen loading overlay
class LoadingOverlay extends StatelessWidget {
  final String? message;
  final bool isVisible;
  final Widget child;

  const LoadingOverlay({
    Key? key,
    this.message,
    this.isVisible = false,
    required this.child,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        child,
        if (isVisible)
          Container(
            color: Colors.black54,
            child: Center(
              child: Container(
                padding: EdgeInsets.all(32),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: LoadingWidget(
                  message: message ?? 'Yükleniyor...',
                ),
              ),
            ),
          ),
      ],
    );
  }
}

// Shimmer loading effect for lists
class ShimmerLoading extends StatefulWidget {
  final double width;
  final double height;
  final BorderRadius? borderRadius;

  const ShimmerLoading({
    Key? key,
    required this.width,
    required this.height,
    this.borderRadius,
  }) : super(key: key);

  @override
  _ShimmerLoadingState createState() => _ShimmerLoadingState();
}

class _ShimmerLoadingState extends State<ShimmerLoading>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: Duration(milliseconds: 1500),
      vsync: this,
    )..repeat();

    _animation = Tween<double>(
      begin: -1.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOut,
    ));
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: widget.width,
      height: widget.height,
      decoration: BoxDecoration(
        borderRadius: widget.borderRadius ?? BorderRadius.circular(8),
        color: Colors.grey[300],
      ),
      child: AnimatedBuilder(
        animation: _animation,
        builder: (context, child) {
          return ClipRRect(
            borderRadius: widget.borderRadius ?? BorderRadius.circular(8),
            child: Stack(
              children: [
                Positioned.fill(
                  child: Container(
                    color: Colors.grey[300],
                  ),
                ),
                Positioned(
                  left: _animation.value * widget.width,
                  child: Container(
                    width: widget.width * 0.3,
                    height: widget.height,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          Colors.transparent,
                          Colors.white.withOpacity(0.5),
                          Colors.transparent,
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

// Skeleton loading for cards
class SkeletonCard extends StatelessWidget {
  final double? height;

  const SkeletonCard({
    Key? key,
    this.height,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ShimmerLoading(
              width: double.infinity,
              height: 20,
              borderRadius: BorderRadius.circular(4),
            ),
            SizedBox(height: 8),
            ShimmerLoading(
              width: 200,
              height: 16,
              borderRadius: BorderRadius.circular(4),
            ),
            SizedBox(height: 12),
            Row(
              children: [
                ShimmerLoading(
                  width: 60,
                  height: 60,
                  borderRadius: BorderRadius.circular(8),
                ),
                SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ShimmerLoading(
                        width: double.infinity,
                        height: 16,
                        borderRadius: BorderRadius.circular(4),
                      ),
                      SizedBox(height: 8),
                      ShimmerLoading(
                        width: 120,
                        height: 14,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// Loading states for different scenarios
enum LoadingState {
  initial,
  loading,
  loaded,
  error,
  empty,
}

// Generic loading state widget
class LoadingStateWidget extends StatelessWidget {
  final LoadingState state;
  final Widget loadingWidget;
  final Widget loadedWidget;
  final Widget errorWidget;
  final Widget emptyWidget;
  final String? loadingMessage;
  final String? errorMessage;
  final String? emptyMessage;
  final VoidCallback? onRetry;

  const LoadingStateWidget({
    Key? key,
    required this.state,
    required this.loadedWidget,
    this.loadingWidget = const LoadingWidget(),
    Widget? errorWidget,
    Widget? emptyWidget,
    this.loadingMessage,
    this.errorMessage,
    this.emptyMessage,
    this.onRetry,
  })  : errorWidget = errorWidget ?? const SizedBox.shrink(),
        emptyWidget = emptyWidget ?? const SizedBox.shrink(),
        super(key: key);

  @override
  Widget build(BuildContext context) {
    switch (state) {
      case LoadingState.initial:
      case LoadingState.loading:
        return loadingWidget is LoadingWidget
            ? LoadingWidget(message: loadingMessage)
            : loadingWidget;

      case LoadingState.loaded:
        return loadedWidget;

      case LoadingState.error:
        return errorWidget != const SizedBox.shrink()
            ? errorWidget
            : _buildErrorWidget(context);

      case LoadingState.empty:
        return emptyWidget != const SizedBox.shrink()
            ? emptyWidget
            : _buildEmptyWidget(context);
    }
  }

  Widget _buildErrorWidget(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.error_outline,
            size: 64,
            color: AppTheme.errorColor,
          ),
          SizedBox(height: 16),
          Text(
            errorMessage ?? 'Bir hata oluştu',
            style: Theme.of(context).textTheme.titleMedium,
            textAlign: TextAlign.center,
          ),
          if (onRetry != null) ...[
            SizedBox(height: 16),
            ElevatedButton(
              onPressed: onRetry,
              child: Text('Tekrar Dene'),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildEmptyWidget(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.inbox_outlined,
            size: 64,
            color: AppTheme.textHint,
          ),
          SizedBox(height: 16),
          Text(
            emptyMessage ?? 'Hiçbir veri bulunamadı',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: AppTheme.textSecondary,
                ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
