import 'package:flutter/material.dart';
import 'data/app_db.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MkBusinessOsApp());
}

const ink = Color(0xFF080D18), panel = Color(0xFF111B2D), blue = Color(0xFF168BFF), muted = Color(0xFF8FA3BD);

class MkBusinessOsApp extends StatelessWidget {
  const MkBusinessOsApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'MK BUSINESS OS', debugShowCheckedModeBanner: false,
    theme: ThemeData(useMaterial3: true, brightness: Brightness.dark, scaffoldBackgroundColor: ink,
      colorScheme: ColorScheme.fromSeed(seedColor: blue, brightness: Brightness.dark, surface: panel)),
    home: const Home());
}

class Home extends StatefulWidget {
  const Home({super.key});
  @override State<Home> createState() => _HomeState();
}
class _HomeState extends State<Home> {
  int tab = 0;
  final titles = ['Panel','Ventas','Inventario','Clientes','Finanzas','Reportes'];
  final icons = [Icons.dashboard_rounded,Icons.point_of_sale_rounded,Icons.inventory_2_rounded,Icons.people_alt_rounded,Icons.account_balance_wallet_rounded,Icons.analytics_rounded];
  @override Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width > 760;
    return Scaffold(
      body: SafeArea(child: Row(children: [
        if (wide) NavigationRail(backgroundColor: const Color(0xFF0B1322), selectedIndex: tab,
          onDestinationSelected: (v)=>setState(()=>tab=v), labelType: NavigationRailLabelType.all,
          leading: const Padding(padding: EdgeInsets.all(18), child: Icon(Icons.bolt_rounded,color:blue,size:34)),
          destinations: [for(var i=0;i<titles.length;i++) NavigationRailDestination(icon:Icon(icons[i]),label:Text(titles[i]))]),
        Expanded(child: Column(children: [
          Container(height:68,padding:const EdgeInsets.symmetric(horizontal:20),decoration:const BoxDecoration(border:Border(bottom:BorderSide(color:Color(0xFF1D2B42)))),
            child:Row(children:[const Text('MK BUSINESS OS',style:TextStyle(fontWeight:FontWeight.w900,letterSpacing:1)),const Spacer(),Text(titles[tab],style:const TextStyle(color:muted)),const SizedBox(width:12),const Icon(Icons.circle,color:Color(0xFF35D39A),size:9)])),
          Expanded(child: IndexedStack(index:tab,children:const [Dashboard(),SalesPage(),ProductsPage(),CustomersPage(),FinancePage(),ReportsPage()])),
        ]))
      ])),
      bottomNavigationBar: wide?null:NavigationBar(backgroundColor:panel,selectedIndex:tab,onDestinationSelected:(v)=>setState(()=>tab=v),
        destinations:[for(var i=0;i<titles.length;i++) NavigationDestination(icon:Icon(icons[i]),label:titles[i])]),
    );
  }
}

