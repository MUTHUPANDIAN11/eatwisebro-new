import re
from pathlib import Path

path = Path('groq_docs.html')
if not path.exists():
    raise SystemExit('groq_docs.html not found')

text = path.read_text(encoding='utf-8')
urls = re.findall(r'https://api\.groq\.com[^"\'\s]+', text)
print('len', len(text))
print('unique endpoints', len(set(urls)))
print('sample:', list(set(urls))[:20])
