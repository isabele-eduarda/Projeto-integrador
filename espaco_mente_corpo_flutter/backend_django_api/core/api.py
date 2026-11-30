from datetime import datetime, timedelta
from copy import copy

from django.contrib.auth import get_user_model
from django.db.models import Q
from django.utils import timezone
from rest_framework import serializers, status, viewsets
from rest_framework.decorators import action
from rest_framework.permissions import BasePermission, IsAuthenticated
from rest_framework.response import Response
from rest_framework.views import APIView

from .models import (
    Appointment, AuditEvent, ClinicalRecord, Patient, ProfessionalAvailability,
    ProfessionalProfile, Room, Specialty,
)
from .services import appointment_conflict, log_event

User = get_user_model()


def is_clinic_admin(user):
    if not user or not user.is_authenticated:
        return False
    if user.is_superuser:
        return True
    try:
        return user.professional_profile.role == ProfessionalProfile.ROLE_ADMIN
    except ProfessionalProfile.DoesNotExist:
        return False


def has_clinical_access(user):
    if is_clinic_admin(user):
        return True
    try:
        return bool(user.professional_profile.can_access_records)
    except ProfessionalProfile.DoesNotExist:
        return False


class IsClinicAdmin(BasePermission):
    def has_permission(self, request, view):
        return is_clinic_admin(request.user)


class HasClinicalAccess(BasePermission):
    def has_permission(self, request, view):
        return has_clinical_access(request.user)


class PatientSerializer(serializers.ModelSerializer):
    age = serializers.IntegerField(read_only=True)
    guardian_display = serializers.CharField(read_only=True)

    class Meta:
        model = Patient
        fields = [
            "id", "full_name", "birth_date", "age", "sex", "cpf", "no_cpf",
            "phone", "email", "self_guardian", "guardian_name", "guardian_age",
            "guardian_birth_date", "guardian_relationship", "guardian_profession",
            "guardian_display", "street", "neighborhood", "status", "notes",
            "created_at", "updated_at",
        ]
        read_only_fields = ["id", "age", "guardian_display", "created_at", "updated_at"]


class SpecialtySerializer(serializers.ModelSerializer):
    class Meta:
        model = Specialty
        fields = ["id", "name", "description", "active", "public_on_site"]


class RoomSerializer(serializers.ModelSerializer):
    class Meta:
        model = Room
        fields = ["id", "name", "active"]


class ProfessionalSerializer(serializers.ModelSerializer):
    name = serializers.SerializerMethodField()
    specialty_name = serializers.CharField(source="professional_profile.specialty.name", read_only=True, default="")
    role = serializers.CharField(source="professional_profile.role", read_only=True, default="basic")

    class Meta:
        model = User
        fields = ["id", "username", "name", "specialty_name", "role", "is_active"]

    def get_name(self, obj):
        return obj.get_full_name() or obj.username


class AppointmentSerializer(serializers.ModelSerializer):
    patient_name = serializers.CharField(source="patient.full_name", read_only=True)
    professional_name = serializers.SerializerMethodField()
    specialty_name = serializers.CharField(source="specialty.name", read_only=True)
    room_name = serializers.CharField(source="room.name", read_only=True, default="")

    patient = serializers.PrimaryKeyRelatedField(queryset=Patient.objects.all())
    professional = serializers.PrimaryKeyRelatedField(
        queryset=User.objects.filter(is_active=True, professional_profile__is_professional=True)
    )
    specialty = serializers.PrimaryKeyRelatedField(queryset=Specialty.objects.filter(active=True))
    room = serializers.PrimaryKeyRelatedField(queryset=Room.objects.filter(active=True), allow_null=True, required=False)

    class Meta:
        model = Appointment
        fields = [
            "id", "patient", "patient_name", "professional", "professional_name",
            "specialty", "specialty_name", "room", "room_name", "appointment_date",
            "start_time", "end_time", "modality", "status", "observation",
            "cancellation_reason", "created_at",
        ]
        read_only_fields = ["id", "status", "cancellation_reason", "created_at"]

    def get_professional_name(self, obj):
        return obj.professional.get_full_name() or obj.professional.username

    def validate(self, attrs):
        start = attrs.get("start_time", getattr(self.instance, "start_time", None))
        end = attrs.get("end_time", getattr(self.instance, "end_time", None))
        if start and end and end <= start:
            raise serializers.ValidationError({"end_time": "O horário final deve ser posterior ao inicial."})
        return attrs


class AvailabilitySerializer(serializers.ModelSerializer):
    professional_name = serializers.SerializerMethodField()
    room_name = serializers.CharField(source="room.name", read_only=True, default="")
    weekday_label = serializers.CharField(source="get_weekday_display", read_only=True)

    class Meta:
        model = ProfessionalAvailability
        fields = ["id", "professional", "professional_name", "weekday", "weekday_label", "start_time", "end_time", "modality", "room", "room_name", "active"]

    def get_professional_name(self, obj):
        return obj.professional.get_full_name() or obj.professional.username


