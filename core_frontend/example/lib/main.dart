import 'package:core_frontend/core_frontend.dart';
import 'package:flutter/material.dart';

void main() {
  runApp(const ExampleEntry());
}

class ExampleEntry extends StatefulWidget {
  const ExampleEntry({super.key});

  @override
  State<ExampleEntry> createState() => _ExampleEntryState();
}

enum ConfigMode { open, curated }

class _ExampleEntryState extends State<ExampleEntry> {
  ConfigMode _mode = ConfigMode.open;

  static const VisualConfig _openConfig = VisualConfig.open;

  static const VisualConfig _curatedConfig = VisualConfig(
    themePresets: <String>['light', 'dark'],
    colorPaletteByPreset: <String, List<Color>>{
      'light': <Color>[
        AppColors.white,
        AppColors.beigeLight,
        AppColors.beigeMid,
      ],
      'dark': <Color>[
        AppColors.grayDarkest,
        AppColors.violetDeep,
        AppColors.violetMid,
      ],
    },
    fontScaleRange: ScaleRange(min: 1.0, max: 1.3, step: 0.05),
    layoutPresets: <String>['classic_feed'],
  );

  @override
  Widget build(BuildContext context) {
    return CoreApp(
      visual: _mode == ConfigMode.open ? _openConfig : _curatedConfig,
      // Liga overlay de performance: 2 gráficos no topo (UI + raster).
      // Cada barra abaixo da linha vermelha = frame dentro do orçamento
      // de 16ms (60fps). Acima da linha = frame perdido.
      showPerformanceOverlay: true,
      home: ShopApp(
        mode: _mode,
        onModeChanged: (ConfigMode next) => setState(() => _mode = next),
      ),
    );
  }
}

class ShopApp extends StatefulWidget {
  const ShopApp({
    super.key,
    required this.mode,
    required this.onModeChanged,
  });

  final ConfigMode mode;
  final ValueChanged<ConfigMode> onModeChanged;

  @override
  State<ShopApp> createState() => _ShopAppState();
}

class _ShopAppState extends State<ShopApp> {
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    return CoreAppShell(
      destinations: const <CoreAppShellDestination>[
        CoreAppShellDestination(
          icon: Icon(Icons.storefront_outlined),
          selectedIcon: Icon(Icons.storefront),
          label: 'Loja',
        ),
        CoreAppShellDestination(
          icon: Icon(Icons.tune_outlined),
          selectedIcon: Icon(Icons.tune),
          label: 'Configurações',
        ),
      ],
      selectedIndex: _selectedIndex,
      onDestinationSelected: (int index) =>
          setState(() => _selectedIndex = index),
      appBar: AppBar(
        title: Text(_selectedIndex == 0 ? 'Loja' : 'Configurações Visuais'),
        actions: <Widget>[
          PopupMenuButton<ConfigMode>(
            tooltip: 'Modo da Visual Config',
            initialValue: widget.mode,
            onSelected: widget.onModeChanged,
            icon: const Icon(Icons.security),
            itemBuilder: (BuildContext _) =>
                <PopupMenuEntry<ConfigMode>>[
              const PopupMenuItem<ConfigMode>(
                value: ConfigMode.open,
                child: Text('Open (tudo liberado)'),
              ),
              const PopupMenuItem<ConfigMode>(
                value: ConfigMode.curated,
                child: Text('Curated (restrito)'),
              ),
            ],
          ),
        ],
      ),
      body: _selectedIndex == 0 ? const HomeScreen() : const SettingsScreen(),
    );
  }
}

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: CoreLayout(
        preset: CoreLayoutPreset.byName('classic_feed'),
        slots: <String, Widget>{
          'header': const _PromoHero(),
          'primary': const _Showcase(),
          'footer': const _Footer(),
        },
      ),
    );
  }
}

class _PromoHero extends StatelessWidget {
  const _PromoHero();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 240,
      child: CoreCarousel(
        semanticLabel: 'Promoções',
        items: List<Widget>.generate(4, (int index) {
          return Padding(
            padding: const EdgeInsetsDirectional.all(8),
            child: CoreCard(
              variant: CoreCardVariant.elevated,
              title: Text('Promoção ${index + 1}'),
              subtitle: const Text('Frete grátis acima de R\$ 199'),
              content: const Text('Aproveite agora — termina hoje.'),
            ),
          );
        }),
      ),
    );
  }
}

class _Showcase extends StatelessWidget {
  const _Showcase();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        const _SectionTitle('Categorias'),
        const SizedBox(
          height: 110,
          child: _CategoriesStrip(),
        ),
        const _SectionTitle('Produtos em destaque'),
        CoreList(
          variant: CoreListVariant.cards,
          items: List<Widget>.generate(6, (int index) {
            return _ProductTile(index: index);
          }),
        ),
      ],
    );
  }
}

