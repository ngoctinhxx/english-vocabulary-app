import io
import os
from pathlib import Path
from PIL import Image, ImageOps, UnidentifiedImageError
from ultralytics import YOLO


class ObjectDetector:
    def __init__(self):
        model_name = os.getenv("YOLO_MODEL", str(Path(__file__).with_name("yolov8n.pt")))
        self.confidence = float(os.getenv("YOLO_CONFIDENCE", "0.25"))
        self.model = YOLO(model_name)

    def detect(self, content: bytes) -> list[dict]:
        try:
            image = ImageOps.exif_transpose(Image.open(io.BytesIO(content))).convert("RGB")
        except (UnidentifiedImageError, OSError) as exc:
            raise ValueError("Tệp tải lên không phải ảnh hợp lệ.") from exc

        result = self.model.predict(image, conf=self.confidence, device=os.getenv("YOLO_DEVICE", "cpu"), verbose=False)[0]
        detections = []
        for box in result.boxes:
            class_id = int(box.cls.item())
            detections.append({
                "label": result.names[class_id],
                "confidence": round(float(box.conf.item()), 4),
                "aspect_ratio": image.width / image.height,
                "normalized_bbox": [round(float(v), 6) for v in box.xyxyn[0].tolist()],
                "bbox": [round(float(value), 2) for value in box.xyxy[0].tolist()],
            })
        return sorted(detections, key=lambda item: item["confidence"], reverse=True)
