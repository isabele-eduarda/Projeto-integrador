import 'package:material_ui/material_ui.dart';
import '../services/api_client.dart';
import '../theme.dart';
import '../widgets/common.dart';

class ClinicalRecordsScreen extends StatefulWidget {
  const ClinicalRecordsScreen({super.key});
  @override
  State<ClinicalRecordsScreen> createState() => _ClinicalRecordsScreenState();
}

class _ClinicalRecordsScreenState extends State<ClinicalRecordsScreen> {
  bool _loading = true; String? _error; List<Map<String,dynamic>> _records=[];
  @override
  void initState(){super.initState();_load();}
  Future<void> _load() async {setState(()=>_loading=true);try{final data=await ApiClient.get('clinical-records/');_records=(data as List).map((e)=>Map<String,dynamic>.from(e as Map)).toList();_error=null;}catch(e){_error=e.toString();}if(mounted)setState(()=>_loading=false);}
  Future<void> _newRecord() async {final ok=await showDialog<bool>(context:context,builder:(_)=>const _ClinicalRecordForm());if(ok==true)_load();}
  @override
  Widget build(BuildContext context)=>Scaffold(
    appBar:AppBar(title:const Text('Prontuários')),
    floatingActionButton:FloatingActionButton.extended(onPressed:_newRecord,icon:const Icon(Icons.add),label:const Text('Novo registro')),
    body:ListView(padding:const EdgeInsets.all(16),children:[
      const Text('Registros clínicos',style:TextStyle(fontSize:20,fontWeight:FontWeight.w800)),
      const SizedBox(height:5),const Text('Área restrita a profissionais autorizados. Não há anexos de arquivos.',style:TextStyle(color:ClinicTheme.muted,fontSize:11)),
      const SizedBox(height:16),
      if(_loading)const Center(child:Padding(padding:EdgeInsets.all(32),child:CircularProgressIndicator()))
      else if(_error!=null)ErrorPanel(message:_error!,onRetry:_load)
      else if(_records.isEmpty)const EmptyState(title:'Nenhum registro clínico',subtitle:'Os registros autorizados aparecerão aqui.',icon:Icons.medical_information_outlined)
      else ..._records.map((r)=>Card(margin:const EdgeInsets.only(bottom:10),child:Padding(padding:const EdgeInsets.all(14),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(r['patient_name']?.toString()??'Paciente',style:const TextStyle(fontWeight:FontWeight.w800)),const SizedBox(height:4),Text('Profissional: ${r['professional_name']??''}',style:const TextStyle(color:ClinicTheme.muted,fontSize:10)),const SizedBox(height:10),Text(r['content']?.toString()??'',maxLines:5,overflow:TextOverflow.ellipsis,style:const TextStyle(fontSize:12)),const SizedBox(height:8),Text(r['created_at']?.toString()??'',style:const TextStyle(color:ClinicTheme.muted,fontSize:9))])))),
    ]),
  );
}

class _ClinicalRecordForm extends StatefulWidget { const _ClinicalRecordForm(); @override State<_ClinicalRecordForm> createState()=>_ClinicalRecordFormState(); }
class _ClinicalRecordFormState extends State<_ClinicalRecordForm>{
  bool _loading=true;bool _saving=false;String? _error;List<Map<String,dynamic>> _patients=[];int? _patient;final _content=TextEditingController();
  @override void initState(){super.initState();_load();}
  @override void dispose(){_content.dispose();super.dispose();}
  Future<void> _load()async{try{final data=await ApiClient.get('patients/?status=active');_patients=(data as List).map((e)=>Map<String,dynamic>.from(e as Map)).toList();}catch(e){_error=e.toString();}if(mounted)setState(()=>_loading=false);}
  Future<void> _save()async{if(_patient==null||_content.text.trim().isEmpty){setState(()=>_error='Selecione um paciente e escreva o registro.');return;}setState(()=>_saving=true);try{await ApiClient.post('clinical-records/',{'patient':_patient,'content':_content.text.trim()});if(mounted)Navigator.pop(context,true);}catch(e){if(mounted)setState(()=>_error=e.toString());}finally{if(mounted)setState(()=>_saving=false);}}
  @override Widget build(BuildContext context)=>AlertDialog(backgroundColor:ClinicTheme.surface,title:const Text('Novo registro clínico'),content:SizedBox(width:440,child:_loading?const SizedBox(height:120,child:Center(child:CircularProgressIndicator())):SingleChildScrollView(child:Column(mainAxisSize:MainAxisSize.min,children:[DropdownButtonFormField<int>(value:_patient,isExpanded:true,decoration:const InputDecoration(labelText:'Paciente'),items:_patients.map((p)=>DropdownMenuItem(value:p['id'] as int,child:Text(p['full_name'].toString(),overflow:TextOverflow.ellipsis))).toList(),onChanged:(v)=>setState(()=>_patient=v)),const SizedBox(height:12),TextField(controller:_content,minLines:5,maxLines:8,decoration:const InputDecoration(labelText:'Registro clínico',alignLabelWithHint:true)),if(_error!=null)...[const SizedBox(height:10),Text(_error!,style:const TextStyle(color:Color(0xFFE17E79),fontSize:11))]]))),actions:[TextButton(onPressed:_saving?null:()=>Navigator.pop(context),child:const Text('Cancelar')),FilledButton(onPressed:_saving||_loading?null:_save,child:_saving?const SizedBox(width:18,height:18,child:CircularProgressIndicator(strokeWidth:2)):const Text('Salvar'))]);
}