class ClinicalRecordSerializer(serializers.ModelSerializer):
    patient_name = serializers.CharField(source="patient.full_name", read_only=True)
    professional_name = serializers.SerializerMethodField()

    class Meta:
        model = ClinicalRecord
        fields = ["id", "patient", "patient_name", "professional", "professional_name", "appointment", "content", "created_at", "updated_at"]
        read_only_fields = ["id", "professional", "created_at", "updated_at"]

    def get_professional_name(self, obj):
        return obj.professional.get_full_name() or obj.professional.username


class MeAPIView(APIView):
    permission_classes = [IsAuthenticated]

    def get(self, request):
        user = request.user
        try:
            profile = user.professional_profile
            role = profile.role
            can_records = profile.can_access_records or is_clinic_admin(user)
            specialty = profile.specialty.name if profile.specialty else ""
        except ProfessionalProfile.DoesNotExist:
            role, can_records, specialty = ("admin" if user.is_superuser else "basic"), user.is_superuser, ""
        return Response({
            "id": user.pk,
            "username": user.username,
            "name": user.get_full_name() or user.username,
            "email": user.email,
            "role": "admin" if is_clinic_admin(user) else role,
            "is_admin": is_clinic_admin(user),
            "can_access_records": can_records,
            "specialty": specialty,
        })


class DashboardAPIView(APIView):
    permission_classes = [IsAuthenticated]

    def get(self, request):
        today = timezone.localdate()
        appointments = Appointment.objects.select_related("patient", "professional", "specialty", "room").filter(appointment_date=today).exclude(status="cancelled")
        next_items = appointments.order_by("start_time")[:6]
        return Response({
            "date": today.isoformat(),
            "patients_total": Patient.objects.count(),
            "patients_active": Patient.objects.filter(status="active").count(),
            "appointments_today": appointments.count(),
            "appointments_pending": appointments.filter(status__in=["scheduled", "confirmed", "waiting"]).count(),
            "appointments": AppointmentSerializer(next_items, many=True).data,
        })


class PatientViewSet(viewsets.ModelViewSet):
    serializer_class = PatientSerializer
    permission_classes = [IsAuthenticated]
    http_method_names = ["get", "post", "put", "patch", "head", "options"]

    def get_queryset(self):
        qs = Patient.objects.all()
        query = self.request.query_params.get("search", "").strip()
        status_value = self.request.query_params.get("status", "")
        if query:
            qs = qs.filter(Q(full_name__icontains=query) | Q(guardian_name__icontains=query) | Q(cpf__icontains=query) | Q(phone__icontains=query))
        if status_value in ["active", "inactive"]:
            qs = qs.filter(status=status_value)
        return qs.order_by("full_name")

    def perform_create(self, serializer):
        patient = serializer.save(created_by=self.request.user)
        log_event(self.request.user, "Cadastro", patient, "Paciente cadastrado pelo aplicativo Flutter.")

    def perform_update(self, serializer):
        patient = serializer.save()
        log_event(self.request.user, "Edição", patient, "Cadastro administrativo atualizado pelo aplicativo Flutter.")


class SpecialtyViewSet(viewsets.ReadOnlyModelViewSet):
    serializer_class = SpecialtySerializer
    permission_classes = [IsAuthenticated]
    queryset = Specialty.objects.filter(active=True).order_by("name")


class RoomViewSet(viewsets.ReadOnlyModelViewSet):
    serializer_class = RoomSerializer
    permission_classes = [IsAuthenticated]
    queryset = Room.objects.filter(active=True).order_by("name")


class ProfessionalViewSet(viewsets.ReadOnlyModelViewSet):
    serializer_class = ProfessionalSerializer
    permission_classes = [IsAuthenticated]

    def get_queryset(self):
        return User.objects.filter(is_active=True, professional_profile__is_professional=True).select_related("professional_profile", "professional_profile__specialty").order_by("first_name", "username")


