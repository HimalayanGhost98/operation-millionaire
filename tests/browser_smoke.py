"""Exercise a fresh Chromium profile. Requires Playwright and a served web export."""
import argparse
from pathlib import Path
import shutil
from time import monotonic

from playwright.sync_api import sync_playwright

parser = argparse.ArgumentParser()
parser.add_argument("url")
parser.add_argument("output", type=Path)
parser.add_argument("--market", action="store_true")
parser.add_argument("--trial", action="store_true")
parser.add_argument("--drive", action="store_true")
parser.add_argument("--benchmark-only", action="store_true")
args = parser.parse_args()
args.output.mkdir(parents=True, exist_ok=True)
errors = []

with sync_playwright() as playwright:
    browser = playwright.chromium.launch(
        executable_path=shutil.which("chromium"),
        args=["--enable-unsafe-swiftshader", "--use-angle=swiftshader"],
    )
    page = browser.new_page(viewport={"width": 844, "height": 390}, has_touch=True, is_mobile=True)
    page.on("pageerror", lambda exc: errors.append(str(exc)))
    page.on("console", lambda msg: errors.append(msg.text) if msg.type == "error" else None)
    started = monotonic()
    page.goto(args.url, wait_until="domcontentloaded")
    page.wait_for_function("!document.getElementById('status')", timeout=90000)

    def frames(n):
        return page.evaluate("""n => new Promise(resolve => {
            let t = performance.now(), k = 0;
            function tick() {
                if (++k >= n) resolve(1000*n/(performance.now()-t));
                else requestAnimationFrame(tick);
            }
            tick();
        })""", n)

    def shot(label):
        frames(4)
        page.screenshot(path=args.output / (label + ".png"), timeout=60000)
        print(label, flush=True)

    def tap(x, y):
        # Account for the centered 960 by 540 gameplay area in landscape.
        page.touchscreen.tap(round(75.33 + x*390/540), round(y*390/540))
        frames(3)

    shot("street")
    assert "V12.0" in page.title(), page.title()
    print("Time through first capture", monotonic()-started, "24-frame rAF rate", frames(24), flush=True)
    if args.benchmark_only:
        pass
    elif args.market:
        tap(701,47)
        tap(612,444)
        shot("more")
        tap(600,195)
        shot("explore")
        tap(320,198)
        frames(26)
        shot("door")
        tap(812,475)
        shot("market")
        cdp=page.context.new_cdp_session(page)
        cdp.send("Input.dispatchTouchEvent", {"type":"touchStart","touchPoints":[{"x":158,"y":269}]})
        frames(15)
        cdp.send("Input.dispatchTouchEvent", {"type":"touchEnd","touchPoints":[]})
        shot("counter")
        tap(812,475)
        shot("service")
        tap(320,198)
        shot("lunch")
        print("RAF",frames(24))
    elif args.trial:
        tap(831,410)
        tap(320,260)
        shot("sport")
        tap(323,261)
        shot("trial")
        cdp = page.context.new_cdp_session(page)
        cdp.send("Input.dispatchTouchEvent", {"type":"touchStart","touchPoints":[{"x":706,"y":328}]})
        frames(10)
        shot('accelerate')
        cdp.send("Input.dispatchTouchEvent", {"type":"touchEnd","touchPoints":[]})
        tap(831,239)
        shot("returned")
        tap(695,410)
        shot("jump")
    elif args.drive:
        tap(829, 409)
        shot("garage")
        tap(320, 198)
        shot("model")
        tap(320,198)
        shot("owned")
        tap(834,416)
        frames(10)
        shot("drive")
        cdp = page.context.new_cdp_session(page)
        def hold(x, y):
            cdp.send("Input.dispatchTouchEvent", {"type":"touchStart",
                "touchPoints":[{"x":round(75.33+x*390/540),"y":round(y*390/540)}]})
        def release():
            cdp.send("Input.dispatchTouchEvent", {"type":"touchEnd","touchPoints":[]})
        hold(872,454)
        print("Driving rAF",frames(14),flush=True)
        shot("road")
        release()
        tap(732,106)
        shot("first")
        hold(689,351)
        shot("rear")
        release()
        tap(882,351)
        hold(649,477)
        frames(10)
        release()
        tap(831,238)
        shot("parked")
    else:
        tap(701, 47)
        shot("phone")
        tap(320, 198)
        shot("bank")
        tap(320, 262)
        shot("loan")
        tap(812, 475)
        page.wait_for_timeout(4200)
        frames(32)
        shot("door")
        tap(812, 475)
        shot("inspection")
        tap(320, 198)
        shot("purchase")
        tap(812, 475)
        shot("shop")
    browser.close()

if errors:
    raise RuntimeError("\n".join(errors))
print("Review the rendered captures to verify each interaction.")
