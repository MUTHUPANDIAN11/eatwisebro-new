import fs from 'fs';
import path from 'path';
import { fileURLToPath } from 'url';
import { createRequire } from 'module';

const require = createRequire(import.meta.url);
const pdfParse = require('pdf-parse');  // ✅ CJS package loaded safely in ESM

const __dirname = path.dirname(fileURLToPath(import.meta.url));
const PDF_DIR = path.join(__dirname, '../../pdfs');

const _cache = {};

async function loadPDF(filename) {
  if (_cache[filename]) return _cache[filename];
  const filePath = path.join(PDF_DIR, filename);
  if (!fs.existsSync(filePath)) {
    console.warn(`[RAG] PDF not found: ${filename}`);
    return '';
  }
  const buffer = fs.readFileSync(filePath);
  const data = await pdfParse(buffer);
  _cache[filename] = data.text;
  console.log(`[RAG] Loaded: ${filename} (${data.text.length} chars)`);
  return data.text;
}

export async function getFoodCompatibilityContext() {
  return loadPDF('food_compatibility.pdf');
}

export async function getDidYouKnowContext() {
  return loadPDF('did_you_know.pdf');
}