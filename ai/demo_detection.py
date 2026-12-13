"""Run YOLOv8n on sample COCO128 images and save annotated result images."""
import argparse
import json
from pathlib import Path
from statistics import mean
from time import perf_counter

import matplotlib.pyplot as plt
from ultralytics import YOLO


def main() -> None:
    project_root = Path(__file__).resolve().parents[1]
    default_images = project_root / "data" / "test" / "coco128" / "coco128" / "images" / "train2017"
    output = project_root / "test-results" / "detection-demo"

    parser = argparse.ArgumentParser()
    parser.add_argument("--images", type=Path, default=default_images)
    parser.add_argument("--model", default=str(Path(__file__).parent / "yolov8n.pt"))
    parser.add_argument("--count", type=int, default=12)
    parser.add_argument("--imgsz", type=int, default=640)
    parser.add_argument("--confidence", type=float, default=0.25)
    parser.add_argument("--device", default="cpu")
    args = parser.parse_args()

    images = sorted(args.images.resolve().glob("*.jpg"))[: args.count]
    if not images:
        raise SystemExit(f"Không tìm thấy ảnh JPG trong {args.images}")
    output.mkdir(parents=True, exist_ok=True)
    model = YOLO(args.model)

    started = perf_counter()
    results = model.predict(
        source=[str(path) for path in images],
        imgsz=args.imgsz,
        conf=args.confidence,
        device=args.device,
        verbose=False,
    )
    elapsed = perf_counter() - started

    summary = []
    class_counts: dict[str, int] = {}
    confidences = []
    inference_times = []
    for image_path, result in zip(images, results):
        annotated_path = output / f"{image_path.stem}_result.jpg"
        result.save(filename=str(annotated_path))
        detections = []
        inference_times.append(float(result.speed.get("inference", 0)))
        for box in result.boxes:
            label = result.names[int(box.cls.item())]
            confidence = float(box.conf.item())
            class_counts[label] = class_counts.get(label, 0) + 1
            confidences.append(confidence)
            detections.append({
                "label": label,
                "confidence": round(confidence, 4),
                "bbox": [round(float(value), 2) for value in box.xyxy[0].tolist()],
            })
        summary.append({"source": image_path.name, "result": annotated_path.name, "detections": detections})

    (output / "detections.json").write_text(
        json.dumps(summary, ensure_ascii=False, indent=2), encoding="utf-8"
    )

    labels = sorted(class_counts, key=class_counts.get, reverse=True)
    if labels:
        plt.figure(figsize=(12, 6))
        plt.bar(labels, [class_counts[label] for label in labels], color="#4F46E5")
        plt.title("Detected objects by class")
        plt.xlabel("COCO class")
        plt.ylabel("Number of detections")
        plt.xticks(rotation=45, ha="right")
        plt.tight_layout()
        plt.savefig(output / "detected_classes.png", dpi=160)
        plt.close()

    if confidences:
        plt.figure(figsize=(8, 5))
        plt.hist(confidences, bins=10, range=(0, 1), color="#06B6D4", edgecolor="white")
        plt.axvline(0.7, color="#10B981", linestyle="--", label="High confidence (0.70)")
        plt.axvline(0.4, color="#F59E0B", linestyle="--", label="Low confidence (0.40)")
        plt.title("Detection confidence distribution")
        plt.xlabel("Confidence")
        plt.ylabel("Number of detections")
        plt.legend()
        plt.tight_layout()
        plt.savefig(output / "confidence_distribution.png", dpi=160)
        plt.close()

    print("\n=== DETECTION DEMO ===")
    print(f"Images: {len(images)}")
    print(f"Detections: {sum(class_counts.values())}")
    print(f"Average confidence: {mean(confidences):.4f}" if confidences else "Average confidence: N/A")
    print(f"Average model inference: {mean(inference_times):.2f} ms/image")
    print(f"End-to-end elapsed: {elapsed:.2f} seconds")
    print(f"Results: {output}")


if __name__ == "__main__":
    main()
