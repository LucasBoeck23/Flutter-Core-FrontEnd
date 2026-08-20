import 'package:core_frontend/core_frontend.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('AppStrings.contrastPairLabel', () {
    test('mapeia pares conhecidos', () {
      expect(AppStrings.contrastPairLabel('primary'),
          'Cor primária com seu texto');
      expect(AppStrings.contrastPairLabel('surface'),
          'Superfície dos cartões com seu texto');
      expect(AppStrings.contrastPairLabel('background'),
          'Fundo da tela com seu texto');
      expect(AppStrings.contrastPairLabel('error'), 'Cor de erro com seu texto');
    });

    test('retorna a chave para par desconhecido', () {
      expect(AppStrings.contrastPairLabel('inexistente'), 'inexistente');
    });
  });

  group('AppStrings.contrastRatioValue', () {
    test('formata com vírgula como separador decimal', () {
      expect(AppStrings.contrastRatioValue(4.5), 'contraste 4,5 (mínimo 4,5)');
      expect(AppStrings.contrastRatioValue(3.21), 'contraste 3,2 (mínimo 4,5)');
    });
  });

  group('AppStrings.fontScaleValue', () {
    test('formata com vírgula e sufixo x', () {
      expect(AppStrings.fontScaleValue(1.0), '1,00x');
      expect(AppStrings.fontScaleValue(0.85), '0,85x');
      expect(AppStrings.fontScaleValue(1.5), '1,50x');
    });
  });

  group('AppStrings.tabLabelForRole', () {
    test('mapeia roles conhecidos para PT-BR', () {
      expect(AppStrings.tabLabelForRole(UiRole.header), 'Cabeçalho');
      expect(AppStrings.tabLabelForRole(UiRole.hero), 'Destaque');
      expect(AppStrings.tabLabelForRole(UiRole.body), 'Conteúdo');
      expect(AppStrings.tabLabelForRole(UiRole.carousel), 'Carrossel');
      expect(AppStrings.tabLabelForRole(UiRole.grid), 'Grade');
      expect(AppStrings.tabLabelForRole(UiRole.list), 'Lista');
      expect(AppStrings.tabLabelForRole(UiRole.card), 'Cartão');
    });

    test('retorna o nome bruto para role sem tradução', () {
      expect(AppStrings.tabLabelForRole(UiRole.searchBar), 'searchBar');
      expect(AppStrings.tabLabelForRole(UiRole.actions), 'actions');
    });
  });
}
