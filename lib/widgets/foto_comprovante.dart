import 'dart:typed_data';

import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/hc_theme.dart';

/// Comprovante de registro da entrega: foto do colaborador recebendo os EPIs,
/// tirada na hora pela câmera ou escolhida da galeria.
class FotoComprovante extends StatelessWidget {
  final Uint8List? foto;
  final ValueChanged<Uint8List?> onAlterar;

  const FotoComprovante({
    super.key,
    required this.foto,
    required this.onAlterar,
  });

  Future<void> _escolher(BuildContext context, ImageSource origem) async {
    try {
      // Reduz a imagem para não pesar no banco: o comprovante não precisa de
      // resolução máxima.
      final arquivo = await ImagePicker().pickImage(
        source: origem,
        maxWidth: 1280,
        maxHeight: 1280,
        imageQuality: 75,
        preferredCameraDevice: CameraDevice.rear,
      );
      if (arquivo == null) return;
      onAlterar(await arquivo.readAsBytes());
    } catch (_) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Não foi possível acessar a câmera.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final botoes = Row(
      children: [
        Expanded(
          child: OutlinedButton.icon(
            onPressed: () => _escolher(context, ImageSource.camera),
            icon: const Icon(Icons.photo_camera_outlined),
            label: Text(foto == null ? 'Tirar foto' : 'Tirar outra'),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: OutlinedButton.icon(
            onPressed: () => _escolher(context, ImageSource.gallery),
            icon: const Icon(Icons.photo_library_outlined),
            label: const Text('Galeria'),
          ),
        ),
      ],
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          height: 220,
          decoration: BoxDecoration(
            color: HcColors.surface2,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: HcColors.line, width: 1.2),
          ),
          clipBehavior: Clip.antiAlias,
          child: foto == null
              ? InkWell(
                  onTap: () => _escolher(context, ImageSource.camera),
                  child: const Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.add_a_photo_outlined,
                        size: 40,
                        color: HcColors.inkMuted,
                      ),
                      SizedBox(height: 8),
                      Text(
                        'Adicione a foto do colaborador',
                        style: TextStyle(color: HcColors.inkMuted),
                      ),
                    ],
                  ),
                )
              : Stack(
                  fit: StackFit.expand,
                  children: [
                    Image.memory(foto!, fit: BoxFit.cover),
                    Positioned(
                      top: 6,
                      right: 6,
                      child: IconButton.filledTonal(
                        tooltip: 'Remover foto',
                        onPressed: () => onAlterar(null),
                        icon: const Icon(Icons.close),
                      ),
                    ),
                  ],
                ),
        ),
        const SizedBox(height: 10),
        botoes,
      ],
    );
  }
}
