import 'package:flutter/material.dart';

void main() {
  runApp(const MkBusinessOsApp());
}

const Color ink = Color(0xFF080D18);
const Color panel = Color(0xFF111B2D);
const Color blue = Color(0xFF168BFF);
const Color muted = Color(0xFF8FA3BD);

class MkBusinessOsApp extends StatelessWidget {
  const MkBusinessOsApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'MK BUSINESS OS',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        scaffoldBackgroundColor: ink,
        colorScheme: ColorScheme.fromSeed(
          seedColor: blue,
          brightness: Brightness.dark,
          surface: panel,
        ),
        fontFamily: 'Roboto',
      ),
      home: const BusinessHome(),
    );
  }
}

class BusinessHome extends StatefulWidget {
  const BusinessHome({super.key});

  @override
  State<BusinessHome> createState() => _BusinessHomeState();
}

class _BusinessHomeState extends State<BusinessHome> {
  int selected = 0;

  final sections = const [
    ('Panel', Icons.grid_view_rounded),
    ('Ventas', Icons.point_of_sale_rounded),
    ('Inventario', Icons.inventory_2_rounded),
    ('Clientes', Icons.people_alt_rounded),
    ('Finanzas', Icons.account_balance_wallet_rounded),
    ('Reportes', Icons.query_stats_rounded),
  ];

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= 850;
    return Scaffold(
      body: SafeArea(
        child: Row(
          children: [
            if (wide) _sidebar(),
            Expanded(
              child: Column(
                children: [
                  _topbar(),
                  Expanded(
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 220),
                      child: _content(key: ValueKey(selected)),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: wide
          ? null
          : NavigationBar(
              selectedIndex: selected > 3 ? 0 : selected,
              onDestinationSelected: (value) => setState(() => selected = value),
              backgroundColor: panel,
              indicatorColor: blue.withValues(alpha: .22),
              destinations: const [
                NavigationDestination(icon: Icon(Icons.grid_view_rounded), label: 'Panel'),
                NavigationDestination(icon: Icon(Icons.point_of_sale_rounded), label: 'Ventas'),
                NavigationDestination(icon: Icon(Icons.inventory_2_rounded), label: 'Stock'),
                NavigationDestination(icon: Icon(Icons.more_horiz_rounded), label: 'Más'),
              ],
            ),
    );
  }

  Widget _sidebar() => Container(
        width: 245,
        padding: const EdgeInsets.all(20),
        decoration: const BoxDecoration(
          color: Color(0xFF0B1322),
          border: Border(right: BorderSide(color: Color(0xFF1D2B42))),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _brand(),
            const SizedBox(height: 38),
            const Text('ESPACIO DE TRABAJO',
                style: TextStyle(color: muted, fontSize: 10, letterSpacing: 1.5)),
            const SizedBox(height: 14),
            for (var i = 0; i < sections.length; i++)
              _navItem(i, sections[i].$1, sections[i].$2),
            const Spacer(),
            const Text('MK DESIGN STUDIO', style: TextStyle(color: muted, fontSize: 11)),
            const SizedBox(height: 5),
            const Text('BUSINESS OS  •  v1.0', style: TextStyle(color: blue, fontSize: 10)),
          ],
        ),
      );

  Widget _brand() => Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(13),
              gradient: const LinearGradient(colors: [blue, Color(0xFF0752B5)]),
              boxShadow: [BoxShadow(color: blue.withValues(alpha: .25), blurRadius: 18)],
            ),
            child: const Icon(Icons.bolt_rounded, color: Colors.white, size: 26),
          ),
          const SizedBox(width: 12),
          const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('MK BUSINESS', style: TextStyle(fontWeight: FontWeight.w900, letterSpacing: .6)),
              Text('OPERATING SYSTEM', style: TextStyle(color: muted, fontSize: 9, letterSpacing: 1.2)),
            ],
          ),
        ],
      );

  Widget _navItem(int index, String label, IconData icon) {
    final active = selected == index;
    return Padding(
      padding: const EdgeInsets.only(bottom: 7),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () => setState(() => selected = index),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 13),
          decoration: BoxDecoration(
            color: active ? blue.withValues(alpha: .15) : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: active ? blue.withValues(alpha: .35) : Colors.transparent),
          ),
          child: Row(
            children: [
              Icon(icon, size: 19, color: active ? blue : muted),
              const SizedBox(width: 12),
              Text(label, style: TextStyle(
                color: active ? Colors.white : muted,
                fontWeight: active ? FontWeight.w700 : FontWeight.w500,
              )),
              const Spacer(),
              if (active) Container(width: 5, height: 5,
                  decoration: const BoxDecoration(color: blue, shape: BoxShape.circle)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _topbar() => Container(
        height: 76,
        padding: const EdgeInsets.symmetric(horizontal: 24),
        decoration: const BoxDecoration(
          border: Border(bottom: BorderSide(color: Color(0xFF1D2B42))),
        ),
        child: Row(
          children: [
            if (MediaQuery.sizeOf(context).width < 850) ...[
              _brand(),
              const Spacer(),
            ] else ...[
              Text(sections[selected].$1,
                  style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
              const Spacer(),
            ],
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 8),
              decoration: BoxDecoration(
                color: const Color(0xFF10243A),
                borderRadius: BorderRadius.circular(30),
                border: Border.all(color: const Color(0xFF1B4169)),
              ),
              child: const Row(
                children: [
                  Icon(Icons.circle, size: 8, color: Color(0xFF35D39A)),
                  SizedBox(width: 7),
                  Text('Sistema listo', style: TextStyle(fontSize: 11, color: Color(0xFFB7C9DF))),
                ],
              ),
            ),
            const SizedBox(width: 12),
            CircleAvatar(
              radius: 18,
              backgroundColor: blue.withValues(alpha: .2),
              child: const Icon(Icons.person_rounded, color: blue, size: 20),
            ),
          ],
        ),
      );

  Widget _content({Key? key}) {
    if (selected == 0) return _dashboard(key: key);
    return _placeholder(sections[selected].$1, sections[selected].$2, key: key);
  }

  Widget _dashboard({Key? key}) => SingleChildScrollView(
        key: key,
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(22),
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Color(0xFF123D70), Color(0xFF102039), Color(0xFF111827)],
                ),
                border: Border.all(color: const Color(0xFF24558B)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('CENTRO DE CONTROL', style: TextStyle(
                    color: Color(0xFF8CC8FF), fontSize: 10, letterSpacing: 2,
                    fontWeight: FontWeight.bold,
                  )),
                  const SizedBox(height: 12),
                  const Text('Tu negocio,\nbajo control.',
                    style: TextStyle(fontSize: 30, height: 1.12, fontWeight: FontWeight.w900)),
                  const SizedBox(height: 10),
                  const Text('Administra las operaciones desde un solo lugar.',
                    style: TextStyle(color: Color(0xFFB5C9E2), fontSize: 13)),
                  const SizedBox(height: 20),
                  FilledButton.icon(
                    onPressed: () => setState(() => selected = 1),
                    icon: const Icon(Icons.add_rounded),
                    label: const Text('Nueva venta'),
                    style: FilledButton.styleFrom(backgroundColor: blue, foregroundColor: Colors.white),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 26),
            const Text('RESUMEN GENERAL', style: TextStyle(
              color: muted, fontSize: 11, letterSpacing: 1.5, fontWeight: FontWeight.bold)),
            const SizedBox(height: 13),
            LayoutBuilder(builder: (context, constraints) {
              final count = constraints.maxWidth > 900 ? 4 : constraints.maxWidth > 540 ? 2 : 1;
              final cards = [
                ('Ventas de hoy', 'RD$ 0.00', Icons.trending_up_rounded, 'Sin movimientos registrados'),
                ('Productos', '0', Icons.inventory_2_outlined, 'Inventario por configurar'),
                ('Clientes', '0', Icons.groups_2_outlined, 'Base de clientes'),
                ('Ganancia neta', 'RD$ 0.00', Icons.account_balance_wallet_outlined, 'Balance inicial'),
              ];
              return GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: cards.length,
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: count,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  mainAxisExtent: 132,
                ),
                itemBuilder: (context, i) => _statCard(cards[i].$1, cards[i].$2, cards[i].$3, cards[i].$4),
              );
            }),
            const SizedBox(height: 25),
            const Text('ACCESOS RÁPIDOS', style: TextStyle(
              color: muted, fontSize: 11, letterSpacing: 1.5, fontWeight: FontWeight.bold)),
            const SizedBox(height: 13),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                _quick('Registrar venta', Icons.point_of_sale_rounded, 1),
                _quick('Agregar producto', Icons.add_box_outlined, 2),
                _quick('Nuevo cliente', Icons.person_add_alt_1_rounded, 3),
                _quick('Ver reportes', Icons.bar_chart_rounded, 5),
              ],
            ),
            const SizedBox(height: 25),
            Container(
              padding: const EdgeInsets.all(17),
              decoration: BoxDecoration(
                color: panel, borderRadius: BorderRadius.circular(17),
                border: Border.all(color: const Color(0xFF1D2B42)),
              ),
              child: const Row(
                children: [
                  Icon(Icons.cloud_sync_outlined, color: blue, size: 25),
                  SizedBox(width: 13),
                  Expanded(child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Preparado para modo local + nube',
                        style: TextStyle(fontWeight: FontWeight.w700)),
                      SizedBox(height: 4),
                      Text('La sincronización se configurará en la siguiente fase.',
                        style: TextStyle(color: muted, fontSize: 11)),
                    ],
                  )),
                  Icon(Icons.arrow_forward_ios_rounded, color: muted, size: 14),
                ],
              ),
            ),
          ],
        ),
      );

  Widget _statCard(String title, String value, IconData icon, String note) => Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: panel, borderRadius: BorderRadius.circular(17),
          border: Border.all(color: const Color(0xFF1D2B42)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(children: [
              Icon(icon, color: blue, size: 18),
              const SizedBox(width: 8),
              Expanded(child: Text(title, style: const TextStyle(color: muted, fontSize: 11))),
            ]),
            Text(value, style: const TextStyle(fontSize: 23, fontWeight: FontWeight.w900)),
            Text(note, style: const TextStyle(color: muted, fontSize: 9)),
          ],
        ),
      );

  Widget _quick(String label, IconData icon, int target) => OutlinedButton.icon(
        onPressed: () => setState(() => selected = target),
        icon: Icon(icon, size: 17),
        label: Text(label),
        style: OutlinedButton.styleFrom(
          foregroundColor: const Color(0xFFD9E8FA),
          side: const BorderSide(color: Color(0xFF29415F)),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      );

  Widget _placeholder(String title, IconData icon, {Key? key}) => Center(
        key: key,
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Container(
            constraints: const BoxConstraints(maxWidth: 460),
            padding: const EdgeInsets.all(28),
            decoration: BoxDecoration(
              color: panel, borderRadius: BorderRadius.circular(22),
              border: Border.all(color: const Color(0xFF1D2B42)),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 64, height: 64,
                  decoration: BoxDecoration(color: blue.withValues(alpha: .13),
                    borderRadius: BorderRadius.circular(19)),
                  child: Icon(icon, color: blue, size: 30),
                ),
                const SizedBox(height: 18),
                Text(title, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
                const SizedBox(height: 8),
                const Text('Módulo preparado para implementación.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: muted, height: 1.5)),
                const SizedBox(height: 16),
                const Text('La interfaz inicial está lista. Las funciones, base de datos y sincronización se desarrollarán por etapas.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Color(0xFFB6C5D8), fontSize: 12, height: 1.5)),
              ],
            ),
          ),
        ),
      );
}
