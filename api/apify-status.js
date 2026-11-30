// Read-only Apify connectivity diagnostic. Never starts a paid actor run.
module.exports = async function handler(req,res) {
  res.setHeader('Cache-Control','no-store');
  if(req.method !== 'GET') return res.status(405).json({error:'Method not allowed'});
  const token=process.env.APIFY_TOKEN;
  if(!token) return res.status(503).json({configured:false,connected:false});
  try {
    const response=await fetch('https://api.apify.com/v2/users/me',{headers:{Authorization:'Bearer '+token},signal:AbortSignal.timeout(8000)});
    return res.status(response.ok?200:502).json({configured:true,connected:response.ok});
  } catch {
    return res.status(502).json({configured:true,connected:false});
  }
};
