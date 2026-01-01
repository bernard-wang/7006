import os

import torch
from django.apps import AppConfig

from .models import CustomLSTM


class ClassifierConfig(AppConfig):
    default_auto_field = "django.db.models.BigAutoField"
    name = "classifier"

    model_: CustomLSTM = None

    def get_model(self) -> CustomLSTM:
        if self.model_ is None:
            # 只有在 Django 启动时运行一次
            model_path = os.path.join(
                os.path.dirname(__file__), "model_weights/baseline_model_10classes.pth"
            )

            # 1. 实例化类
            self.model_ = CustomLSTM(input_size=258, hidden_size=64, num_classes=10)

            # 2. 加载权重 (只保存 state_dict 的加载方式)
            try:
                state_dict = torch.load(model_path, map_location=torch.device("cpu"))
                self.model_.load_state_dict(state_dict)
                self.model_.eval()  # 开启预测模式，关闭 Dropout 和 BatchNormalization
                print("Successfully loaded Sign Language Model.")
            except Exception as e:
                print(f"Error loading model: {e}")

        return self.model_
