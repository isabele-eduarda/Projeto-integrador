import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';
import '../services/api_client.dart';
import '../theme.dart';
import '../widgets/common.dart';

class AppointmentsScreen extends StatefulWidget {
  const AppointmentsScreen({super.key});
  @override
  State<AppointmentsScreen> createState() => _AppointmentsScreenState();
}

class _AppointmentsScreenState extends State<AppointmentsScreen> {
  DateTime _date = DateTime.now(); bool _loading = true; String? _error; List<Map<String, dynamic>> _items = [];
  String get _iso => DateFormat('yyyy-MM-dd').format(_date);
  @override
  void initState() { super.initState(); _load(); }
  Future<void> _load() async {
    setState(() { _loading = true; _error = null; });
    try { final data = await ApiClient.get('appointments/?date=$_iso'); _items = (data as List).map((e) => Map<String, dynamic>.from(e as Map)).toList(); }
    catch(e) { _error = e.toString(); }
    if (mounted) setState(() => _loading = false);
  }
  Future<void> _newAppointment() async { final ok = await showDialog<bool>(context: context, builder: (_) => const AppointmentFormDialog()); if (ok == true) _load(); }
  Future<void> _chooseDate() async { final d = await showDatePicker(context: context, initialDate: _date, firstDate: DateTime(2020), lastDate: DateTime(2100)); if (d != null) { setState(() => _date = d); _load(); } }
  Future<void> _complete(Map<String,dynamic> a) async { try { await ApiClient.post('appointments/${a['id']}/complete/', {}); _load(); } catch(e) { _msg(e.toString()); } }
  Future<void> _cancel(Map<String,dynamic> a) async {
    final reason = TextEditingController(); final confirm = TextEditingController();
    final accepted = await showDialog<bool>(context: context, builder: (_) => AlertDialog(title: const Text('Cancelar agendamento'), content: Column(mainAxisSize: MainAxisSize.min, children: [Text('Paciente: ${a['patient_name']}'), const SizedBox(height: 12), TextField(controller: reason, decoration: const InputDecoration(labelText: 'Motivo do cancelamento')), const SizedBox(height: 10), TextField(controller: confirm, decoration: const InputDecoration(labelText: 'Digite CANCELAR'))]), actions: [TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Voltar')), FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Confirmar'))]));
    if (accepted == true) { try { await ApiClient.post('appointments/${a['id']}/cancel/', {'reason': reason.text.trim(), 'confirmation': confirm.text.trim()}); _load(); } catch(e) { _msg(e.toString()); } }
    reason.dispose(); confirm.dispose();
  }
  void _msg(String s) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(s)));

  @override
  Widget build(BuildContext context) => ListView(padding: const EdgeInsets.all(16), children: [
    SectionTitle('Agenda geral', subtitle: 'Agendamentos da clínica', trailing: IconButton.filled(onPressed: _newAppointment, icon: const Icon(Icons.add))),
    const SizedBox(height: 14),
    Card(child: ListTile(leading: const Icon(Icons.calendar_month, color: Color(0xFFB9D8C4)), title: Text(DateFormat("EEEE, dd 'de' MMMM 'de' yyyy", 'pt_BR').format(_date), style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13)), subtitle: const Text('Toque para escolher outra data', style: TextStyle(color: ClinicTheme.muted, fontSize: 10)), trailing: IconButton(onPressed: _chooseDate, icon: const Icon(Icons.edit_calendar_outlined)))),
    const SizedBox(height: 14),
    if (_loading) const Center(child: Padding(padding: EdgeInsets.all(32), child: CircularProgressIndicator()))
    else if (_error != null) ErrorPanel(message: _error!, onRetry: _load)
    else if (_items.isEmpty) const EmptyState(title: 'Agenda livre', subtitle: 'Não há atendimentos registrados para esta data.', icon: Icons.event_available_outlined)
    else ..._items.map((a) => _AppointmentCard(item: a, onComplete: () => _complete(a), onCancel: () => _cancel(a))),
  ]);
}

