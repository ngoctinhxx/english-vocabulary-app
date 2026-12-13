"""Read existing COCO128 annotations for the image quiz bank; images are unmodified."""
import hashlib
import json
from pathlib import Path
from PIL import Image

ROOT = Path(__file__).resolve().parents[1]
DATASET = ROOT / 'data/test/coco128/coco128'


def main():
    classes = json.loads((ROOT / 'server/seeds/vocabularies.json').read_text(encoding='utf-8'))
    items = []
    for annotation in sorted((DATASET / 'labels/train2017').glob('*.txt')):
        image = DATASET / 'images/train2017' / annotation.with_suffix('.jpg').name
        if not image.is_file():
            continue
        content = image.read_bytes()
        source_key = hashlib.sha256(content).hexdigest()[:24]
        with Image.open(image) as loaded:
            width, height = loaded.size
        boxes, labels = {}, set()
        for line in annotation.read_text().splitlines():
            parts = line.split()
            if len(parts) != 5:
                continue
            class_id = int(parts[0])
            if not 0 <= class_id < len(classes):
                continue
            label = classes[class_id]['label']
            labels.add(label)
            x, y, bw, bh = map(float, parts[1:])
            if bw * bh < .04 or bw * width < 36 or bh * height < 36:
                continue
            box = [max(0, x - bw / 2), max(0, y - bh / 2), min(1, x + bw / 2), min(1, y + bh / 2)]
            if label not in boxes or boxes[label][0] < bw * bh:
                boxes[label] = (bw * bh, box)
        for label, (_, bbox) in boxes.items():
            items.append({'image_key': source_key + '-' + str(next(i for i, value in enumerate(classes) if value['label'] == label)), 'source_key': source_key, 'source_file': str(image.relative_to(ROOT)), 'label': label, 'image_url': '/quiz-images/' + source_key + '.jpg', 'normalized_bbox': bbox, 'aspect_ratio': width / height, 'visible_labels': sorted(labels), 'source': 'coco128'})
    print(json.dumps(items))


if __name__ == '__main__':
    main()

