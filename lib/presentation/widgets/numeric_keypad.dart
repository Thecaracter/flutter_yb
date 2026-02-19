import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';

class NumericKeypad extends StatelessWidget {
  final Function(String) onKeyPressed;
  final VoidCallback onBackspace;

  const NumericKeypad({
    Key? key,
    required this.onKeyPressed,
    required this.onBackspace,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.of(context).size.width < 600;
    final keySize = isMobile ? 60.0 : 70.0;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _KeypadButton(
                label: '1',
                size: keySize,
                onPressed: () => onKeyPressed('1'),
              ),
              _KeypadButton(
                label: '2',
                sublabel: 'ABC',
                size: keySize,
                onPressed: () => onKeyPressed('2'),
              ),
              _KeypadButton(
                label: '3',
                sublabel: 'DEF',
                size: keySize,
                onPressed: () => onKeyPressed('3'),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _KeypadButton(
                label: '4',
                sublabel: 'GHI',
                size: keySize,
                onPressed: () => onKeyPressed('4'),
              ),
              _KeypadButton(
                label: '5',
                sublabel: 'JKL',
                size: keySize,
                onPressed: () => onKeyPressed('5'),
              ),
              _KeypadButton(
                label: '6',
                sublabel: 'MNO',
                size: keySize,
                onPressed: () => onKeyPressed('6'),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _KeypadButton(
                label: '7',
                sublabel: 'PQRS',
                size: keySize,
                onPressed: () => onKeyPressed('7'),
              ),
              _KeypadButton(
                label: '8',
                sublabel: 'TUV',
                size: keySize,
                onPressed: () => onKeyPressed('8'),
              ),
              _KeypadButton(
                label: '9',
                sublabel: 'WXYZ',
                size: keySize,
                onPressed: () => onKeyPressed('9'),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _KeypadButton(
                label: '0',
                size: keySize,
                onPressed: () => onKeyPressed('0'),
              ),
              _BackspaceButton(size: keySize, onPressed: onBackspace),
            ],
          ),
        ],
      ),
    );
  }
}

class _KeypadButton extends StatelessWidget {
  final String label;
  final String? sublabel;
  final double size;
  final VoidCallback onPressed;

  const _KeypadButton({
    Key? key,
    required this.label,
    this.sublabel,
    required this.size,
    required this.onPressed,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onPressed,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: AppColors.grey100,
          border: Border.all(color: AppColors.grey300),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              label,
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
            if (sublabel != null) ...[
              const SizedBox(height: 2),
              Text(
                sublabel!,
                style: TextStyle(
                  fontSize: 10,
                  color: AppColors.grey600,
                  letterSpacing: 1,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _BackspaceButton extends StatelessWidget {
  final double size;
  final VoidCallback onPressed;

  const _BackspaceButton({
    Key? key,
    required this.size,
    required this.onPressed,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onPressed,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: AppColors.grey100,
          border: Border.all(color: AppColors.grey300),
        ),
        child: Icon(
          Icons.backspace_outlined,
          color: AppColors.textPrimary,
          size: 24,
        ),
      ),
    );
  }
}
