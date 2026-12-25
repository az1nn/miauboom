import {createRoot} from 'react-dom/client'
import {useState} from 'react'
declare const GAME:string
function parse(xml:string){
 if(/<!DOCTYPE/i.test(xml))throw Error()
 const doc=new DOMParser().parseFromString(xml,'application/xml')
 if(doc.documentElement.tagName!=='roblox'||!doc.querySelector('roblox > Item')||doc.querySelector('parsererror'))throw Error()
 return [...doc.querySelectorAll('Item')].filter(x=>['ModuleScript','Script','LocalScript'].includes(x.getAttribute('class')||'')).map(x=>({name:x.querySelector(':scope > Properties > [name="Name"]')?.textContent,kind:x.getAttribute('class'),code:x.querySelector(':scope > Properties > [name="Source"]')?.textContent||''}))
}
function read(key:string){try{return localStorage.getItem(key)||''}catch{return ''}}
function App(){
 const [game,setGame]=useState({name:'MiauBoom.rbxlx',xml:GAME,scripts:parse(GAME)}),[err,error]=useState(''),[repo,R]=useState(read('repo')||'az1nn/miauboom'),[id,I]=useState(read('place'))
 const valid=/^[\w-]+\/[\w.-]+$/.test(repo)&&!repo.endsWith('/..')&&!repo.endsWith('/.')
 function save(k:string,v:string){try{localStorage.setItem(k,v)}catch{}}
 return <main><header><strong>🐾　MiauBoom</strong><small>PLAYGROUND</small></header>
 <section><div className="cat">🐈</div><small>ROBLOX　/　DEV</small><h1>Projeto local</h1><div>{game.name}</div><b>{game.scripts.length} scripts　·　{(new Blob([game.xml]).size/1024).toFixed(1)} KB</b>
 <nav><label className="btn">Abrir .rbxlx<input type="file" accept=".rbxlx" onChange={async e=>{const f=e.target.files?.[0];if(!f)return;e.target.value='';try{if(f.size>5*1024*1024||!f.name.endsWith('.rbxlx'))throw Error();const xml=await f.text();setGame({name:f.name,xml,scripts:parse(xml)});error('')}catch{error('Use um .rbxlx válido de até 5 MB. O projeto anterior foi mantido.')}}}/></label><a download={game.name} href={'data:application/xml;charset=utf-8,'+encodeURIComponent(game.xml)}>Baixar arquivo ↓</a></nav></section>
 {err&&<p role="alert">{err}</p>}
 <article><h2>Scripts Luau</h2>{game.scripts.map((x,i)=><details key={game.name+i}><summary>{x.name}<span>{x.kind}</span></summary><pre>{x.code||'Sem código disponível'}</pre></details>)}</article>
 <article><h2>Publicação de teste</h2><p>O GitHub compila o código da branch principal. Abrir um arquivo aqui serve apenas para inspeção local.</p>
 <label>Repositório GitHub<input placeholder="usuário/repositório" value={repo} onChange={e=>{R(e.target.value.trim());save('repo',e.target.value.trim())}}/></label>
 <a className="btn" href={valid?'https://github.com/'+repo+'/actions/workflows/check.yml':undefined}>Abrir GitHub Actions ↗</a>
 <p>Em Run workflow, mantenha SOMENTE-BUILD para testar ou digite PUBLICAR para atualizar o ambiente DEV.</p>
 <label>Place ID para jogar<input inputMode="numeric" value={id} placeholder="ID do lugar no Roblox" onChange={e=>{I(e.target.value.trim());save('place',e.target.value.trim())}}/></label>
 <a className="btn" href={/^[1-9]\d*$/.test(id)?'https://www.roblox.com/games/'+id:undefined}>Abrir jogo no Roblox ↗</a><p>O destino do deploy é definido no GitHub. Este ID só altera o link para jogar.</p></article></main>
}
createRoot(document.getElementById('root')!).render(<App/>)
