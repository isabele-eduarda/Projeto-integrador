import 'package:material_ui/material_ui.dart';
import '../services/api_client.dart';
import '../theme.dart';
import '../widgets/common.dart';
import 'clinical_records_screen.dart';

class MoreScreen extends StatefulWidget {
  const MoreScreen({super.key, required this.user, required this.onLogout});
  final Map<String,dynamic> user; final Future<void> Function() onLogout;
  @override
  State<MoreScreen> createState()=>_MoreScreenState();
}
class _MoreScreenState extends State<MoreScreen>{
  bool _loading=false; Map<String,dynamic>? _overview; String? _error;
  bool get _admin=>widget.user['is_admin']==true;
  Future<void> _loadAdmin() async {setState(()=>_loading=true);try{_overview=Map<String,dynamic>.from(await ApiClient.get('admin/overview/') as Map);_error=null;}catch(e){_error=e.toString();}if(mounted)setState(()=>_loading=false);}
  @override
  Widget build(BuildContext context)=>ListView(padding:const EdgeInsets.all(16),children:[
    Card(child:Padding(padding:const EdgeInsets.all(16),child:Row(children:[const CircleAvatar(radius:25,backgroundColor:ClinicTheme.green,child:Icon(Icons.person,color:Colors.white)),const SizedBox(width:12),Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(widget.user['name']?.toString()??'Profissional',style:const TextStyle(fontWeight:FontWeight.w800)),Text(widget.user['specialty']?.toString()??'Equipe da clínica',style:const TextStyle(color:ClinicTheme.muted,fontSize:11))])),Container(padding:const EdgeInsets.symmetric(horizontal:9,vertical:5),decoration:BoxDecoration(color:ClinicTheme.green.withValues(alpha:0.22),borderRadius:BorderRadius.circular(30)),child:Text(_admin?'Administrador':'Básico',style:const TextStyle(fontSize:10,color:Color(0xFFB9D8C4),fontWeight:FontWeight.w700)))]))),
    const SizedBox(height:14),
    Card(child:Padding(padding:const EdgeInsets.all(14),child:Row(crossAxisAlignment:CrossAxisAlignment.start,children:[const Icon(Icons.offline_bolt_outlined,color:Color(0xFFB9D8C4)),const SizedBox(width:10),const Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text('Demonstração local',style:TextStyle(fontWeight:FontWeight.w800)),SizedBox(height:4),Text('Este aplicativo não se conecta ao sistema oficial da clínica. Os dados são fictícios e ficam salvos somente neste dispositivo.',style:TextStyle(color:ClinicTheme.muted,fontSize:11))]))]))),
    const SizedBox(height:20),const SectionTitle('Ferramentas da clínica'),const SizedBox(height:10),
    if(_admin) ...[
      Card(child:ListTile(leading:const Icon(Icons.admin_panel_settings_outlined,color:Color(0xFFB9D8C4)),title:const Text('Resumo administrativo'),subtitle:const Text('Profissionais, salas e auditoria',style:TextStyle(color:ClinicTheme.muted,fontSize:11)),trailing:const Icon(Icons.chevron_right),onTap:_loadAdmin)),
      if(_loading)const Padding(padding:EdgeInsets.all(16),child:Center(child:CircularProgressIndicator())),
      if(_error!=null)ErrorPanel(message:_error!),
      if(_overview!=null)Card(child:Padding(padding:const EdgeInsets.all(15),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[const Text('Indicadores administrativos',style:TextStyle(fontWeight:FontWeight.w800)),const SizedBox(height:12),_metric('Profissionais',_overview!['professionals']),_metric('Especialidades',_overview!['specialties']),_metric('Salas',_overview!['rooms']),_metric('Pacientes ativos',_overview!['active_patients']),const Divider(height:20),const Text('Atividades recentes',style:TextStyle(fontWeight:FontWeight.w700)),const SizedBox(height:8),...((_overview!['recent_audit'] as List? ?? []).take(5).map((e)=>Padding(padding:const EdgeInsets.only(bottom:8),child:Text('${e['action']} · ${e['summary']}',style:const TextStyle(color:ClinicTheme.muted,fontSize:10)))))]))),
    ] else ...[
      Card(child:ListTile(leading:const Icon(Icons.lock_outline,color:ClinicTheme.muted),title:const Text('Área administrativa'),subtitle:const Text('Disponível apenas para administradores.',style:TextStyle(color:ClinicTheme.muted,fontSize:11)))),
    ],
    if(widget.user['can_access_records']==true) Card(child:ListTile(leading:const Icon(Icons.medical_information_outlined,color:Color(0xFFB9D8C4)),title:const Text('Prontuários'),subtitle:const Text('Acessar registros clínicos autorizados',style:TextStyle(color:ClinicTheme.muted,fontSize:11)),trailing:const Icon(Icons.chevron_right),onTap:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>const ClinicalRecordsScreen())))),
    Card(child:ListTile(leading:const Icon(Icons.verified_user_outlined),title:const Text('Permissão para prontuários'),subtitle:Text(widget.user['can_access_records']==true?'Seu perfil está autorizado.':'Seu perfil não possui autorização.',style:const TextStyle(color:ClinicTheme.muted,fontSize:11)))),
    const SizedBox(height:20),
    OutlinedButton.icon(onPressed:()=>_confirmLogout(context),icon:const Icon(Icons.logout),label:const Text('Sair da conta')),
    const SizedBox(height:16),const Text('Espaço Mente e Corpo · Clínica Integrada',textAlign:TextAlign.center,style:TextStyle(color:ClinicTheme.muted,fontSize:10)),
  ]);
  Widget _metric(String label,dynamic value)=>Padding(padding:const EdgeInsets.symmetric(vertical:4),child:Row(children:[Expanded(child:Text(label,style:const TextStyle(color:ClinicTheme.muted,fontSize:12))),Text('${value??0}',style:const TextStyle(fontWeight:FontWeight.w800))]));
  Future<void> _confirmLogout(BuildContext context)async{final ok=await showDialog<bool>(context:context,builder:(_)=>AlertDialog(title:const Text('Sair do sistema?'),content:const Text('Sua sessão será encerrada neste dispositivo.'),actions:[TextButton(onPressed:()=>Navigator.pop(context,false),child:const Text('Continuar conectado')),FilledButton(onPressed:()=>Navigator.pop(context,true),child:const Text('Sair'))]));if(ok==true)await widget.onLogout();}
}
