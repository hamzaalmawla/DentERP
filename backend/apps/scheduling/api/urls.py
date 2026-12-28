"""Scheduling routes under /api/v1/ (design section 7)."""

from django.urls import path

from . import views

app_name = "scheduling"

urlpatterns = [
    path("schedule/", views.ScheduleView.as_view(), name="schedule"),
    path("clinics/mine/", views.MyClinicsView.as_view(), name="clinics-mine"),
    path("clinics/<int:pk>/today/", views.ClinicTodayView.as_view(), name="clinic-today"),
    path("attendance/", views.AttendanceView.as_view(), name="attendance"),
    path("assignments/<int:pk>/move/", views.AssignmentMoveView.as_view(), name="assignment-move"),
    path("clinics/<int:pk>/chairs/now/", views.ChairsNowView.as_view(), name="chairs-now"),
    path(
        "clinics/<int:pk>/seatable-students/",
        views.SeatableStudentsView.as_view(),
        name="seatable-students",
    ),
    path("chairs/<int:pk>/seat/", views.SeatView.as_view(), name="chair-seat"),
    path("chairs/<int:pk>/free/", views.FreeView.as_view(), name="chair-free"),
    path("sensor-bridges/", views.SensorBridgesView.as_view(), name="sensor-bridges"),
]
