import http from 'node:http';
import { readFile } from 'node:fs/promises';
import pg from 'pg';
if (!process.env.DATABASE_URL) throw new Error('Set a disposable local PostgreSQL DATABASE_URL');
const pool = new pg.Pool({connectionString:process.env.DATABASE_URL,connectionTimeoutMillis:3000});
const page = await readFile(new URL('./index.html',import.meta.url));
const server=http.createServer(async(req,res)=>{
 res.setHeader('Cache-Control','no-store');
 res.setHeader('X-Content-Type-Options','nosniff');
 res.setHeader('Content-Security-Policy',"default-src 'self'; script-src 'self'; style-src 'self'; frame-ancestors 'none'");
 if(req.method!=='GET'){res.writeHead(405);return res.end();}
 try {
 if(req.url==='/'){res.writeHead(200,{'Content-Type':'text/html; charset=utf-8'});return res.end(page);}
 if(req.url==='/app.js'||req.url==='/style.css'){const f=req.url.slice(1);res.writeHead(200,{'Content-Type':f.endsWith('.js')?'text/javascript':'text/css'});return res.end(await readFile(new URL(f,import.meta.url)));}
 if(req.url==='/api/evidence'){const {rows}=await pool.query('select title,status from flowpay_lab.evidence order by id');res.writeHead(200,{'Content-Type':'application/json'});return res.end(JSON.stringify(rows));}
 res.writeHead(404);res.end();
 }catch{res.writeHead(503,{'Content-Type':'application/json'});res.end(JSON.stringify({error:'Development database unavailable'}));}
});
server.listen(4178,'127.0.0.1');
