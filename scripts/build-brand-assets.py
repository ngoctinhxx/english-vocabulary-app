"""Render the project's SVG logo into web/Android launcher assets.

Development-only dependency: pip install playwright. Uses installed Chrome.
The editable source remains app/mobile/assets/brand/vocalens-mark.svg.
"""
from pathlib import Path
import os
from playwright.sync_api import sync_playwright

ROOT = Path(__file__).resolve().parents[1]
MOBILE = ROOT / 'app/mobile'
SVG = (MOBILE / 'assets/brand/vocalens-mark.svg').read_text(encoding='utf-8')


def main():
    candidates = [
        Path(os.environ.get('PROGRAMFILES', 'C:/Program Files')) / 'Google/Chrome/Application/chrome.exe',
        Path(os.environ.get('LOCALAPPDATA', '')) / 'Google/Chrome/Application/chrome.exe',
    ]
    chrome = next((str(path) for path in candidates if path.exists()), None)
    if not chrome:
        raise RuntimeError('Install Chrome to render brand assets.')
    with sync_playwright() as playwright:
        browser = playwright.chromium.launch(executable_path=chrome, headless=True)
        page = browser.new_page(device_scale_factor=1)

        def render(path, size, maskable=False):
            path.parent.mkdir(parents=True, exist_ok=True)
            source = SVG.replace('rx="28"', 'rx="0"') if maskable else SVG
            page.set_viewport_size({'width': size, 'height': size})
            page.set_content('<style>html,body{margin:0;background:transparent}svg{display:block;width:100vw;height:100vh}</style>' + source)
            page.screenshot(path=str(path), omit_background=True)

        for size in [192, 512]:
            render(MOBILE / f'web/icons/Icon-{size}.png', size)
            render(MOBILE / f'web/icons/Icon-maskable-{size}.png', size, maskable=True)
        render(MOBILE / 'web/favicon.png', 48)
        render(MOBILE / 'assets/brand/vocalens-mark.png', 512)
        for density, size in [('mdpi', 48), ('hdpi', 72), ('xhdpi', 96), ('xxhdpi', 144), ('xxxhdpi', 192)]:
            render(MOBILE / f'android/app/src/main/res/mipmap-{density}/ic_launcher.png', size)
        browser.close()
    print('Rendered VocaLens logo for web and Android at all launcher densities.')


if __name__ == '__main__':
    main()