class Dashboard extends StatefulWidget {
  const Dashboard({super.key});
  @override State<Dashboard> createState() => _DashboardState();
}
class _DashboardState extends State<Dashboard> {
  Future<Map<String, dynamic>> stats() async {
    final db = AppDb.instance;
    final products = await db.all('products');
    final customers = await db.all('customers');
    return {'products': products.length, 'customers': customers.length, 'sales': await db.sum('sales', 'total'), 'expenses': await db.sum('expenses', 'amount')};
  }
  @override Widget build(BuildContext context) {
    return FutureBuilder<Map<String, dynamic>>(future: stats(), builder: (context, snapshot) {
      if (snapshot.hasError) return Center(child: Text('No se pudo cargar el panel: \${snapshot.error}'));
      if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
      final values = snapshot.data!;
      final sales = (values['sales'] as num?) ?? 0;
      final expenses = (values['expenses'] as num?) ?? 0;
      return ListView(padding: const EdgeInsets.all(20), children: [
        Container(padding: const EdgeInsets.all(24), decoration: BoxDecoration(borderRadius: BorderRadius.circular(22), gradient: const LinearGradient(colors: [Color(0xFF123D70), Color(0xFF111827)]), border: Border.all(color: const Color(0xFF24558B))),
          child: const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('CENTRO DE CONTROL', style: TextStyle(color: Color(0xFF8CC8FF), letterSpacing: 2, fontSize: 11)),
            SizedBox(height: 12), Text('Tu negocio, bajo control.', style: TextStyle(fontSize: 28, fontWeight: FontWeight.w900)),
            SizedBox(height: 8), Text('Gestiona tus operaciones desde un solo lugar.', style: TextStyle(color: Color(0xFFB5C9E2))),
          ])),
        const SizedBox(height: 20),
        Wrap(spacing: 12, runSpacing: 12, children: [
          Stat('Ventas acumuladas', 'RD ${sales.toStringAsFixed(2)}', Icons.trending_up),
          Stat('Productos', '${values['products'] ?? 0}', Icons.inventory_2),
          Stat('Clientes', '${values['customers'] ?? 0}', Icons.groups),
          Stat('Gastos', 'RD ${expenses.toStringAsFixed(2)}', Icons.wallet),
        ]),
        const SizedBox(height: 18),
        const Card(color: panel, child: Padding(padding: EdgeInsets.all(16), child: Text('Los datos se guardan localmente en este dispositivo. La sincronización en la nube se integrará en una fase posterior.', style: TextStyle(color: muted)))),
        FilledButton.icon(onPressed: () => setState(() {}), icon: const Icon(Icons.refresh), label: const Text('Actualizar resumen')),
      ]);
    });
  }
}

class Stat extends StatelessWidget { final String label,value; final IconData icon; const Stat(this.label,this.value,this.icon,{super.key});
 @override Widget build(BuildContext context)=>SizedBox(width:MediaQuery.sizeOf(context).width>700?220:MediaQuery.sizeOf(context).width-52,child:Card(color:panel,child:Padding(padding:const EdgeInsets.all(17),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Icon(icon,color:blue),const SizedBox(height:12),Text(label,style:const TextStyle(color:muted)),Text(value,style:const TextStyle(fontWeight:FontWeight.w900,fontSize:21))]))));}

