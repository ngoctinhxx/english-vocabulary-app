"""Evaluate the pretrained YOLOv8n model on the local COCO128 sanity-check set.

This script does not train or fine-tune the model. COCO128 uses the same 128
images for train and validation, so its metrics are suitable for pipeline
verification only, not for claims about general model accuracy.
"""
import argparse
from pathlib import Path
import tempfile

import ultralytics
import yaml
from ultralytics import YOLO


def main() -> None:
    project_root = Path(__file__).resolve().parents[1]
    default_dataset = project_root / "data" / "test" / "coco128" / "coco128"

    parser = argparse.ArgumentParser()
    parser.add_argument("--dataset", type=Path, default=default_dataset)
    parser.add_argument("--model", default=str(Path(__file__).parent / "yolov8n.pt"))
    parser.add_argument("--imgsz", type=int, default=640)
    parser.add_argument("--batch", type=int, default=8)
    parser.add_argument("--device", default="cpu")
    parser.add_argument("--plots", action="store_true", help="Xuất confusion matrix và các đường cong đánh giá")
    args = parser.parse_args()

    dataset = args.dataset.resolve()
    image_dir = dataset / "images" / "train2017"
    label_dir = dataset / "labels" / "train2017"
    image_count = len(list(image_dir.glob("*.jpg")))
    label_count = len(list(label_dir.glob("*.txt")))
    if image_count != 128 or label_count != 128:
        raise SystemExit(
            f"COCO128 không đầy đủ: tìm thấy {image_count} ảnh và {label_count} nhãn."
        )

    official_yaml = (
        Path(ultralytics.__file__).resolve().parent
        / "cfg"
        / "datasets"
        / "coco128.yaml"
    )
    config = yaml.safe_load(official_yaml.read_text(encoding="utf-8"))
    config["path"] = dataset.as_posix()
    config["train"] = "images/train2017"
    config["val"] = "images/train2017"
    config.pop("download", None)

    with tempfile.TemporaryDirectory(prefix="coco128_eval_") as temp_dir:
        dataset_yaml = Path(temp_dir) / "coco128-local.yaml"
        dataset_yaml.write_text(
            yaml.safe_dump(config, allow_unicode=True, sort_keys=False),
            encoding="utf-8",
        )
        model = YOLO(args.model)
        metrics = model.val(
            data=str(dataset_yaml),
            split="val",
            imgsz=args.imgsz,
            batch=args.batch,
            device=args.device,
            plots=args.plots,
            verbose=False,
            project=str(project_root / "test-results"),
            name="coco128-yolov8n",
            exist_ok=True,
        )

    speed = metrics.speed
    print("\n=== COCO128 SANITY-CHECK RESULT ===")
    print(f"Images: {image_count}")
    print(f"Precision: {metrics.box.mp:.4f}")
    print(f"Recall: {metrics.box.mr:.4f}")
    print(f"mAP50: {metrics.box.map50:.4f}")
    print(f"mAP50-95: {metrics.box.map:.4f}")
    print(f"Inference time: {speed.get('inference', 0):.2f} ms/image")
    print("Lưu ý: COCO128 chỉ dùng để kiểm tra pipeline, không đại diện tập test độc lập.")


if __name__ == "__main__":
    main()
