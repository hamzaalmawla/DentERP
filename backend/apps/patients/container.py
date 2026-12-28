"""Builds the patients services with their real adapters (design section 5).

Other modules' facades are passed lazily (``core.lazy``): diagnosis and workcards will need
patients, and patients needs them, so no container builds another while it is being built.
"""

from apps.academics import container as academics
from apps.accounts import container as accounts
from apps.core import container as core
from apps.diagnosis import container as diagnosis
from apps.notifications import container as notifications
from apps.setup import container as setup
from apps.workcards import container as workcards

from .application.facade import PatientsFacade, PatientsFacadeService
from .application.queries import (
    DiagnosisClinics,
    PatientQueries,
    QueueQueries,
    ResolveScope,
    StudentChoices,
    UserNames,
)
from .application.services import (
    AssignFromQueue,
    CancelQueueEntry,
    EditPatientDetails,
    RegisterPatient,
    SendToDiagnosisQueue,
    TransferPatient,
)
from .infrastructure.repositories import (
    OrmAssignmentRepository,
    OrmDiagnosisQueueRepository,
    OrmFileNumberGenerator,
    OrmPatientRepository,
    OrmTransferRepository,
)


def resolve_scope() -> ResolveScope:
    return ResolveScope(core.lazy(academics.facade))


def patient_queries() -> PatientQueries:
    return PatientQueries(
        OrmPatientRepository(),
        OrmAssignmentRepository(),
        resolve_scope(),
        core.lazy(diagnosis.facade),
        accounts=core.lazy(accounts.facade),
    )


def queue_queries() -> QueueQueries:
    return QueueQueries(OrmDiagnosisQueueRepository(), resolve_scope(), core.clock())


def facade() -> PatientsFacade:
    """What other modules' containers pass to their services as the patients port."""
    return PatientsFacadeService(
        patients=OrmPatientRepository(),
        assignments=OrmAssignmentRepository(),
        queue=OrmDiagnosisQueueRepository(),
        queries=patient_queries(),
        clock=core.clock(),
        audit=core.audit_logger(),
        uow=core.unit_of_work(),
    )


def register_patient() -> RegisterPatient:
    return RegisterPatient(
        OrmPatientRepository(),
        OrmFileNumberGenerator(),
        core.clock(),
        core.audit_logger(),
        core.unit_of_work(),
    )


def edit_patient_details() -> EditPatientDetails:
    return EditPatientDetails(
        OrmPatientRepository(), core.clock(), core.audit_logger(), core.unit_of_work()
    )


def send_to_diagnosis_queue() -> SendToDiagnosisQueue:
    return SendToDiagnosisQueue(
        OrmPatientRepository(),
        OrmDiagnosisQueueRepository(),
        core.lazy(setup.facade),
        core.clock(),
        core.audit_logger(),
        core.unit_of_work(),
    )


def assign_from_queue() -> AssignFromQueue:
    return AssignFromQueue(
        OrmDiagnosisQueueRepository(),
        OrmAssignmentRepository(),
        resolve_scope(),
        core.lazy(academics.facade),
        core.lazy(accounts.facade),
        core.clock(),
        core.audit_logger(),
        core.unit_of_work(),
        core.lazy(notifications.facade),
    )


def cancel_queue_entry() -> CancelQueueEntry:
    return CancelQueueEntry(
        OrmDiagnosisQueueRepository(),
        resolve_scope(),
        core.clock(),
        core.audit_logger(),
        core.unit_of_work(),
    )


def transfer_patient() -> TransferPatient:
    return TransferPatient(
        OrmPatientRepository(),
        OrmAssignmentRepository(),
        OrmTransferRepository(),
        resolve_scope(),
        core.lazy(accounts.facade),
        core.lazy(workcards.facade),
        core.lazy(diagnosis.facade),
        core.clock(),
        core.audit_logger(),
        core.unit_of_work(),
        core.lazy(notifications.facade),
    )


def diagnosis_clinics() -> DiagnosisClinics:
    return DiagnosisClinics(core.lazy(setup.facade))


def student_choices() -> StudentChoices:
    return StudentChoices(
        OrmAssignmentRepository(),
        resolve_scope(),
        core.lazy(academics.facade),
        core.lazy(accounts.facade),
    )


def user_names() -> UserNames:
    """One per page: it remembers the names it read."""
    return UserNames(core.lazy(accounts.facade))
