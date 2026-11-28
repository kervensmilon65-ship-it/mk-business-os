import 'package:flutter/material.dart';
import 'data/app_db.dart';

void main() => runApp(const MkBusinessOsApp());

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
  final titles = ['Panel','Ventas','Inventario','Clientes','Finanzas'];
  final icons = [Icons.dashboard_rounded,Icons.point_of_sale_rounded,Icons.inventory_2_rounded,Icons.people_alt_rounded,Icons.account_balance_wallet_rounded];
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
          Expanded(child: IndexedStack(index:tab,children:const [Dashboard(),SalesPage(),ProductsPage(),CustomersPage(),FinancePage()])),
        ]))
      ])),
      bottomNavigationBar: wide?null:NavigationBar(backgroundColor:panel,selectedIndex:tab,onDestinationSelected:(v)=>setState(()=>tab=v),
        destinations:[for(var i=0;i<titles.length;i++) NavigationDestination(icon:Icon(icons[i]),label:titles[i])]),
    );
  }
}

class Dashboard extends StatefulWidget { const Dashboard({super.key}); @override State<Dashboard> createState()=>_DashboardState(); }
class _DashboardState extends State<Dashboard> {
  Future<Map<String,dynamic>> stats() async { final db=AppDb.instance; final p=await db.all('products'); final c=await db.all('customers'); return {'products':p.length,'customers':c.length,'sales':await db.sum('sales','total'),'expenses':await db.sum('expenses','amount')};}
  @override Widget build(BuildContext context)=>FutureBuilder<Map<String,dynamic>>(future:stats(),builder:(c,s){
    final v=s.data??{}; return ListView(padding:const EdgeInsets.all(20),children:[
      Container(padding:const EdgeInsets.all(24),decoration:BoxDecoration(borderRadius:BorderRadius.circular(22),gradient:const LinearGradient(colors:[Color(0xFF123D70),Color(0xFF111827)]),border:Border.all(color:const Color(0xFF24558B))),
        child:const Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text('CENTRO DE CONTROL',style:TextStyle(color:Color(0xFF8CC8FF),letterSpacing:2,fontSize:11)),SizedBox(height:12),Text('Tu negocio, bajo control.',style:TextStyle(fontSize:28,fontWeight:FontWeight.w900)),SizedBox(height:8),Text('Gestiona tus operaciones desde un solo lugar.',style:TextStyle(color:Color(0xFFB5C9E2)))])),
      const SizedBox(height:20),
      Wrap(spacing:12,runSpacing:12,children:[
        Stat('Ventas acumuladas','RD$ ${(v['sales']??0).toStringAsFixed(2)}',Icons.trending_up),
        Stat('Productos','${v['products']??0}',Icons.inventory_2),
        Stat('Clientes','${v['customers']??0}',Icons.groups),
        Stat('Gastos','RD$ ${(v['expenses']??0).toStringAsFixed(2)}',Icons.wallet),
      ]),
      const SizedBox(height:18),
      const Card(color:panel,child:Padding(padding:EdgeInsets.all(16),child:Text('Los datos se guardan localmente en este dispositivo. La sincronización en la nube se integrará en una fase posterior.',style:TextStyle(color:muted)))),
      FilledButton.icon(onPressed:()=>setState((){}),icon:const Icon(Icons.refresh),label:const Text('Actualizar resumen'))
    ];});
}
class Stat extends StatelessWidget { final String label,value; final IconData icon; const Stat(this.label,this.value,this.icon,{super.key});
 @override Widget build(BuildContext context)=>SizedBox(width:MediaQuery.sizeOf(context).width>700?220:MediaQuery.sizeOf(context).width-52,child:Card(color:panel,child:Padding(padding:const EdgeInsets.all(17),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Icon(icon,color:blue),const SizedBox(height:12),Text(label,style:const TextStyle(color:muted)),Text(value,style:const TextStyle(fontWeight:FontWeight.w900,fontSize:21))]))));}

