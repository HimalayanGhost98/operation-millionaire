"""Capture a temporary Godot web build at repeatable Oceanfront camera positions.

Run after Godot 4.4.1 import. Requires Playwright plus Chromium on PATH.
The camera fixture and starting fishing gear are injected only into a disposable
copy of the project. Review the results visually, especially the framing and water.
"""
import argparse
import functools
import http.server
from pathlib import Path
import shutil
import subprocess
import tempfile
import threading
from playwright.sync_api import sync_playwright


CAMERAS = r"""
var last_scene12:=-1
func _physics_process(_delta):
	JavaScriptBridge.eval("window.statusFish=%d;window.tension=%f"%[shore.stage,shore.tension])
	var scene12=int(JavaScriptBridge.eval("window.qaScene || 0"))
	if scene12!=last_scene12:
		last_scene12=scene12
		var shots=[
			[Vector3(21.2,2.5,24),Vector3(27,3.25,24)],
			[Vector3(16,12,46),Vector3(37,1,24)],
			[Vector3(54,4.05,24),Vector3(69,3.7,24)],
			[Vector3(48,4,7),Vector3(51,0,-4)],
			[Vector3(22,2.2,37),Vector3(22,.94,21)],
			[Vector3(64,5.4,24),Vector3(64,0,19)],
			[Vector3(43,2.2,38),Vector3(56,2,23)],
		]
		clock=45
		if scene12<shots.size():
			var eye: Vector3=shots[scene12][0]
			player.position=Vector3(eye.x,0,eye.z)
			_process(.05)
			set_process(false)
			camera.position=eye
			camera.look_at(shots[scene12][1])
			player.hide()
			hud.get_parent().get_parent().hide()
		else:
			hud.get_parent().get_parent().show()
			player.show()
			player.position=Vector3(56,2.32,24)
			life.state.bait=10
			life.state.rod=1
			life.state.pass_day=day
			yaw=0
			set_process(true)
			if scene12==8:
				player.position=Vector3(50,pier.level(50),24)
			if scene12==9:
				player.position=life.doors[9]
			if scene12==10:
				player.position=life.doors[10]
			if scene12==11:
				player.position=Vector3(50.,pier.level(50.),24.7)
				first_person=true
				head_pitch=-1.1
				head_yaw=PI
				yaw=PI
"""

def record(browser, url, output):
    errors = []
    page = browser.new_page(viewport={"width": 844, "height": 390}, has_touch=True, is_mobile=True)
    page.on("pageerror", lambda exc: errors.append(str(exc)))
    page.on("console", lambda msg: errors.append(msg.text) if msg.type == "error" else None)
    # Observe the final Web Audio mix without changing the route to the speakers.
    page.add_init_script("""
        window.qaPeak = 0;
        const connect = AudioNode.prototype.connect;
        AudioNode.prototype.connect = function(target, ...args) {
            if (target === this.context.destination) {
                const analyser = this.context.createAnalyser();
                connect.call(this, analyser);
                const data = new Float32Array(analyser.fftSize);
                setInterval(() => {
                    analyser.getFloatTimeDomainData(data);
                    for (let sample of data)
                        window.qaPeak = Math.max(window.qaPeak, Math.abs(sample));
                }, 100);
            }
            return connect.call(this, target, ...args);
        };
    """)
    page.goto(url, wait_until="domcontentloaded")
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
        page.screenshot(path=output / (label + ".png"), timeout=60000)
        print(label, flush=True)

    def tap(x, y):
        # Account for the centered 960 by 540 gameplay area in landscape.
        page.touchscreen.tap(round(75.33 + x*390/540), round(y*390/540))
        frames(3)

    for i,key in enumerate(["entry","structure","deck","ocean","walk","water","beach","player"]):
        page.evaluate(f"window.qaScene={i}")
        shot(key)
    tap(814,477)
    shot("casting")
    print("rate",frames(12))
    shot("float")
    page.wait_for_function("window.statusFish===2",timeout=60000)
    tap(814,477)
    for n in range(3):
        page.wait_for_function("window.statusFish===3 && window.tension<0.45", timeout=15000)
        tap(814,477)
        assert page.evaluate("window.statusFish") == (4 if n==2 else 3)
    frames(4)
    shot("landed")
    assert page.evaluate("window.statusFish") == 4
    tap(814,477)
    shot("choice")
    tap(320,198)
    page.evaluate("window.qaScene=8")
    frames(5)
    tap(814,477)
    shot("finn")
    tap(846,65)
    for i,key in [(9,"tackle"),(10,"grill")]:
        page.evaluate(f"window.qaScene={i}")
        frames(4)
        tap(814,477)
        shot(key)
        tap(833,405)
    page.evaluate("window.qaScene=11")
    shot("down")

    peak = page.evaluate("window.qaPeak")
    print("Web Audio peak", peak)
    assert peak > 0.0001, "Silent web audio after touch"
    if errors:
        raise RuntimeError(str(errors)[:1800])


def run():
    args = argparse.ArgumentParser()
    args.add_argument("output", type=Path)
    output = args.parse_args().output.resolve()
    output.mkdir(parents=True, exist_ok=True)
    with tempfile.TemporaryDirectory() as scratch:
        app = Path(scratch) / "project"
        site = Path(scratch) / "web"
        site.mkdir()
        shutil.copytree(Path(__file__).resolve().parents[1], app,
                        ignore=shutil.ignore_patterns(".git", "build", "docs", "__pycache__"))
        with (app / "main.gd").open("a") as source:
            source.write(CAMERAS)
        subprocess.run(["godot", "--headless", "--export-release", "Web", str(site / "index.html")],
                       cwd=app, check=True)
        handler = functools.partial(http.server.SimpleHTTPRequestHandler, directory=str(site))
        with http.server.ThreadingHTTPServer(("127.0.0.1", 0), handler) as server:
            threading.Thread(target=server.serve_forever, daemon=True).start()
            try:
                with sync_playwright() as pw:
                    browser = pw.chromium.launch(executable_path=shutil.which("chromium"),
                        args=["--enable-unsafe-swiftshader", "--use-angle=swiftshader"])
                    record(browser, f"http://127.0.0.1:{server.server_port}/index.html", output)
                    browser.close()
            finally:
                server.shutdown()


if __name__ == "__main__":
    run()
