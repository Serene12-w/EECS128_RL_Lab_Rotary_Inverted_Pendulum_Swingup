"""Place two Multibody Explorer MP4s side by side for direct comparison."""

import argparse
from pathlib import Path

import cv2
import numpy as np


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("baseline", type=Path)
    parser.add_argument("trained", type=Path)
    parser.add_argument("output", type=Path)
    parser.add_argument("--trained-label", default="Lab 6b damping randomized")
    args = parser.parse_args()
    inputs = [cv2.VideoCapture(str(args.baseline)), cv2.VideoCapture(str(args.trained))]
    if not all(cap.isOpened() for cap in inputs):
        raise RuntimeError("Could not open both 3D videos")
    fps = inputs[0].get(cv2.CAP_PROP_FPS)
    if abs(fps - inputs[1].get(cv2.CAP_PROP_FPS)) > 0.01:
        raise ValueError("Video frame rates differ")
    writer = cv2.VideoWriter(str(args.output), cv2.VideoWriter_fourcc(*"mp4v"),
                             fps, (1920, 1080))
    if not writer.isOpened():
        raise RuntimeError(f"Could not create {args.output}")
    labels = ("Lab 6a baseline", args.trained_label)
    frames = 0
    try:
        while True:
            pair = [cap.read() for cap in inputs]
            if not all(ok for ok, _ in pair):
                break
            canvas = np.full((1080, 1920, 3), 35, dtype=np.uint8)
            for k, (_, frame) in enumerate(pair):
                height, width = frame.shape[:2]
                scale = min(940 / width, 960 / height)
                size = (round(width * scale), round(height * scale))
                image = cv2.resize(frame, size, interpolation=cv2.INTER_AREA)
                x = k * 960 + (960 - size[0]) // 2
                y = 80 + (960 - size[1]) // 2
                canvas[y:y+size[1], x:x+size[0]] = image
                cv2.putText(canvas, labels[k], (k*960+25, 50),
                            cv2.FONT_HERSHEY_SIMPLEX, 1, (255, 255, 255), 2, cv2.LINE_AA)
            cv2.line(canvas, (960, 0), (960, 1080), (255, 255, 255), 2)
            writer.write(canvas)
            frames += 1
    finally:
        writer.release()
        for cap in inputs:
            cap.release()
    if frames < 150:
        raise RuntimeError(f"Only {frames} paired frames were available")
    print(f"Saved {frames} frames to {args.output}")


if __name__ == "__main__":
    main()
