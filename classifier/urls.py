from django.urls import path

from . import views


app_name = "classifier"

urlpatterns = [
    path("", views.upload_page, name="upload_page"),
    path("api/upload/", views.api_upload_video, name="api_upload_video"),
]
