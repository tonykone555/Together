// Admin-only bounded test; public catalogue reads never start paid runs.
const crypto=require('node:crypto');
const {markets,input}=require('../lib/homes-providers');
function auth(req){const key=process.env.HOMES_ADMIN_KEY;const supplied=req.headers.authorization||'';if(!key)return false;const a=Buffer.from('Bearer '+key),b=Buffer.from(supplied);return a.length===b.length&&crypto.timingSafeEqual(a,b)}
module.exports=async(req,res)=>{
res.setHeader('Cache-Control','no-store');
if(req.method!=='POST')return res.status(405).json({error:'POST required'});
if(!auth(req))return res.status(403).json({error:'Admin authorization required'});
const token=process.env.APIFY_TOKEN;if(!token)return res.status(503).json({error:'Apify not configured'});
const {country,city}=req.body||{};let payload;try{payload=input(country,city)}catch{return res.status(400).json({error:'Invalid market or city'})}
if(country==='fr'){payload.max_results=20;payload.property_types=['apartment'];}
try{const r=await fetch('https://api.apify.com/v2/acts/'+markets[country].actor+'/runs?timeout=180&maxItems=20&maxTotalChargeUsd=1',{method:'POST',headers:{Authorization:'Bearer '+token,'Content-Type':'application/json'},body:JSON.stringify(payload),signal:AbortSignal.timeout(12000)});if(!r.ok)return res.status(502).json({error:'Apify rejected run',status:r.status});const {data}=await r.json();return res.status(202).json({runId:data.id,status:data.status});}catch{return res.status(502).json({error:'Apify request failed; check console before retrying'})}
};