class ProductsPage extends StatefulWidget { const ProductsPage({super.key}); @override State<ProductsPage> createState()=>_ProductsPageState(); }
class _ProductsPageState extends State<ProductsPage> {
 final search=TextEditingController();
 @override void dispose(){search.dispose();super.dispose();}
 Future<void> form([Map<String,dynamic>? item]) async {
  final name=TextEditingController(text:item?['name']??'');
  final code=TextEditingController(text:item?['code']??'');
  final desc=TextEditingController(text:item?['description']??'');
  final category=TextEditingController(text:item?['category']??'');
  final price=TextEditingController(text:'${item?['price']??''}');
  final cost=TextEditingController(text:'${item?['cost']??''}');
  final stock=TextEditingController(text:'${item?['stock']??''}');
  final min=TextEditingController(text:'${item?['min_stock']??0}');
  final ok=await showDialog<bool>(
    context:context,
    builder:(c)=>AlertDialog(
      title:Text(item==null?'Nuevo producto':'Editar producto'),
      content:SingleChildScrollView(child:Column(mainAxisSize:MainAxisSize.min,children:[
        field(name,'Nombre *'),field(code,'Código/SKU'),field(category,'Categoría'),
        field(desc,'Descripción'),field(price,'Precio de venta',number:true),
        field(cost,'Costo',number:true),field(stock,'Existencias',number:true),
        field(min,'Stock mínimo',number:true)
      ])),
      actions:[
        TextButton(onPressed:()=>Navigator.pop(c,false),child:const Text('Cancelar')),
        FilledButton(onPressed:()=>Navigator.pop(c,true),child:const Text('Guardar'))
      ],
    ),
  );
  if(ok!=true || !mounted) return;
  final parsedPrice=double.tryParse(price.text.trim());
  final parsedCost=double.tryParse(cost.text.trim());
  final parsedStock=int.tryParse(stock.text.trim());
  final parsedMin=int.tryParse(min.text.trim());
  if(name.text.trim().isEmpty || parsedPrice==null || !parsedPrice.isFinite || parsedPrice<0 ||
     parsedCost==null || !parsedCost.isFinite || parsedCost<0 ||
     parsedStock==null || parsedStock<0 || parsedMin==null || parsedMin<0) {
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Revisa los datos: nombre obligatorio, precios no negativos y existencias en números enteros.')));
    return;
  }
  final data={
    'name':name.text.trim(),'code':code.text.trim(),'description':desc.text.trim(),
    'category':category.text.trim(),'price':parsedPrice,'cost':parsedCost,
    'stock':parsedStock,'min_stock':parsedMin
  };
  try {
    if(item==null) {
      await AppDb.instance.add('products',data);
    } else {
      await AppDb.instance.edit('products',item['id'],data);
    }
    if(mounted) setState((){});
  } catch(error) {
    if(mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text('No se pudo guardar el producto: $error')));
  }
 }
 @override Widget build(BuildContext context) => Scaffold(backgroundColor:ink,
  floatingActionButton:FloatingActionButton.extended(onPressed:()=>form(),icon:const Icon(Icons.add),label:const Text('Producto')),
  body:FutureBuilder<List<Map<String,dynamic>>>(future:AppDb.instance.all('products'),builder:(context,snapshot){
   final all=snapshot.data??[];
   final q=search.text.trim().toLowerCase();
   final products=all.where((p)=>['name','code','category'].any((k)=>(p[k]??'').toString().toLowerCase().contains(q))).toList();
   return ListView(padding:const EdgeInsets.all(16),children:[
    const Text('Inventario',style:TextStyle(fontSize:24,fontWeight:FontWeight.bold)),
    const SizedBox(height:12),
    TextField(controller:search,onChanged:(_)=>setState((){}),decoration:const InputDecoration(prefixIcon:Icon(Icons.search),hintText:'Buscar por nombre, código o categoría',border:OutlineInputBorder())),
    const SizedBox(height:12),
    if(products.isEmpty) Text(q.isEmpty?'Todavía no hay productos. Pulsa “Producto” para registrar el primero.':'No se encontraron productos.',style:const TextStyle(color:muted)),
    for(final p in products) Card(color:panel,child:ListTile(
     leading:CircleAvatar(backgroundColor:const Color(0xFF18385D),child:const Icon(Icons.inventory_2,color:blue)),
     title:Text(p['name'].toString()),
     subtitle:Text('${p['category']??'Sin categoría'} • Código: ${p['code']??'-'}\nStock: ${p['stock']} • Precio: RD ${p['price']}${(p['stock'] as int)<=(p['min_stock'] as int)?' • STOCK BAJO':''}'),
     isThreeLine:true,
     trailing:PopupMenuButton<String>(onSelected:(v)async{if(v=='edit'){await form(p);}else if(v=='delete'){if(await confirmDelete(context,'producto',p['name'])&&mounted){await AppDb.instance.remove('products',p['id']);if(mounted)setState((){});}}},itemBuilder:(c)=>const [PopupMenuItem(value:'edit',child:Text('Editar')),PopupMenuItem(value:'delete',child:Text('Eliminar'))]),
    )),
   ]);
  }));
}

