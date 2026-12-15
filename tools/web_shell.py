"""Style the standard single-threaded Godot loader without changing save paths."""
from pathlib import Path
import sys

page = Path(sys.argv[1])
html = page.read_text()
assert '<div id="status">' in html and 'id="status-progress"' in html
style = """
<meta name="theme-color" content="#0b1928">
<style>
body {background:#06131e}
#status {background:radial-gradient(ellipse at 26% 130%,#156e70,transparent 62%),
linear-gradient(152deg,#132e44,#07131f 72%);font-family:system-ui,sans-serif;
color:white; overflow:hidden; text-align:center;padding:env(safe-area-inset-top) env(safe-area-inset-right) env(safe-area-inset-bottom) env(safe-area-inset-left)}
#status-splash {display:none}
#status:before {content:"OPERATION";font-size:clamp(12px,3vh,20px);font-weight:700;letter-spacing:.55em;color:#64f1c0}
#status:after {content:"MILLIONAIRE";font-weight:900;letter-spacing:-.05em;font-size:min(11vw,16vh);line-height:1.15}
#status-progress {bottom:20%;width:min(62vw,410px);height:5px;accent-color:#64f1c0;border:0;border-radius:4px}
#status-progress::-webkit-progress-bar {background:#283e51}
#status-progress::-webkit-progress-value {background:#64f1c0}
#coast {position:absolute;bottom:10%;color:#d4eaf2;letter-spacing:.15em;font-size:clamp(10px,2.5vh,14px)}
#landscape {display:none}
@media (orientation:portrait) {
#landscape {display:block;position:fixed;bottom:12%;left:0;width:100%;font:600 14px system-ui;color:#64f1c0;text-align:center;pointer-events:none}
}
</style>
"""
html = html.replace('</head>', style + '</head>')
html = html.replace('<div id="status">','<div id="landscape">Rotate your phone for landscape play</div><div id="status"><div id="coast">VIRGINIA BEACH &nbsp; / &nbsp; V11.2.0</div>')
html = html.replace('<title>Operation Millionaire V4.4</title>', '<title>Operation Millionaire · V11.2.0</title>')
page.write_text(html)
