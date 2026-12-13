import os
import io
import base64
from PIL import Image, ImageOps
from contextlib import asynccontextmanager
from fastapi import FastAPI, File, HTTPException, UploadFile
from detector import ObjectDetector

detector = None
MAX_BYTES = int(os.getenv("MAX_IMAGE_SIZE_MB", "5")) * 1024 * 1024


@asynccontextmanager
async def lifespan(app: FastAPI):
    global detector
    detector = ObjectDetector()
    yield


app = FastAPI(title="YOLOv8 Object Detection Service", version="1.0.0", lifespan=lifespan)


@app.get("/health")
def health():
    return {"status": "ok", "model_loaded": detector is not None}


@app.post("/detect")
async def detect(file: UploadFile = File(...)):
    if file.content_type not in {"image/jpeg", "image/png"}:
        raise HTTPException(status_code=415, detail="Chỉ hỗ trợ ảnh JPG, JPEG hoặc PNG.")
    content = await file.read(MAX_BYTES + 1)
    if len(content) > MAX_BYTES:
        raise HTTPException(status_code=413, detail="Ảnh vượt quá dung lượng cho phép.")
    try:
        detections = detector.detect(content)
        image = ImageOps.exif_transpose(Image.open(io.BytesIO(content))).convert("RGB")
        width, height = image.size
        image.thumbnail((480, 480))
        buffer = io.BytesIO()
        image.save(buffer, format="JPEG", quality=75)
        image_url = "data:image/jpeg;base64," + base64.b64encode(buffer.getvalue()).decode("ascii")
        return {"success": True, "detections": detections, "image_url": image_url, "image_width": width, "image_height": height}
    except ValueError as exc:
        raise HTTPException(status_code=400, detail=str(exc)) from exc
    except Exception as exc:
        raise HTTPException(status_code=500, detail="Không thể nhận diện ảnh.") from exc