class CustomersPage extends StatefulWidget { const CustomersPage({super.key}); @override State<CustomersPage> createState()=>_CustomersPageState(); }
class _CustomersPageState extends State<CustomersPage>{
 final search=TextEditingController();
 @override void dispose(){search.dispose();super.dispose();}
 Future<void> form([Map<String,dynamic>? item])async{
  final n=TextEditingController(text:item?['name']??''),p=TextEditingController(text:item?['phone']??''),e=TextEditingController(text:item?['email']??'');
  final ok=await showDialog<bool>(context:context,builder:(c)=>AlertDialog(title:Text(item==null?'Nuevo cliente':'Editar cliente'),content:Column(mainAxisSize:MainAxisSize.min,children:[field(n,'Nombre *'),field(p,'Teléfono'),field(e,'Correo')]),actions:[TextButton(onPressed:()=>Navigator.pop(c,false),child:const Text('Cancelar')),FilledButton(onPressed:()=>Navigator.pop(c,true),child:const Text('Guardar'))]));
  if(ok==true&&n.text.trim().isNotEmpty){final data={'name':n.text.trim(),'phone':p.text.trim(),'email':e.text.trim()};if(item==null){await AppDb.instance.add('customers',data);}else{await AppDb.instance.edit('customers',item['id'],data);}setState((){});}
 }
 @override Widget build(BuildContext context)=>Scaffold(backgroundColor:ink,floatingActionButton:FloatingActionButton.extended(onPressed:()=>form(),icon:const Icon(Icons.person_add),label:const Text('Cliente')),
 body:FutureBuilder<List<Map<String,dynamic>>>(future:AppDb.instance.all('customers'),builder:(c,s){
  final q=search.text.trim().toLowerCase();
  final clients=(s.data??[]).where((x)=>['name','phone','email'].any((k)=>(x[k]??'').toString().toLowerCase().contains(q))).toList();
  return ListView(padding:const EdgeInsets.all(16),children:[
   const Text('Clientes',style:TextStyle(fontSize:24,fontWeight:FontWeight.bold)),const SizedBox(height:12),
   TextField(controller:search,onChanged:(_)=>setState((){}),decoration:const InputDecoration(prefixIcon:Icon(Icons.search),hintText:'Buscar cliente, teléfono o correo',border:OutlineInputBorder())),
   const SizedBox(height:12),
   if(clients.isEmpty)Text(q.isEmpty?'Aún no hay clientes registrados.':'No se encontraron clientes.',style:const TextStyle(color:muted)),
   for(final x in clients)Card(color:panel,child:ListTile(leading:const CircleAvatar(child:Icon(Icons.person)),title:Text(x['name']),subtitle:Text('${x['phone']??''}  ${x['email']??''}'),onTap:()=>form(x),trailing:PopupMenuButton<String>(onSelected:(v)async{if(v=='edit'){await form(x);}else if(v=='delete'){if(await confirmDelete(context,'cliente',x['name'])&&mounted){await AppDb.instance.remove('customers',x['id']);if(mounted)setState((){});}}},itemBuilder:(c)=>const [PopupMenuItem(value:'edit',child:Text('Editar')),PopupMenuItem(value:'delete',child:Text('Eliminar'))]))),
  ]);
 }));
}

