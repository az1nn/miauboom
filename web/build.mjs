import {buildSync} from 'esbuild'
import fs from 'node:fs'
const code=buildSync({entryPoints:['app.tsx'],bundle:true,minify:true,write:false,jsx:'automatic',define:{GAME:JSON.stringify(fs.readFileSync('../MiauBoom.rbxlx','utf8'))}}).outputFiles[0].text
fs.writeFileSync('../Playground.html','<!doctype html><html lang="pt-BR"><meta charset="UTF-8"><meta name="viewport" content="width=device-width,initial-scale=1"><title>MiauBoom • Playground</title><style>'+fs.readFileSync('style.css','utf8')+'</style><div id="root"></div><script>'+code.replace(/<\\\/script/gi,'<\\/script')+'</script></html>')
