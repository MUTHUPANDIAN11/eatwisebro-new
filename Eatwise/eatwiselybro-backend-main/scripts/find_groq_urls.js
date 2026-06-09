import { readFileSync, existsSync } from 'fs';
import { resolve } from 'path';

const file = resolve('groq_docs.html');
if (!existsSync(file)) {
  console.error('groq_docs.html not found');
  process.exit(1);
}

const text = readFileSync(file, 'utf8');
const urls = [...new Set(text.match(/https?:\/\/api\.groq\.com[^\s"'<>]*/g) || [])];
console.log('found', urls.length, 'urls');
urls.sort().slice(0, 50).forEach((u) => console.log(u));