class SalesPage extends StatefulWidget { const SalesPage({super.key}); @override State<SalesPage> createState()=>_SalesPageState(); }
class _SalesPageState extends State<SalesPage> {
  Future<void> sell() async {
    final products = (await AppDb.instance.all('products'))
        .where((product) => (product['stock'] as num).toInt() > 0)
        .toList();
    if (!mounted) return;
    if (products.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('No hay productos con existencias disponibles. Revisa el inventario.')));
      return;
    }
    final selected = <int, int>{};
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (dialogContext, refresh) => AlertDialog(
          title: const Text('Nueva venta'),
          content: SizedBox(width: 360, child: SingleChildScrollView(child: Column(mainAxisSize: MainAxisSize.min, children: [
            for (final product in products)
              if ((product['stock'] as int) > 0)
                ListTile(
                  title: Text(product['name']),
                  subtitle: Text('Precio: DOP ' + product['price'].toString() + ' | Stock: ' + product['stock'].toString()),
                  trailing: Row(mainAxisSize: MainAxisSize.min, children: [
                    IconButton(onPressed: () => refresh(() { final n = selected[product['id']] ?? 0; selected[product['id']] = n > 0 ? n - 1 : 0; }), icon: const Icon(Icons.remove)),
                    Text((selected[product['id']] ?? 0).toString()),
                    IconButton(onPressed: () => refresh(() { final n = selected[product['id']] ?? 0; final max = product['stock'] as int; selected[product['id']] = n < max ? n + 1 : max; }), icon: const Icon(Icons.add)),
                  ]),
                ),
          ]))),
          actions: [
            TextButton(onPressed: () => Navigator.pop(dialogContext, false), child: const Text('Cancelar')),
            FilledButton(onPressed: () => Navigator.pop(dialogContext, true), child: const Text('Cobrar')),
          ],
        ),
      ),
    );
    if (confirmed == true) {
      final cart = <Map<String, dynamic>>[];
      for (final product in products) {
        final qty = selected[product['id']] ?? 0;
        if (qty > 0) cart.add({'id': product['id'], 'name': product['name'], 'price': product['price'], 'qty': qty});
      }
      if (cart.isNotEmpty) {
        try { await AppDb.instance.registerSale(cart); setState(() {}); }
        catch (error) { if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(error.toString()))); }
      }
    }
  }
  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: ink,
    floatingActionButton: FloatingActionButton.extended(onPressed: sell, icon: const Icon(Icons.add_shopping_cart), label: const Text('Nueva venta')),
    body: FutureBuilder<List<Map<String, dynamic>>>(
      future: AppDb.instance.all('sales'),
      builder: (context, snap) => ListView(padding: const EdgeInsets.all(16), children: [
        const Text('Ventas', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
        for (final sale in snap.data ?? [])
          Card(color: panel, child: ListTile(leading: const Icon(Icons.receipt_long, color: blue), title: Text('Venta #' + sale['id'].toString()), subtitle: Text(sale['created_at'].toString()), trailing: Text('DOP ' + (sale['total'] as num).toStringAsFixed(2)))),
        if (snap.data?.isEmpty ?? true) const Text('Todavía no hay ventas.', style: TextStyle(color: muted)),
      ]),
    ),
  );
}

class FinancePage extends StatefulWidget { const FinancePage({super.key}); @override State<FinancePage> createState()=>_FinancePageState(); }
class _FinancePageState extends State<FinancePage>{
 Future<void> addExpense()async{final t=TextEditingController(),a=TextEditingController();final ok=await showDialog<bool>(context:context,builder:(c)=>AlertDialog(title:const Text('Registrar gasto'),content:Column(mainAxisSize:MainAxisSize.min,children:[field(t,'Concepto *'),field(a,'Monto RD',number:true)]),actions:[TextButton(onPressed:()=>Navigator.pop(c,false),child:const Text('Cancelar')),FilledButton(onPressed:()=>Navigator.pop(c,true),child:const Text('Guardar'))]));final amount=double.tryParse(a.text);if(ok==true&&t.text.trim().isNotEmpty&&amount!=null&&amount>0){await AppDb.instance.add('expenses',{'title':t.text.trim(),'amount':amount,'created_at':DateTime.now().toIso8601String()});setState((){});}}
 @override Widget build(BuildContext context)=>Scaffold(backgroundColor:ink,floatingActionButton:FloatingActionButton.extended(onPressed:addExpense,icon:const Icon(Icons.add),label:const Text('Registrar gasto')),body:FutureBuilder<List<Map<String,dynamic>>>(future:AppDb.instance.all('expenses'),builder:(c,s)=>ListView(padding:const EdgeInsets.all(16),children:[const Text('Finanzas',style:TextStyle(fontSize:24,fontWeight:FontWeight.bold)),for(final x in s.data??[])Card(color:panel,child:ListTile(leading:const Icon(Icons.money_off,color:blue),title:Text(x['title']),trailing:Text('RD ${x['amount']}'))),if(s.data?.isEmpty??true)const Text('Aún no hay gastos registrados.',style:TextStyle(color:muted))])));}


