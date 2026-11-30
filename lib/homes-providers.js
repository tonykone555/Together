// Provider configuration for bounded, manually initiated catalogue tests.
// No public paid-run endpoint is exposed.
const markets={es:{actor:'automly~idealista-scraper',city:'Málaga'},pt:{actor:'automly~idealista-scraper',city:'Lisboa'},it:{actor:'automly~idealista-scraper',city:'Milano'},fr:{actor:'scrapifier~leboncoin-immobilier-scraper',city:'Paris'}};
function input(country,city){
 if(!Object.hasOwn(markets,country))throw Error('Unsupported market');
 if(typeof city!=='string'||!city.trim()||city.length>100)throw Error('Invalid city');
 return country==='fr'?{category:'10',locations:[city.trim()],radius_m:0,price_max:3000}:{country,locations:[city.trim()],operation:'rent',propertyType:'homes',maxItems:20,includeDetails:true};
}
module.exports={markets,input};
