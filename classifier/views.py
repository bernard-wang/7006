import tempfile
from typing import TYPE_CHECKING

import torch
from django.apps import apps
from django.http import HttpRequest, JsonResponse
from django.shortcuts import render
from django.views.decorators.csrf import csrf_exempt

from .utils import preprocess_video_to_npy


if TYPE_CHECKING:
    from classifier.apps import ClassifierConfig
    from django.core.files.uploadedfile import UploadedFile


def upload_page(request: HttpRequest):
    """Render a simple upload page where users can upload a video."""
    return render(request, "classifier/upload.html")


@csrf_exempt
def api_upload_video(request: HttpRequest):
    """API endpoint that accepts a video file upload and returns a prediction.

    The video file is processed in memory and not persisted. For now the
    endpoint returns 0 as the predicted class.
    """
    if request.method != "POST":
        return JsonResponse({"status": "error", "message": "POST required"}, status=405)

    if "video" not in request.FILES:
        return JsonResponse(
            {"status": "error", "message": "No video file provided"}, status=400
        )

    uploaded_file: UploadedFile = request.FILES["video"]
    config: ClassifierConfig = apps.get_app_config("classifier")
    model = config.get_model()

    with tempfile.NamedTemporaryFile(suffix=".mp4") as tmp:
        for chunk in uploaded_file.chunks():
            tmp.write(chunk)
        tmp.flush()

        processed_data = preprocess_video_to_npy(tmp.name)

        # 3. 模型推理
        input_tensor = torch.FloatTensor(processed_data).unsqueeze(0)
        with torch.no_grad():
            output = model(input_tensor)
            prediction = torch.argmax(output, dim=1).item()

        # 4. 获取标签并清理临时文件
        labels = [
            "beli",
            "pukul",
            "kereta",
            "marah",
            "baik",
            "jangan",
            "main",
            "pinjam",
            "buat",
            "ribut",
        ]

        # 对应你的 label_map
        result = labels[prediction]

        return JsonResponse({"status": "success", "prediction": result})