class _AppointmentCard extends StatelessWidget {
  const _AppointmentCard({required this.item, required this.onComplete, required this.onCancel});
  final Map<String, dynamic> item; final VoidCallback onComplete; final VoidCallback onCancel;
  @override
  Widget build(BuildContext context) {
    final status = item['status']?.toString() ?? 'scheduled';
    final terminal = ['completed','cancelled','no_show'].contains(status);
    return Card(margin: const EdgeInsets.only(bottom: 10), child: Padding(padding: const EdgeInsets.all(14), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [Container(padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 8), decoration: BoxDecoration(color: ClinicTheme.green.withValues(alpha: 0.23), borderRadius: BorderRadius.circular(10)), child: Text((item['start_time'] ?? '--:--').toString().substring(0,5), style: const TextStyle(fontWeight: FontWeight.w800, color: Color(0xFFB9D8C4)))), const SizedBox(width: 10), Expanded(child: Text(item['patient_name']?.toString() ?? 'Paciente', style: const TextStyle(fontWeight: FontWeight.w800))), StatusChip(status)]),
      const SizedBox(height: 10),
      Text('${item['professional_name'] ?? ''} · ${item['specialty_name'] ?? ''}', style: const TextStyle(color: ClinicTheme.muted, fontSize: 11)),
      const SizedBox(height: 3),
      Text('${item['modality'] ?? 'presencial'}${(item['room_name'] ?? '').toString().isEmpty ? '' : ' · ${item['room_name']}'}', style: const TextStyle(color: ClinicTheme.muted, fontSize: 10)),
      if (!terminal) ...[const Divider(height: 22), Row(mainAxisAlignment: MainAxisAlignment.end, children: [TextButton(onPressed: onCancel, child: const Text('Cancelar')), const SizedBox(width: 8), FilledButton.tonal(onPressed: onComplete, child: const Text('Marcar realizada'))])],
    ])));
  }
}

class AppointmentFormDialog extends StatefulWidget {
  const AppointmentFormDialog({super.key});
  @override
  State<AppointmentFormDialog> createState() => _AppointmentFormDialogState();
}