class AppointmentViewSet(viewsets.ModelViewSet):
    serializer_class = AppointmentSerializer
    permission_classes = [IsAuthenticated]
    http_method_names = ["get", "post", "put", "patch", "head", "options"]

    def get_queryset(self):
        qs = Appointment.objects.select_related("patient", "professional", "specialty", "room").all()
        params = self.request.query_params
        date_value = params.get("date")
        from_value = params.get("from")
        to_value = params.get("to")
        status_value = params.get("status")
        professional = params.get("professional")
        query = params.get("search", "").strip()
        if date_value:
            qs = qs.filter(appointment_date=date_value)
        if from_value:
            qs = qs.filter(appointment_date__gte=from_value)
        if to_value:
            qs = qs.filter(appointment_date__lte=to_value)
        if status_value:
            qs = qs.filter(status=status_value)
        if professional:
            qs = qs.filter(professional_id=professional)
        if query:
            qs = qs.filter(Q(patient__full_name__icontains=query) | Q(patient__guardian_name__icontains=query))
        return qs.order_by("-appointment_date", "start_time")

    def perform_create(self, serializer):
        data = serializer.validated_data
        end_time = data.get("end_time") or (datetime.combine(data["appointment_date"], data["start_time"]) + timedelta(minutes=50)).time()
        payload = dict(data)
        payload["end_time"] = end_time
        candidate = Appointment(**payload, created_by=self.request.user)
        conflict = appointment_conflict(candidate)
        if conflict:
            raise serializers.ValidationError({"detail": conflict})
        appointment = serializer.save(created_by=self.request.user, end_time=end_time)
        log_event(self.request.user, "Agendamento", appointment, f"Agendamento criado para {appointment.patient.full_name} pelo aplicativo Flutter.")

    def perform_update(self, serializer):
        candidate = copy(serializer.instance)
        for field, value in serializer.validated_data.items():
            setattr(candidate, field, value)
        if not candidate.end_time:
            candidate.end_time = (datetime.combine(candidate.appointment_date, candidate.start_time) + timedelta(minutes=50)).time()
        conflict = appointment_conflict(candidate)
        if conflict:
            raise serializers.ValidationError({"detail": conflict})
        appointment = serializer.save(end_time=candidate.end_time)
        log_event(self.request.user, "Edição de agendamento", appointment, "Agendamento atualizado pelo aplicativo Flutter.")

    @action(detail=True, methods=["post"])
    def cancel(self, request, pk=None):
        appointment = self.get_object()
        reason = str(request.data.get("reason", "")).strip()
        confirmation = str(request.data.get("confirmation", "")).strip().upper()
        if appointment.status in ["cancelled", "completed", "no_show"]:
            return Response({"detail": "Esta consulta não pode ser cancelada neste estado."}, status=status.HTTP_400_BAD_REQUEST)
        if not reason or confirmation != "CANCELAR":
            return Response({"detail": "Informe o motivo e confirme com CANCELAR."}, status=status.HTTP_400_BAD_REQUEST)
        appointment.status = "cancelled"
        appointment.cancellation_reason = reason[:250]
        appointment.cancelled_by = request.user
        appointment.cancelled_at = timezone.now()
        appointment.save()
        log_event(request.user, "Cancelamento", appointment, f"Consulta cancelada pelo aplicativo. Motivo: {reason}")
        return Response(self.get_serializer(appointment).data)

    @action(detail=True, methods=["post"])
    def complete(self, request, pk=None):
        appointment = self.get_object()
        if appointment.status in ["cancelled", "completed", "no_show"]:
            return Response({"detail": "Esta consulta não pode ser alterada neste estado."}, status=status.HTTP_400_BAD_REQUEST)
        appointment.status = "completed"
        appointment.save()
        log_event(request.user, "Consulta realizada", appointment, "Consulta marcada como realizada pelo aplicativo Flutter.")
        return Response(self.get_serializer(appointment).data)


class AvailabilityViewSet(viewsets.ReadOnlyModelViewSet):
    serializer_class = AvailabilitySerializer
    permission_classes = [IsAuthenticated]

    def get_queryset(self):
        qs = ProfessionalAvailability.objects.filter(active=True).select_related("professional", "room")
        if not is_clinic_admin(self.request.user):
            qs = qs.filter(professional=self.request.user)
        elif self.request.query_params.get("professional"):
            qs = qs.filter(professional_id=self.request.query_params["professional"])
        return qs.order_by("weekday", "start_time")


class ClinicalRecordViewSet(viewsets.ModelViewSet):
    serializer_class = ClinicalRecordSerializer
    permission_classes = [HasClinicalAccess]
    http_method_names = ["get", "post", "head", "options"]

    def get_queryset(self):
        qs = ClinicalRecord.objects.select_related("patient", "professional").all()
        if not is_clinic_admin(self.request.user):
            qs = qs.filter(professional=self.request.user)
        patient_id = self.request.query_params.get("patient")
        if patient_id:
            qs = qs.filter(patient_id=patient_id)
        return qs

    def perform_create(self, serializer):
        record = serializer.save(professional=self.request.user)
        log_event(self.request.user, "Registro clínico", record, "Registro clínico criado pelo aplicativo Flutter.")


class AdminOverviewAPIView(APIView):
    permission_classes = [IsClinicAdmin]

    def get(self, request):
        return Response({
            "professionals": User.objects.filter(professional_profile__is_professional=True).count(),
            "specialties": Specialty.objects.count(),
            "rooms": Room.objects.count(),
            "active_patients": Patient.objects.filter(status="active").count(),
            "recent_audit": [
                {"action": item.action, "object_type": item.object_type, "summary": item.summary, "created_at": item.created_at.isoformat(), "user": item.user.username if item.user else "Sistema"}
                for item in AuditEvent.objects.select_related("user")[:10]
            ],
        })
