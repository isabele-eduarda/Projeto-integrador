import 'package:material_ui/material_ui.dart';
import '../services/api_client.dart';
import '../widgets/common.dart';
import '../theme.dart';

class ConsultationsScreen extends StatefulWidget {
  const ConsultationsScreen({super.key});
  @override
  State<ConsultationsScreen> createState() => _ConsultationsScreenState();
}

class _ConsultationsScreenState extends State<ConsultationsScreen> {
  bool _loading = true; String? _error; List<Map<String,dynamic>> _items=[]; String _filter='all';
  @override
  void initState(){super.initState();_load();}
  Future<void> _load() async { setState(()=>_loading=true); try { final data=await ApiClient.get('appointments/'); _items=(data as List).map((e)=>Map<String,dynamic>.from(e as Map)).toList(); } catch(e){_error=e.toString();} if(mounted)setState(()=>_loading=false); }
  @override
  Widget build(BuildContext context){
    final visible=_items.where((a)=>_filter=='all'||a['status']==_filter).toList();
    return ListView(padding:const EdgeInsets.all(16),children:[
      const SectionTitle('Consultas',subtitle:'Histórico de atendimentos e situação'),
      const SizedBox(height:14),
      SingleChildScrollView(scrollDirection:Axis.horizontal,child:Row(children:[_filterChip('Todas','all'),_filterChip('Agendadas','scheduled'),_filterChip('Realizadas','completed'),_filterChip('Canceladas','cancelled'),_filterChip('Não compareceu','no_show')])),
      const SizedBox(height:14),
      if(_loading)const Center(child:Padding(padding:EdgeInsets.all(32),child:CircularProgressIndicator()))
      else if(_error!=null)ErrorPanel(message:_error!,onRetry:_load)
      else if(visible.isEmpty)const EmptyState(title:'Nenhuma consulta encontrada',subtitle:'As consultas aparecerão neste histórico.',icon:Icons.assignment_outlined)
      else ...visible.map((a)=>Card(margin:const EdgeInsets.only(bottom:9),child:ListTile(
        leading:const CircleAvatar(backgroundColor:ClinicTheme.surfaceAlt,child:Icon(Icons.event_note,color:Color(0xFFB9D8C4))),
        title:Text(a['patient_name']?.toString()??'Paciente',style:const TextStyle(fontWeight:FontWeight.w700,fontSize:13)),
        subtitle:Text('${a['appointment_date']} · ${(a['start_time']??'').toString().substring(0,5)}\n${a['professional_name']??''} · ${a['specialty_name']??''}',style:const TextStyle(color:ClinicTheme.muted,fontSize:10)),
        isThreeLine:true,trailing:StatusChip(a['status']?.toString()??'scheduled'),
      ))),
    ]);
  }
  Widget _filterChip(String label,String value)=>Padding(padding:const EdgeInsets.only(right:7),child:ChoiceChip(label:Text(label),selected:_filter==value,onSelected:(_)=>setState(()=>_filter=value)));
}
