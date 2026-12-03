import 'package:material_ui/material_ui.dart';

import '../data/models.dart';

/// Ícone de cada categoria de EPI (fica fora do modelo para não importar UI).
extension CategoriaEpiIcone on CategoriaEpi {
  IconData get icone => switch (this) {
    CategoriaEpi.cabeca => Icons.construction,
    CategoriaEpi.olhosFace => Icons.visibility_outlined,
    CategoriaEpi.auditiva => Icons.hearing,
    CategoriaEpi.respiratoria => Icons.masks_outlined,
    CategoriaEpi.maosBracos => Icons.back_hand_outlined,
    CategoriaEpi.pesPernas => Icons.hiking,
    CategoriaEpi.troncoCorpo => Icons.checkroom,
    CategoriaEpi.quedas => Icons.height,
    CategoriaEpi.outros => Icons.category_outlined,
  };
}
