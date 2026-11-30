// Read results from an explicitly selected Apify run. Admin only.
const crypto=require('node:crypto');
module.exports=async(req,res)=>{
res.setHeader('Cache-Control','no-store');const key=process.env.HOMES_ADMIN_KEY;const a=Buffer.from('Bearer '+(key||'')),b=Buffer.from(req.headers.authorization||'');if(!key||a.length!==b.length||!crypto.timingSafeEqual(a,b))return res.status(403).json({error:'Admin authorization required'});
if(req.method!=='GET')return res.status(405).end();
const id=req.query.runId;if(typeof id!=='string'||!/^[A-Za-z0-9]{10,40}$/.test(id))return res.status(400).json({error:'Invalid run ID'});
const headers={Authorization:'Bearer '+process.env.APIFY_TOKEN};
try{const r=await fetch('https://api.apify.com/v2/actor-runs/'+id,{headers,signal:AbortSignal.timeout(8000)});if(!r.ok)return res.status(502).json({error:'Run unavailable'});const {data}=await r.json();if(data.status!=='SUCCEEDED')return res.json({status:data.status});const d=await fetch('https://api.apify.com/v2/datasets/'+encodeURIComponent(data.defaultDatasetId)+'/items?limit=20&clean=true',{headers,signal:AbortSignal.timeout(8000)});if(!d.ok)return res.status(502).json({error:'Dataset unavailable'});const rows=await d.json();return res.json({status:data.status,count:rows.length,items:rows});}catch{return res.status(502).json({error:'Apify unavailable'})}
};