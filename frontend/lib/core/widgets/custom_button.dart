import 'package:flutter/material.dart';

class CustomButton extends StatefulWidget {
  final String title;
  final Color color;
  final VoidCallback onTap;
  final Widget? icon;

  const CustomButton({
    super.key,
    required this.title,
    required this.color,
    required this.onTap,
    this.icon,
  });

  @override
  State<CustomButton> createState() => _CustomButtonState();
}

class _CustomButtonState extends State<CustomButton> {
  bool isHover = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) {
        setState(() {
          isHover = true;
        });
      },
      onExit: (_) {
        setState(() {
          isHover = false;
        });
      },
      child: AnimatedScale(
        duration: const Duration(milliseconds: 180),
        scale: isHover ? 1.03 : 1,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          height: 72,
          decoration: BoxDecoration(
            color: isHover ? Colors.white : widget.color,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(
              color: widget.color,
              width: 2,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(isHover ? .25 : .12),
                blurRadius: isHover ? 18 : 10,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              borderRadius: BorderRadius.circular(22),
              onTap: widget.onTap,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 22),
                child: Row(
                  children: [
                    Container(
                      width: 46,
                      height: 46,
                      decoration: BoxDecoration(
                        color: isHover
                            ? widget.color.withOpacity(.12)
                            : Colors.white24,
                        shape: BoxShape.circle,
                      ),
                      child: IconTheme(
                        data: IconThemeData(
                          color:
                              isHover ? widget.color : Colors.white,
                          size: 24,
                        ),
                        child: widget.icon ??
                            const Icon(Icons.touch_app),
                      ),
                    ),

                    const SizedBox(width: 18),

                    Expanded(
                      child: Text(
                        widget.title,
                        style: TextStyle(
                          color:
                              isHover ? widget.color : Colors.white,
                          fontSize: 19,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}