class ProductsPage extends StatefulWidget { const ProductsPage({super.key}); @override State<ProductsPage> createState()=>_ProductsPageState(); }
class _ProductsPageState extends State<ProductsPage> {
 Future<void> form([Map<String,dynamic>? item]) async {
  final name=TextEditingController(text:item?['name']??''),code=TextEditingController(text:item?['code']??''),price=TextEditingController(text:'${item?['price']??''}'),cost=TextEditingController(text:'${item?['cost']??''}'),stock=TextEditingController(text:'${item?['stock']??''}'),min=TextEditingController(text:'${item?['min_stock']??0}');
  final ok=await showDialog<bool>(context:context,builder:(c)=>AlertDialog(title:Text(item==null?'Nuevo producto':'Editar producto'),content:SingleChildScrollView(child:Column(mainAxisSize:MainAxisSize.min,children:[field(name,'Nombre *'),field(code,'Código'),field(price,'Precio de venta',number:true),field(cost,'Costo',number:true),field(stock,'Existencias',number:true),field(min,'Stock mínimo',number:true)])),actions:[TextButton(onPressed:()=>Navigator.pop(c,false),child:const Text('Cancelar')),FilledButton(onPressed:()=>Navigator.pop(c,true),child:const Text('Guardar'))]));
  if(ok==true && name.text.trim().isNotEmpty){final data={'name':name.text.trim(),'code':code.text,'price':double.tryParse(price.text)??0,'cost':double.tryParse(cost.text)??0,'stock':int.tryParse(stock.text)??0,'min_stock':int.tryParse(min.text)??0}; if(item==null){await AppDb.instance.add('products',data);}else{await AppDb.instance.edit('products',item['id'],data);} setState((){});}
 }
 @override Widget build(BuildContext context)=>Scaffold(backgroundColor:ink,floatingActionButton:FloatingActionButton.extended(onPressed:()=>form(),icon:const Icon(Icons.add),label:const Text('Producto')),body:FutureBuilder<List<Map<String,dynamic>>>(future:AppDb.instance.all('products'),builder:(c,s)=>ListView(padding:const EdgeInsets.all(16),children:[const Text('Inventario',style:TextStyle(fontSize:24,fontWeight:FontWeight.bold)),const SizedBox(height:12),if(s.data?.isEmpty??true) const Text('Todavía no hay productos. Pulsa “Producto” para registrar el primero.',style:TextStyle(color:muted)),for(final p in s.data??[]) Card(color:panel,child:ListTile(title:Text(p['name']),subtitle:Text('Código: ${p['code']}  •  Stock: ${p['stock']}  •  Precio: RD$ ${p['price']}'),trailing:PopupMenuButton<String>(onSelected:(v)async{if(v=='edit')await form(p);if(v=='delete'){await AppDb.instance.remove('products',p['id']);setState((){});}},itemBuilder:(_)=>const [PopupMenuItem(value:'edit',child:Text('Editar')),PopupMenuItem(value:'delete',child:Text('Eliminar'))]))])));}
}

class CustomersPage extends StatefulWidget { const CustomersPage({super.key}); @override State<CustomersPage> createState()=>_CustomersPageState(); }
class _CustomersPageState extends State<CustomersPage>{
 Future<void> form()async{final n=TextEditingController(),p=TextEditingController(),e=TextEditingController();final ok=await showDialog<bool>(context:context,builder:(c)=>AlertDialog(title:const Text('Nuevo cliente'),content:Column(mainAxisSize:MainAxisSize.min,children:[field(n,'Nombre *'),field(p,'Teléfono'),field(e,'Correo')]),actions:[TextButton(onPressed:()=>Navigator.pop(c,false),child:const Text('Cancelar')),FilledButton(onPressed:()=>Navigator.pop(c,true),child:const Text('Guardar'))]));if(ok==true&&n.text.trim().isNotEmpty){await AppDb.instance.add('customers',{'name':n.text.trim(),'phone':p.text,'email':e.text});setState((){});}}
 @override Widget build(BuildContext context)=>Scaffold(backgroundColor:ink,floatingActionButton:FloatingActionButton.extended(onPressed:form,icon:const Icon(Icons.person_add),label:const Text('Cliente')),body:FutureBuilder<List<Map<String,dynamic>>>(future:AppDb.instance.all('customers'),builder:(c,s)=>ListView(padding:const EdgeInsets.all(16),children:[const Text('Clientes',style:TextStyle(fontSize:24,fontWeight:FontWeight.bold)),for(final x in s.data??[])Card(color:panel,child:ListTile(leading:const CircleAvatar(child:Icon(Icons.person)),title:Text(x['name']),subtitle:Text('${x['phone']}  ${x['email']}'),trailing:IconButton(icon:const Icon(Icons.delete_outline),onPressed:()async{await AppDb.instance.remove('customers',x['id']);setState((){});}))),if(s.data?.isEmpty??true)const Text('Aún no hay clientes registrados.',style:TextStyle(color:muted))])));}
}

