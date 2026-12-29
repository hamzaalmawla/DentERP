"""Media routes under /api/v1/ (design section 7)."""

from django.urls import path

from . import views

app_name = "media"

urlpatterns = [
    path("media/", views.MediaUploadView.as_view(), name="media-upload"),
    path("media/<int:pk>/", views.MediaDetailView.as_view(), name="media-detail"),
    path("patients/<int:pk>/media/", views.PatientMediaView.as_view(), name="patient-media"),
    path("sensor-bridges/images/", views.SensorUploadView.as_view(), name="sensor-image-upload"),
    path("sensor-bridges/taken/", views.SensorTakenView.as_view(), name="sensor-images-taken"),
    path("sensor-images/", views.SensorImagesView.as_view(), name="sensor-images"),
    path("sensor-images/<int:pk>/", views.SensorImageView.as_view(), name="sensor-image"),
    path(
        "sensor-images/<int:pk>/attach/",
        views.SensorImageAttachView.as_view(),
        name="sensor-image-attach",
    ),
]
