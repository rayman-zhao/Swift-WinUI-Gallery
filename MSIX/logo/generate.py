# 包内图标资产生成器：AppxManifest 引用的 Square44x44Logo / Square150x150Logo / StoreLogo
# 三个资源族的全部候选。scale 候选由 1024 母图 Lanczos 缩放；targetsize 候选取 App 图标
# ICO 的同尺寸条目，与任务栏、Alt+Tab 里 exe 自带图标逐像素一致。
# 依赖：Pillow。再生成：py MSIX/logo/generate.py
from pathlib import Path

from PIL import Image

REPO = Path(__file__).resolve().parents[2]
MASTER = Path(__file__).resolve().parent / "SwiftWinUIGallery.png"
ICO = REPO / "Sources/App/Assets/Icon/SwiftWinUIGallery.ico"
ASSETS = Path(__file__).resolve().parents[1] / "assets"

# 后缀 → 边长（像素）。scale-* 是 100%–400% 显示缩放下的候选，非整数档向上取整
SCALE = {
    "Square44x44Logo": {
        ".png": 44, ".scale-100.png": 44, ".scale-125.png": 55, ".scale-150.png": 66,
        ".scale-200.png": 88, ".scale-400.png": 176,
    },
    "Square150x150Logo": {
        ".png": 150, ".scale-100.png": 150, ".scale-125.png": 188, ".scale-150.png": 225,
        ".scale-200.png": 300, ".scale-400.png": 600,
    },
    "StoreLogo": {
        ".png": 50, ".scale-100.png": 50, ".scale-125.png": 63, ".scale-150.png": 75,
        ".scale-200.png": 100, ".scale-400.png": 200,
    },
}
# targetsize 是固定像素尺寸；altform-unplated / altform-lightunplated 是同一组图的另外两个限定符名
TARGET_SIZES = (16, 24, 32, 48, 256)
TARGET_FORMS = ("targetsize", "altform-unplated_targetsize", "altform-lightunplated_targetsize")


if __name__ == "__main__":
    master = Image.open(MASTER)
    ico = Image.open(ICO)
    ASSETS.mkdir(exist_ok=True)
    for name, variants in SCALE.items():
        for suffix, size in variants.items():
            master.resize((size, size), Image.LANCZOS).save(ASSETS / f"{name}{suffix}")
    for form in TARGET_FORMS:
        for size in TARGET_SIZES:
            ico.ico.getimage((size, size)).save(ASSETS / f"Square44x44Logo.{form}-{size}.png")
    count = sum(len(v) for v in SCALE.values()) + len(TARGET_FORMS) * len(TARGET_SIZES)
    print(f"written {count} files to {ASSETS}")
