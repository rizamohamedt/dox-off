from pathlib import Path
import subprocess

root = Path(__file__).resolve().parent.parent
base = (root / 'Packaging' / 'demo' / 'mail.html').read_text()
base = base.replace('hello@parcel.example', '{email}')
base = base.replace('Your package has arrived at <span class="bar w1"></span><br>Unit <span class="bar w2"></span> is ready for pickup.<br>Tracking number: <span class="bar w3"></span>',
'''Your package has arrived at {address}<br>
Unit {unit} is ready for pickup.<br>
Call us at {phone}<br>
Amount due: {money}''')
base = base.replace('.bar{', '.secret{background:#131719;color:transparent;border-radius:2px;padding:0 3px}.bar{')
chrome = '/Applications/Google Chrome.app/Contents/MacOS/Google Chrome'
for mask in range(16):
    html = base
    values = {
        'email': 'hello@parcel.example',
        'phone': '(555) 010-0199',
        'address': '123 Example Street',
        'unit': '42',
        'money': '$42.99',
    }
    for bit, (key, value) in enumerate(values.items()):
        if key == 'unit':
            bit = 2
        elif key == 'money':
            bit = 3
        shown = f'<span class="secret">{value}</span>' if mask & (1 << bit) else value
        html = html.replace('{' + key + '}', shown)
    page = root / 'Packaging' / 'demo' / f'mail-{mask}.html'
    page.write_text(html)
    out = root / 'ScreenVeil' / 'Assets' / f'demo-{mask}.png'
    subprocess.run([chrome, '--headless', '--disable-gpu', '--hide-scrollbars', '--no-first-run',
                    '--force-device-scale-factor=2', '--window-size=900,580',
                    f'--screenshot={out}', page.as_uri()], stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL, check=True)
    page.unlink()
