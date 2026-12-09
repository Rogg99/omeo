import 'package:flutter/material.dart';
import 'package:omeo/core/theme/omeo_theme.dart';
import 'package:omeo_api/omeo_api.dart' as api show Image;

/// Image renvoyée par l'API (couverture, photo de recette ou de plante), avec
/// un fond neutre en attendant ou en cas d'échec.
class RemoteImage extends StatelessWidget {
  const RemoteImage(this.image, {super.key, this.height, this.width});

  final api.Image? image;
  final double? height;
  final double? width;

  @override
  Widget build(BuildContext context) {
    final placeholder = ColoredBox(color: context.omeo.surface2);
    final url = image?.url;
    return SizedBox(
      height: height,
      width: width,
      child: url == null
          ? placeholder
          : Image.network(
              url,
              fit: BoxFit.cover,
              excludeFromSemantics: true,
              errorBuilder: (_, _, _) => placeholder,
              loadingBuilder: (_, child, progress) =>
                  progress == null ? child : placeholder,
            ),
    );
  }
}
