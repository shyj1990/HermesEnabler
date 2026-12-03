"""Regression test: the screen-resolution preset list must stay in sync.

BQSetScreenResolution (BQCore.m) validates the accepted width/height pairs
with a hardcoded whitelist. ResolutionOptionsView offers presets from
ContentModel.resolutionPresets (ContentModel.swift). If one side gains a
preset the other does not accept (or vice versa), the app shows a button
that always fails, or hides a value the core would accept.

The Ultra 49 mm canvas (410 x 502) is intentionally present in both lists
but gated: it is only offered while Ultra Faces are enabled and rejected by
the core otherwise.
"""

import re
from pathlib import Path

root = Path(__file__).resolve().parent.parent / "HermesEnabler2"


def test_preset_lists_match():
    objc_source = (root / "BQCore.m").read_text(encoding="utf-8")
    swift_source = (root / "ContentModel.swift").read_text(encoding="utf-8")

    objc_pairs = {
        (int(w), int(h))
        for w, h in re.findall(r"width == (\d+) && height == (\d+)", objc_source)
        # (0, 0) is the restore-original sentinel in BQSetScreenResolution,
        # not a preset.
        if (w, h) != ("0", "0")
    }
    swift_pairs = {
        (int(w), int(h))
        for w, h in re.findall(
            r'ResolutionPreset\(title: "[^"]+", width: (\d+), height: (\d+)\)',
            swift_source,
        )
    }

    assert objc_pairs == swift_pairs, (
        f"BQCore.m accepts {sorted(objc_pairs)} but ContentModel.swift offers "
        f"{sorted(swift_pairs)}; keep both preset lists identical."
    )


def test_ultra_canvas_present_and_gated():
    objc_source = (root / "BQCore.m").read_text(encoding="utf-8")
    swift_source = (root / "ContentModel.swift").read_text(encoding="utf-8")
    view_source = (root / "ResolutionOptionsView").with_suffix(".swift").read_text(encoding="utf-8")

    assert (410, 502) in {
        (int(w), int(h))
        for w, h in re.findall(r"width == (\d+) && height == (\d+)", objc_source)
    }, "The Ultra 49 mm canvas (410 x 502) must be accepted by BQSetScreenResolution."

    # The core must refuse it unless Ultra Faces are enabled.
    assert "The Ultra 49 mm canvas requires Ultra Faces to be enabled." in objc_source
    assert "ultraCompensation" in objc_source

    # The Swift list exposes it only through a filtered, named constant.
    assert "ultraCanvasPresetWidth = 410" in swift_source
    assert "ultraCanvasPresetWidth" in view_source


def test_46mm_guidance_present():
    faces_source = (root / "WatchFacesView.swift").read_text(encoding="utf-8")
    # The watch-faces page must warn 46 mm users about the class 29 strip and
    # point at the class 38 + Ultra canvas combination.
    assert "CGSize(width: 416, height: 496)" in faces_source
    assert "duplicated strip" in faces_source
    assert "410 × 502" in faces_source


if __name__ == "__main__":
    test_preset_lists_match()
    test_ultra_canvas_present_and_gated()
    test_46mm_guidance_present()
    print("Screen resolution preset consistency passed")
