from pathlib import Path
print('hello from myapp v' + Path(__file__).with_name('VERSION').read_text().strip())
