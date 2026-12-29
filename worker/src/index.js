const cors = (origin, env) => ({
  "Access-Control-Allow-Origin": env.ALLOWED_ORIGIN || "*",
  "Access-Control-Allow-Methods": "GET, POST, PATCH, OPTIONS",
  "Access-Control-Allow-Headers": "Content-Type, Authorization",
  "Access-Control-Max-Age": "86400",
  "Vary": "Origin"
});
const json = (data, status=200, headers={}) => new Response(JSON.stringify(data), {status, headers:{"Content-Type":"application/json; charset=utf-8",...headers}});
const clean = v => typeof v === "string" ? v.trim() : "";
export default {
 async fetch(request, env) {
  const headers=cors(request.headers.get("Origin"),env);
  if(request.method==="OPTIONS") return new Response(null,{status:204,headers});
  const url=new URL(request.url);
  try {
   if(url.pathname==="/api/requests" && request.method==="POST") {
    const body=await request.json();
    const contact=clean(body.contact), type=clean(body.type), subject=clean(body.subject), message=clean(body.message);
    if(contact.length<2||contact.length>120) return json({error:"Indique un e-mail ou pseudo valide."},400,headers);
    if(!["suggestion","bug","report"].includes(type)) return json({error:"Type de demande invalide."},400,headers);
    if(subject.length<3||subject.length>140||message.length<10||message.length>5000) return json({error:"Objet ou description invalide."},400,headers);
    const result=await env.DB.prepare("INSERT INTO requests (contact,type,subject,message) VALUES (?,?,?,?)").bind(contact,type,subject,message).run();
    return json({ok:true,id:result.meta.last_row_id},201,headers);
   }
   if(url.pathname==="/api/requests" && request.method==="GET") {
    if(!authorized(request,env)) return json({error:"Non autorisé."},401,headers);
    const {results}=await env.DB.prepare("SELECT * FROM requests ORDER BY created_at DESC LIMIT 300").all();
    return json(results,200,headers);
   }
   const match=url.pathname.match(/^\/api\/requests\/(\d+)$/);
   if(match && request.method==="PATCH") {
    if(!authorized(request,env)) return json({error:"Non autorisé."},401,headers);
    const body=await request.json(), status=clean(body.status), reply=clean(body.reply), id=Number(match[1]);
    if(!["new","in_progress","answered","closed"].includes(status)||reply.length>5000) return json({error:"Statut ou réponse invalide."},400,headers);
    const finalStatus=reply ? (status==="new"?"answered":status) : status;
    const result=await env.DB.prepare("UPDATE requests SET status=?,reply=?,updated_at=strftime('%Y-%m-%dT%H:%M:%fZ','now') WHERE id=?").bind(finalStatus,reply,id).run();
    if(!result.meta.changes) return json({error:"Demande introuvable."},404,headers);
    return json({ok:true},200,headers);
   }
   return json({error:"Route introuvable."},404,headers);
  } catch(e) { return json({error:"Erreur serveur."},500,headers); }
 }
};
function authorized(request,env) {
 const expected=env.ADMIN_TOKEN;
 const actual=(request.headers.get("Authorization")||"").replace(/^Bearer\s+/i,"");
 return !!expected && actual.length===expected.length && actual===expected;
}