class ReportsPage extends StatefulWidget {
  const ReportsPage({super.key});
  @override State<ReportsPage> createState() => _ReportsPageState();
}
class _ReportsPageState extends State<ReportsPage> {
  Future<Map<String, dynamic>> load() async {
    final db = AppDb.instance;
    final sales = await db.all('sales');
    final expenses = await db.all('expenses');
    final products = await db.all('products');
    final customers = await db.all('customers');
    final revenue = await db.sum('sales', 'total');
    final cost = await db.sum('expenses', 'amount');
    return {
      'sales': sales.length, 'expensesCount': expenses.length,
      'products': products.length, 'customers': customers.length,
      'revenue': revenue, 'expenses': cost, 'balance': revenue - cost,
      'recentSales': sales.take(10).toList(),
    };
  }
  @override Widget build(BuildContext context) => FutureBuilder<Map<String, dynamic>>(
    future: load(),
    builder: (context, snapshot) {
      if (snapshot.hasError) return Center(child: Text('No se pudo cargar el reporte: ${snapshot.error}'));
      if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
      final v = snapshot.data!;
      final recent = v['recentSales'] as List<Map<String, dynamic>>;
      return ListView(padding: const EdgeInsets.all(16), children: [
        const Text('Reportes', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
        const SizedBox(height: 6),
        const Text('Resumen basado en los registros guardados en este dispositivo.', style: TextStyle(color: muted)),
        const SizedBox(height: 16),
        Wrap(spacing: 12, runSpacing: 12, children: [
          Stat('Ingresos registrados', 'RD ${(v['revenue'] as num).toStringAsFixed(2)}', Icons.trending_up),
          Stat('Gastos registrados', 'RD ${(v['expenses'] as num).toStringAsFixed(2)}', Icons.money_off),
          Stat('Balance simple', 'RD ${(v['balance'] as num).toStringAsFixed(2)}', Icons.account_balance),
          Stat('Ventas', '${v['sales']}', Icons.receipt_long),
          Stat('Productos', '${v['products']}', Icons.inventory_2),
          Stat('Clientes', '${v['customers']}', Icons.groups),
        ]),
        const SizedBox(height: 18),
        const Text('Ventas recientes', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        if (recent.isEmpty) const Text('Todavía no hay ventas registradas.', style: TextStyle(color: muted)),
        for (final sale in recent)
          Card(color: panel, child: ListTile(
            leading: const Icon(Icons.receipt_long, color: blue),
            title: Text('Venta #${sale['id']}'),
            subtitle: Text(sale['created_at'].toString()),
            trailing: Text('RD ${(sale['total'] as num).toStringAsFixed(2)}'),
          )),
        const SizedBox(height: 12),
        const Text('Nota: el balance mostrado es ingresos menos gastos registrados; no sustituye un estado contable ni incluye impuestos, cuentas por cobrar o costos de mercancía.', style: TextStyle(color: muted, fontSize: 12)),
        FilledButton.icon(onPressed: () => setState(() {}), icon: const Icon(Icons.refresh), label: const Text('Actualizar reporte')),
      ]);
    },
  );
}

Future<bool> confirmDelete(BuildContext context,String type,Object? name) async {
  return await showDialog<bool>(
    context:context,
    builder:(c)=>AlertDialog(
      title:Text('Eliminar $type'),
      content:Text('¿Confirmas que deseas eliminar "$name"? Esta acción no se puede deshacer.'),
      actions:[
        TextButton(onPressed:()=>Navigator.pop(c,false),child:const Text('Cancelar')),
        FilledButton(onPressed:()=>Navigator.pop(c,true),child:const Text('Eliminar')),
      ],
    ),
  ) ?? false;
}

Widget field(TextEditingController c,String label,{bool number=false})=>Padding(padding:const EdgeInsets.only(bottom:10),child:TextField(controller:c,keyboardType:number?const TextInputType.numberWithOptions(decimal:true):TextInputType.text,decoration:InputDecoration(labelText:label,border:const OutlineInputBorder())));
