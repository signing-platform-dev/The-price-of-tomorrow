// Generate standalone, completely offline HTML preview from the same tested sources.
import fs from 'node:fs';
import path from 'node:path';
import {fileURLToPath} from 'node:url';
const ROOT=path.resolve(path.dirname(fileURLToPath(import.meta.url)),'..');
const read=p=>fs.readFileSync(path.join(ROOT,p),'utf8');
const data=Object.fromEntries(['world','actions','events','simulation','harbor','lifetime','character_arcs','street','power','city'].map(k=>[k,JSON.parse(read(`data/${k}.json`))]));
const serialized=JSON.stringify(data).replace(/</g,'\\u003c').replace(/\u2028/g,'\\u2028');
const html=`<!doctype html><html lang="en"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1,viewport-fit=cover"><meta name="theme-color" content="#101514"><title>The Price of Tomorrow · A City That Breathes 0.5D</title><style>${read('web/styles.css')}</style></head><body><div id="app"><div class="loading">Opening Mavira…</div></div><script>window.PTOT_EMBEDDED=${serialized};</script><script>${read('web/engine.js')}</script><script>${read('web/city_art.js')}</script><script>${read('web/app.js')}</script></body></html>`;
fs.writeFileSync(path.join(ROOT,'Playable_Preview.html'),html,'utf8');
console.log('Built offline preview:',Buffer.byteLength(html),'bytes');
