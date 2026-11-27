const http=require('node:http'), fs=require('node:fs'), path=require('node:path');
const {DatabaseSync}=require('node:sqlite');
const db=new DatabaseSync(path.join(__dirname,'e9.sqlite')); db.exec('PRAGMA foreign_keys=ON'); db.exec(fs.readFileSync(path.join(__dirname,'sqlite.sql'),'utf8'));
const original=fs.readFileSync(path.join(__dirname,'index novo.html'),'utf8');
const json=(res,data,status=200)=>{res.writeHead(status,{'Content-Type':'application/json; charset=utf-8','Cache-Control':'no-store'});res.end(JSON.stringify(data));};
const catalog=()=>db.prepare("SELECT * FROM imoveis WHERE status IN ('disponivel','a_confirmar') ORDER BY id").all();
const server=http.createServer(async(req,res)=>{try{
 const url=new URL(req.url,'http://localhost');
 if(req.method==='GET'&&url.pathname==='/api/imoveis')return json(res,catalog());
 if(req.method==='GET'&&url.pathname==='/api/faq')return json(res,db.prepare('SELECT pergunta,resposta FROM faq WHERE ativa=1').all());
 if(req.method==='GET'&&url.pathname==='/api/corretor')return json(res,db.prepare('SELECT * FROM corretor LIMIT 1').get());
 if(req.method==='POST'&&url.pathname==='/api/leads'){
 let raw=''; for await(const chunk of req){raw+=chunk;if(raw.length>16000)return json(res,{erro:'Dados muito grandes'},413);}
 let d;try{d=JSON.parse(raw)}catch{return json(res,{erro:'JSON inválido'},400)}
 if(!d||d.consentimento!==true||typeof d.nome!=='string'||!d.nome.trim()||d.nome.length>150||typeof d.telefone!=='string'||d.telefone.length>25||d.telefone.replace(/\D/g,'').length<10||d.telefone.replace(/\D/g,'').length>13||!['Apartamento','Casa','Cobertura','Ainda não sei'].includes(d.tipo)||!['Até R$ 5 milhões','R$ 5 a R$ 10 milhões','R$ 10 a R$ 15 milhões','Acima de R$ 15 milhões'].includes(d.orcamento))return json(res,{erro:'Dados inválidos ou consentimento ausente'},400);
 const r=db.prepare('INSERT INTO leads(nome,telefone,tipo_imovel,orcamento_faixa,origem,consentimento_lgpd) VALUES (?,?,?,?,?,1)').run(d.nome.trim(),d.telefone,d.tipo,d.orcamento,'Site');return json(res,{id:Number(r.lastInsertRowid)},201);
 }
 if(req.method==='GET'&&['/','/index.html','/index novo.html'].includes(decodeURIComponent(url.pathname))){
 const rows=catalog();const c=db.prepare('SELECT * FROM corretor LIMIT 1').get();
 const payload=JSON.stringify({rows,c}).replace(/</g,'\\u003c');
 const bridge=`<script>\n{const data=${payload};const old=SITE.imoveis;SITE.imoveis=data.rows.map(r=>{const i=old.find(x=>x.titulo===r.titulo)||{};return {...i,id:r.id,titulo:r.titulo,tipo:r.tipo==='casa'?'Casa':'Apartamento',bairro:r.bairro||r.cidade,cidade:r.cidade,preco:r.preco,preco_confirmado:!!r.preco_confirmado,area:r.area_m2,quartos:r.quartos,vagas:r.vagas,selo:r.selo||i.selo||'',fotos:i.fotos||[],descricao:r.descricao||i.descricao||'',caracteristicas:r.caracteristicas?r.caracteristicas.split('; '):[]}});const c=data.c;if(c){SITE.consultor.nome=c.nome_comercial;SITE.consultor.creci='CRECI '+c.creci;SITE.consultor.whatsapp='55'+c.whatsapp.replace(/\\D/g,'');SITE.consultor.instagram=c.instagram.replace(/^@/,'');SITE.numeros.anos=c.tempo_atuacao;}}\n</script>`;
 let page=original.replace('</script>', '</script>'+bridge); // first script contains SITE (verified below)
 page=page.replace('const brl=n=>n.toLocaleString','const brl=n=>n==null?"Sob consulta":n.toLocaleString').replaceAll('${esc(C.cidade)}</div><div class="sp">','${esc(i.cidade)}</div><div class="sp">').replace('${esc(C.cidade)} · ${spec2(i)}','${esc(i.cidade)} · ${spec2(i)}').replaceAll('${brl(i.preco)}','${brl(i.preco)}${i.preco_confirmado||i.preco==null?"":" (a confirmar)"}');
 page=page.replace('window.open(wa(m),"_blank","noopener")','const consentimento=confirm("Autoriza a E9 Imóveis a armazenar seu nome, telefone e preferências para este atendimento? Se não autorizar, você ainda poderá conversar pelo WhatsApp.");\n  window.open(wa(m),"_blank","noopener");\n  if(consentimento)fetch("/api/leads",{method:"POST",headers:{"Content-Type":"application/json"},body:JSON.stringify({nome:f.get("n"),telefone:f.get("t"),tipo:f.get("ti"),orcamento:f.get("o"),consentimento:true})}).then(r=>{if(!r.ok)throw Error();}).catch(()=>alert("Não foi possível salvar seu contato. Você pode continuar pelo WhatsApp."))').replace('Seus dados não são armazenados neste site.','Seus dados só serão armazenados com sua autorização.');
 res.writeHead(200,{'Content-Type':'text/html; charset=utf-8','Cache-Control':'no-store'});return res.end(page);
 }return json(res,{erro:'Não encontrado'},404);
 }catch(e){console.error(e.message);if(!res.headersSent)json(res,{erro:'Erro interno'},500);}});
server.listen(Number(process.env.PORT||3000),'127.0.0.1',()=>console.log('E9 Imóveis: http://localhost:'+server.address().port));