class _AppointmentFormDialogState extends State<AppointmentFormDialog> {
  final _key = GlobalKey<FormState>();
  bool _loading = true; bool _saving = false; String? _error;
  List<Map<String,dynamic>> _patients = [], _professionals = [], _specialties = [], _rooms = [];
  int? _patient, _professional, _specialty, _room;
  DateTime _date = DateTime.now(); TimeOfDay _time = TimeOfDay.now(); String _modality = 'presencial';
  @override
  void initState() { super.initState(); _loadOptions(); }
  Future<void> _loadOptions() async {
    try {
      final results = await Future.wait([ApiClient.get('patients/?status=active'), ApiClient.get('professionals/'), ApiClient.get('specialties/'), ApiClient.get('rooms/')]);
      _patients = (results[0] as List).map((e)=>Map<String,dynamic>.from(e as Map)).toList();
      _professionals = (results[1] as List).map((e)=>Map<String,dynamic>.from(e as Map)).toList();
      _specialties = (results[2] as List).map((e)=>Map<String,dynamic>.from(e as Map)).toList();
      _rooms = (results[3] as List).map((e)=>Map<String,dynamic>.from(e as Map)).toList();
    } catch(e) { _error = e.toString(); }
    if (mounted) setState(() => _loading = false);
  }
  Future<void> _save() async {
    if (!_key.currentState!.validate()) return;
    if (_patient == null || _professional == null || _specialty == null) { setState(() => _error = 'Selecione paciente, profissional e especialidade.'); return; }
    setState(() { _saving = true; _error = null; });
    final body = {'patient':_patient,'professional':_professional,'specialty':_specialty,'room':_room,'appointment_date':DateFormat('yyyy-MM-dd').format(_date),'start_time':'${_time.hour.toString().padLeft(2,'0')}:${_time.minute.toString().padLeft(2,'0')}:00','modality':_modality};
    try { await ApiClient.post('appointments/', body); if (mounted) Navigator.pop(context, true); }
    catch(e) { if (mounted) setState(() => _error = e.toString()); }
    finally { if (mounted) setState(() => _saving = false); }
  }
  @override
  Widget build(BuildContext context) => AlertDialog(
    backgroundColor: ClinicTheme.surface,
    title: const Text('Novo agendamento'),
    content: SizedBox(width: 460, child: _loading ? const SizedBox(height:140, child:Center(child:CircularProgressIndicator())) : _error != null && _patients.isEmpty ? Text(_error!, style: const TextStyle(color: Colors.orange)) : SingleChildScrollView(child: Form(key:_key, child: Column(mainAxisSize:MainAxisSize.min, children:[
      DropdownButtonFormField<int>(value:_patient, isExpanded:true, decoration:const InputDecoration(labelText:'Paciente'), items:_patients.map((p)=>DropdownMenuItem(value:p['id'] as int, child:Text(p['full_name'].toString(), overflow:TextOverflow.ellipsis))).toList(), onChanged:(v)=>setState(()=>_patient=v)),
      const SizedBox(height:10), DropdownButtonFormField<int>(value:_professional, isExpanded:true, decoration:const InputDecoration(labelText:'Profissional'), items:_professionals.map((p)=>DropdownMenuItem(value:p['id'] as int, child:Text(p['name'].toString(), overflow:TextOverflow.ellipsis))).toList(), onChanged:(v)=>setState(()=>_professional=v)),
      const SizedBox(height:10), DropdownButtonFormField<int>(value:_specialty, isExpanded:true, decoration:const InputDecoration(labelText:'Especialidade / serviço'), items:_specialties.map((p)=>DropdownMenuItem(value:p['id'] as int, child:Text(p['name'].toString(), overflow:TextOverflow.ellipsis))).toList(), onChanged:(v)=>setState(()=>_specialty=v)),
      const SizedBox(height:10), DropdownButtonFormField<int?>(value:_room, isExpanded:true, decoration:const InputDecoration(labelText:'Sala (opcional)'), items:[const DropdownMenuItem<int?>(value:null,child:Text('Sem sala definida')),..._rooms.map((p)=>DropdownMenuItem<int?>(value:p['id'] as int,child:Text(p['name'].toString())))], onChanged:(v)=>setState(()=>_room=v)),
      const SizedBox(height:10), ListTile(contentPadding:EdgeInsets.zero, leading:const Icon(Icons.calendar_today), title:Text(DateFormat('dd/MM/yyyy').format(_date)), trailing:TextButton(onPressed:()async{final d=await showDatePicker(context:context,initialDate:_date,firstDate:DateTime(2020),lastDate:DateTime(2100));if(d!=null)setState(()=>_date=d);},child:const Text('Data'))),
      ListTile(contentPadding:EdgeInsets.zero, leading:const Icon(Icons.access_time), title:Text(_time.format(context)), trailing:TextButton(onPressed:()async{final t=await showTimePicker(context:context,initialTime:_time);if(t!=null)setState(()=>_time=t);},child:const Text('Horário'))),
      const SizedBox(height:6), DropdownButtonFormField<String>(value:_modality,decoration:const InputDecoration(labelText:'Modalidade'),items:const[DropdownMenuItem(value:'presencial',child:Text('Presencial')),DropdownMenuItem(value:'online',child:Text('Online')),DropdownMenuItem(value:'domicilio',child:Text('Domicílio'))],onChanged:(v)=>setState(()=>_modality=v??'presencial')),
      if(_error!=null)...[const SizedBox(height:10),Text(_error!,style:const TextStyle(color:Color(0xFFE17E79),fontSize:12))],
    ])))),
    actions:[TextButton(onPressed:_saving?null:()=>Navigator.pop(context),child:const Text('Cancelar')),FilledButton(onPressed:_saving||_loading?null:_save,child:_saving?const SizedBox(width:18,height:18,child:CircularProgressIndicator(strokeWidth:2)):const Text('Agendar'))],
  );
}