class _CategoriesStrip extends StatelessWidget {
  const _CategoriesStrip();

  static const List<({IconData icon, String label})> _items =
      <({IconData icon, String label})>[
    (icon: Icons.devices, label: 'Eletrônicos'),
    (icon: Icons.checkroom, label: 'Moda'),
    (icon: Icons.chair, label: 'Casa'),
    (icon: Icons.menu_book, label: 'Livros'),
    (icon: Icons.sports_basketball, label: 'Esporte'),
    (icon: Icons.toys, label: 'Brinquedos'),
    (icon: Icons.local_grocery_store, label: 'Mercado'),
    (icon: Icons.spa, label: 'Beleza'),
  ];

  @override
  Widget build(BuildContext context) {
    final CoreDesignTokens tokens = CoreDesignTokens.of(context);
    return ListView.separated(
      scrollDirection: Axis.horizontal,
      padding: EdgeInsetsDirectional.symmetric(
        horizontal: tokens.spacing.spacingM,
      ),
      itemCount: _items.length,
      separatorBuilder: (_, _) => SizedBox(width: tokens.spacing.spacingS),
      itemBuilder: (BuildContext context, int index) {
        return SizedBox(
          width: 96,
          child: _CategoryTile(
            icon: _items[index].icon,
            label: _items[index].label,
          ),
        );
      },
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    final CoreDesignTokens tokens = CoreDesignTokens.of(context);
    return Padding(
      padding: EdgeInsetsDirectional.fromSTEB(
        tokens.spacing.spacingM,
        tokens.spacing.spacingL,
        tokens.spacing.spacingM,
        tokens.spacing.spacingS,
      ),
      child: Text(
        text,
        style: tokens.typography.titleLarge,
      ),
    );
  }
}

class _CategoryTile extends StatelessWidget {
  const _CategoryTile({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final CoreDesignTokens tokens = CoreDesignTokens.of(context);
    return Material(
      color: tokens.colors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(tokens.radius.radiusM),
        side: BorderSide(
          color: tokens.colors.outline,
          width: tokens.border.borderWidthThin,
        ),
      ),
      child: InkWell(
        onTap: () {},
        borderRadius: BorderRadius.circular(tokens.radius.radiusM),
        child: Padding(
          padding: const EdgeInsetsDirectional.all(8),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: <Widget>[
              Icon(icon, size: 24, color: tokens.colors.primary),
              const SizedBox(height: 6),
              Text(
                label,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: tokens.typography.labelSmall,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ProductTile extends StatelessWidget {
  const _ProductTile({required this.index});

  final int index;

  static const List<({String name, String price, IconData icon})> _catalog =
      <({String name, String price, IconData icon})>[
    (name: 'Fone Bluetooth', price: 'R\$ 249,90', icon: Icons.headset),
    (name: 'Mochila Resistente', price: 'R\$ 189,00', icon: Icons.backpack),
    (name: 'Cadeira Ergonômica', price: 'R\$ 1.299,00', icon: Icons.chair),
    (name: 'Câmera Compacta', price: 'R\$ 1.899,90', icon: Icons.camera_alt),
    (name: 'Tênis Esportivo', price: 'R\$ 329,90', icon: Icons.directions_run),
    (name: 'Smartwatch', price: 'R\$ 799,00', icon: Icons.watch),
  ];

  @override
  Widget build(BuildContext context) {
    final ({String name, String price, IconData icon}) item =
        _catalog[index % _catalog.length];
    final CoreDesignTokens tokens = CoreDesignTokens.of(context);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: <Widget>[
        Icon(item.icon, size: 40, color: tokens.colors.primary),
        SizedBox(width: tokens.spacing.spacingM),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Text(item.name, style: tokens.typography.titleMedium),
              SizedBox(height: tokens.spacing.spacingXS),
              Text(item.price, style: tokens.typography.bodyMedium),
            ],
          ),
        ),
        IconButton(
          tooltip: 'Adicionar ao carrinho',
          icon: const Icon(Icons.add_shopping_cart),
          onPressed: () {},
        ),
      ],
    );
  }
}

class _Footer extends StatelessWidget {
  const _Footer();

  @override
  Widget build(BuildContext context) {
    return const CoreCard(
      variant: CoreCardVariant.filled,
      title: Text('core_frontend Example_App'),
      subtitle: Text(
        'Tela completa demonstrando CoreCard, CoreCarousel, CoreGrid, '
        'CoreList, CoreAppShell, CoreLayout e CoreConfigurator.',
      ),
    );
  }
}

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const CoreConfigurator();
  }
}