class SalesPage extends StatefulWidget { const SalesPage({super.key}); @override State<SalesPage> createState()=>_SalesPageState(); }
class _SalesPageState extends State<SalesPage>{
 Future<void> sell()async{final products=await AppDb.instance.all('products');if(!mounted)return;if(products.isEmpty){ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Primero registra productos en Inventario.')));return;}final cart=<Map<String,dynamic>>[];final selected=<int,int>{};final ok=await showDialog<bool>(context:context,builder:(c)=>StatefulBuilder(builder:(c,refresh)=>AlertDialog(title:const Text('Nueva venta'),content:SizedBox(width:360,child:Column(mainAxisSize:MainAxisSize.min,children:[for(final p in products) if((p['stock'] as int)>0) ListTile(title:Text(p['name']),subtitle:Text('RD$ ${p['price']} • Stock ${p['stock']}'),trailing:SizedBox(width:90,child:Row(children:[IconButton(onPressed:(){refresh(()=>selected[p['id']]=((selected[p['id']]??0)-1).clamp(0,p['stock']) as int);},icon:const Icon(Icons.remove,size:16)),Text('${selected[p['id']]??0}'),IconButton(onPressed:(){refresh(()=>selected[p['id']]=((selected[p['id']]??0)+1).clamp(0,p['stock']) as int);},icon:const Icon(Icons.add,size:16))]))) ]))),actions:[TextButton(onPressed:()=>Navigator.pop(c,false),child:const Text('Cancelar')),FilledButton(onPressed:()=>Navigator.pop(c,true),child:const Text('Cobrar'))]));if(ok==true){for(final p in products){final q=selected[p['id']]??0;if(q>0)cart.add({'id':p['id'],'name':p['name'],'price':p['price'],'qty':q});}if(cart.isNotEmpty){try{await AppDb.instance.registerSale(cart);setState((){});}catch(e){if(mounted)ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text(e.toString())));}}}}
 @override Widget build(BuildContext context)=>Scaffold(backgroundColor:ink,floatingActionButton:FloatingActionButton.extended(onPressed:sell,icon:const Icon(Icons.add_shopping_cart),label:const Text('Nueva venta')),body:FutureBuilder<List<Map<String,dynamic>>>(future:AppDb.instance.all('sales'),builder:(c,s)=>ListView(padding:const EdgeInsets.all(16),children:[const Text('Ventas',style:TextStyle(fontSize:24,fontWeight:FontWeight.bold)),for(final x in s.data??[])Card(color:panel,child:ListTile(leading:const Icon(Icons.receipt_long,color:blue),title:Text('Venta #${x['id']}'),subtitle:Text(x['created_at'].toString().substring(0,16)),trailing:Text('RD$ ${(x['total'] as num).toStringAsFixed(2)}',style:const TextStyle(fontWeight:FontWeight.bold)))),if(s.data?.isEmpty??true)const Text('Todavía no hay ventas.',style:TextStyle(color:muted))])));}
}

class FinancePage extends StatefulWidget { const FinancePage({super.key}); @override State<FinancePage> createState()=>_FinancePageState(); }
class _FinancePageState extends State<FinancePage>{
 Future<void> addExpense()async{final t=TextEditingController(),a=TextEditingController();final ok=await showDialog<bool>(context:context,builder:(c)=>AlertDialog(title:const Text('Registrar gasto'),content:Column(mainAxisSize:MainAxisSize.min,children:[field(t,'Concepto *'),field(a,'Monto RD$',number:true)]),actions:[TextButton(onPressed:()=>Navigator.pop(c,false),child:const Text('Cancelar')),FilledButton(onPressed:()=>Navigator.pop(c,true),child:const Text('Guardar'))]));final amount=double.tryParse(a.text);if(ok==true&&t.text.trim().isNotEmpty&&amount!=null&&amount>0){await AppDb.instance.add('expenses',{'title':t.text.trim(),'amount':amount,'created_at':DateTime.now().toIso8601String()});setState((){});}}
 @override Widget build(BuildContext context)=>Scaffold(backgroundColor:ink,floatingActionButton:FloatingActionButton.extended(onPressed:addExpense,icon:const Icon(Icons.add),label:const Text('Registrar gasto')),body:FutureBuilder<List<Map<String,dynamic>>>(future:AppDb.instance.all('expenses'),builder:(c,s)=>ListView(padding:const EdgeInsets.all(16),children:[const Text('Finanzas',style:TextStyle(fontSize:24,fontWeight:FontWeight.bold)),for(final x in s.data??[])Card(color:panel,child:ListTile(leading:const Icon(Icons.money_off,color:blue),title:Text(x['title']),trailing:Text('RD$ ${x['amount']}'))),if(s.data?.isEmpty??true)const Text('Aún no hay gastos registrados.',style:TextStyle(color:muted))])));}
}

Widget field(TextEditingController c,String label,{bool number=false})=>Padding(padding:const EdgeInsets.only(bottom:10),child:TextField(controller:c,keyboardType:number?const TextInputType.numberWithOptions(decimal:true):TextInputType.text,decoration:InputDecoration(labelText:label,border:const OutlineInputBorder())));
