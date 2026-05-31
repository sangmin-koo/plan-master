import 'package:flutter/material.dart';

/// 오른쪽 = 파랑 O, 왼쪽 = 빨강 X 슬라이드 토글
class SlideToggle extends StatefulWidget {
  final bool? value; // null=미선택, true=O, false=X
  final ValueChanged<bool> onChanged;
  final double width;
  final double height;

  const SlideToggle({
    super.key,
    required this.value,
    required this.onChanged,
    this.width = 64,
    this.height = 30,
  });

  @override
  State<SlideToggle> createState() => _SlideToggleState();
}

class _SlideToggleState extends State<SlideToggle>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;
  // drag tracking handled via animation controller

  static const Color _blueColor = Color(0xFF4A90D9);
  static const Color _redColor = Color(0xFFE85D5D);
  static const Color _neutralColor = Color(0xFFDDDDDD);

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 200),
      value: widget.value == null ? 0.5 : (widget.value! ? 1.0 : 0.0),
    );
    _animation = _controller.view;
  }

  @override
  void didUpdateWidget(SlideToggle oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.value != widget.value) {
      if (widget.value == null) {
        _controller.animateTo(0.5);
      } else if (widget.value!) {
        _controller.animateTo(1.0);
      } else {
        _controller.animateTo(0.0);
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Color get _trackColor {
    if (widget.value == null) return _neutralColor;
    return widget.value! ? _blueColor : _redColor;
  }

  String get _label {
    if (widget.value == null) return '';
    return widget.value! ? 'O' : 'X';
  }

  void _handleTap() {
    // 탭 시 반대 상태로 토글
    if (widget.value == null || widget.value == false) {
      widget.onChanged(true);
    } else {
      widget.onChanged(false);
    }
  }

  void _handleDragStart(DragStartDetails details) {
    // drag start tracked by animation controller position
  }

  void _handleDragEnd(DragEndDetails details) {
    final dragDelta = details.velocity.pixelsPerSecond.dx;
    if (dragDelta > 50) {
      widget.onChanged(true); // 오른쪽 → O
    } else if (dragDelta < -50) {
      widget.onChanged(false); // 왼쪽 → X
    } else {
      // 드래그 거리로 판단
      final currentPos = _animation.value;
      if (currentPos > 0.5) {
        widget.onChanged(true);
      } else {
        widget.onChanged(false);
      }
    }
  }

  void _handleDragUpdate(DragUpdateDetails details) {
    final delta = details.delta.dx;
    final newValue = (_controller.value + delta / widget.width).clamp(0.0, 1.0);
    _controller.value = newValue;
  }

  @override
  Widget build(BuildContext context) {
    final thumbSize = widget.height - 6;
    final thumbTravel = widget.width - thumbSize - 6;

    return GestureDetector(
      onTap: _handleTap,
      onHorizontalDragStart: _handleDragStart,
      onHorizontalDragUpdate: _handleDragUpdate,
      onHorizontalDragEnd: _handleDragEnd,
      child: AnimatedBuilder(
        animation: _animation,
        builder: (context, child) {
          return Container(
            width: widget.width,
            height: widget.height,
            decoration: BoxDecoration(
              color: _trackColor,
              borderRadius: BorderRadius.circular(widget.height / 2),
            ),
            child: Stack(
              children: [
                // 라벨 텍스트
                if (widget.value != null)
                  Positioned(
                    left: widget.value! ? 8 : null,
                    right: widget.value! ? null : 8,
                    top: 0,
                    bottom: 0,
                    child: Center(
                      child: Text(
                        _label,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                // 슬라이딩 썸
                Positioned(
                  left: 3 + _animation.value * thumbTravel,
                  top: 3,
                  child: Container(
                    width: thumbSize,
                    height: thumbSize,
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black12,
                          blurRadius: 2,
                          offset: Offset(0, 1),
                        ),
                      ],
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
