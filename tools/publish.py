import os, json, time, re, sys, urllib.request, pathlib, secrets
API='https://apis.roblox.com/assets/v1/'
def send(path,body=None,headers=None):
    req=urllib.request.Request(API+path,data=body,headers={**headers,'x-api-key':os.environ['ROBLOX_API_KEY']} if headers else {'x-api-key':os.environ['ROBLOX_API_KEY']},method='PATCH' if body else 'GET')
    with urllib.request.urlopen(req,timeout=45) as r: return json.load(r)

def deploy(data,place,request=send,wait=time.sleep):
    if not re.fullmatch('[1-9][0-9]*',place) or not 0<len(data)<=104857600: raise ValueError('Place ID ou tamanho inválido')
    b=secrets.token_hex(24)
    meta=json.dumps(dict(assetId=int(place),assetType='Place',published=True))
    body=(f'--{b}\r\nContent-Disposition: form-data; name="request"\r\n\r\n{meta}\r\n--{b}\r\nContent-Disposition: form-data; name="fileContent"; filename="MiauBoom.rbxlx"\r\nContent-Type: application/xml\r\n\r\n'.encode()+data+f'\r\n--{b}--\r\n'.encode())
    op=request('assets/'+place,body,{'Content-Type':'multipart/form-data; boundary='+b})['path']
    if not re.fullmatch(r'operations/[A-Za-z0-9_-]+',op): raise ValueError('Operação inválida')
    print(op,flush=True)
    for _ in range(60):
        wait(3)
        result=request(op)
        if 'error' in result: raise RuntimeError(result['error'])
        if result.get('done'):
            r=result['response']
            if r.get('isPublished') is not True or r.get('path')!='assets/'+place or not r.get('revisionId'): raise RuntimeError('Revisão não confirmada')
            print('Revisão publicada',r['revisionId'])
            return r['revisionId']
    raise TimeoutError('Confira a operação no Creator Dashboard antes de repetir')
if __name__=='__main__': deploy(pathlib.Path('MiauBoom.rbxlx').read_bytes(),os.environ['ROBLOX_PLACE_ID'])
