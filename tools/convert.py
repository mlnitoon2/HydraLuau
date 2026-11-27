"""Convert a local Hydra asset tree to Rojo-compatible data modules.
Only metadata is emitted by default; asset IDs must be supplied by the developer.
"""
import argparse, json, re, subprocess
from pathlib import Path
import xml.etree.ElementTree as ET

def lua(v):
    if isinstance(v,dict):
        return "{"+",".join("["+lua(k)+"]="+lua(x) for k,x in v.items())+"}"
    if isinstance(v,list): return "{"+",".join(map(lua,v))+"}"
    if isinstance(v,str):
        return '"'+v.replace('\\','\\\\').replace('"','\\"').replace('\r','\\r').replace('\n','\\n').replace('\t','\\t')+'"'
    if v is None: return "nil"
    if isinstance(v,bool): return str(v).lower()
    return str(v)

def node(e):
    result={"tag":e.tag,"attrs":dict(e.attrib),"children":[node(c) for c in e]}
    if e.text and e.text.strip(): result["text"]=e.text.strip()
    props={}
    for event in e.findall("event"):
        if event.get("name")!="onInit": continue
        for m in re.finditer(r'component(?::GetVar)?\(\s*"([^"]+)"\s*\)\s*:\s*Set(?:String|Float|Int)?\(\s*("(?:[^"\\]|\\.)*"|-?\d+(?:\.\d+)?)\s*\)',event.text or ""):
            k,v=m.groups()
            props[k]=json.loads(v) if v.startswith('"') else float(v) if "." in v else int(v)
    if props: result["props"]=props
    return result

def main():
    p=argparse.ArgumentParser()
    p.add_argument("assets",type=Path)
    p.add_argument("output",type=Path)
    p.add_argument("--exporter",type=Path)
    p.add_argument("--fps",type=int,default=24)
    p.add_argument("--image-output",type=Path,help="Optional local PNG staging directory; requires Pillow")
    a=p.parse_args()
    root=a.assets.resolve()
    a.output.mkdir(parents=True,exist_ok=True)
    data={"atlases":{},"menus":{},"templates":{},"images":{},"animations":{}}
    manifest=set()
    errors=[]
    def rel(path): return path.relative_to(root).as_posix()
    try:
        from PIL import Image
    except ImportError:
        Image=None
    if a.image_output and Image is None: p.error("Install Pillow for image staging")
    for path in sorted(root.rglob("*.xml")):
        try:
            e=ET.parse(path).getroot()
            key=rel(path)
            if e.tag=="TextureAtlas" and not path.stem.endswith("@2x"):
                image=e.attrib["imagePath"]
                cells={}
                for c in e.findall("sprite"):
                    q=c.attrib
                    x,y,w,h=[int(q[k]) for k in ("x","y","w","h")]
                    cell={"x":x,"y":y,"w":w,"h":h,"ox":int(q.get("oX",0)),"oy":int(q.get("oY",0)),"ow":int(q.get("oW",w)),"oh":int(q.get("oH",h))}
                    if q.get("r")=="y":
                        if not a.image_output:
                            errors.append(key+":"+q["n"]+" rotated; rerun with --image-output")
                            continue
                        source=root/image
                        with Image.open(source) as im:
                            sprite=im.crop((x,y,x+w,y+h)).transpose(Image.Transpose.ROTATE_90)
                            name="rotated/"+path.stem+"/"+q["n"]+".png"
                            out=a.image_output/name;out.parent.mkdir(parents=True,exist_ok=True);sprite.save(out)
                            cell.update(image=name,x=0,y=0,w=sprite.width,h=sprite.height)
                            manifest.add(name)
                    cells[q["n"]]=cell
                data["atlases"][key]={"image":image,"cells":cells}
                manifest.add(image)
                data["images"][image]={"w":int(e.get("width",0)),"h":int(e.get("height",0))}
            elif e.tag=="menu": data["menus"][key]=node(e)
            elif e.tag=="template": data["templates"][path.stem]=node(e)
        except Exception as exc: errors.append(str(path)+": "+str(exc))
    for path in sorted(root.rglob("*")):
        if path.suffix.lower() in (".png",".jpg",".jpeg",".wav",".mp3",".ogg"):
            key=rel(path)
            if "@2x" in key: continue
            manifest.add(key)
            if Image and path.suffix.lower() in (".png",".jpg",".jpeg"):
                try:
                    with Image.open(path) as im: data["images"][key]={"w":im.width,"h":im.height}
                except Exception as exc: errors.append(key+": "+str(exc))
            if a.image_output and path.suffix.lower() in (".png",".jpg",".jpeg"):
                try:
                    with Image.open(path) as im:
                        out=a.image_output/key;out.parent.mkdir(parents=True,exist_ok=True);im.save(out)
                except Exception as exc: errors.append(key+": "+str(exc))
    if a.exporter:
        for path in sorted((root/"xml_bin").rglob("*.bin")):
            try:
                output=subprocess.check_output([str(a.exporter.resolve()),str(path),str(a.fps)],text=True)
                group=json.loads(output)
                data["animations"][rel(path)]=group
            except Exception as exc: errors.append(rel(path)+": "+str(exc))
    # Split each animation composition into its own module to avoid giant scripts.
    for section in ("atlases","menus","templates","images"):
        (a.output/(section+".luau")).write_text("return "+lua(data[section])+"\n",encoding="utf-8")
    animdir=a.output/"AnimationData";animdir.mkdir(exist_ok=True)
    for old in animdir.glob("Anim_*.luau"): old.unlink()
    lookup={}
    for path,group in data["animations"].items():
        lookup[path]={}
        for name,comp in group.items():
            filename="Anim_"+str(sum(len(v) for v in lookup.values()))
            lookup[path][name]=filename
            (animdir/(filename+".luau")).write_text("return "+lua(comp)+"\n",encoding="utf-8")
    (a.output/"animations.luau").write_text("local dir=script.Parent.AnimationData\nlocal result={}\nfor path,group in pairs("+lua(lookup)+") do\n result[path]={}\n for name,module in pairs(group) do result[path][name]=require(dir[module]) end\nend\nreturn result\n",encoding="utf-8")
    (animdir/"init.meta.json").write_text('{"className":"Folder"}',encoding="utf-8")
    (a.output/"init.luau").write_text("return {atlases=require(script.atlases),menus=require(script.menus),templates=require(script.templates),images=require(script.images),animations=require(script.animations)}\n",encoding="utf-8")
    (a.output.parent/"asset-manifest.json").write_text(json.dumps(sorted(manifest),indent=2),encoding="utf-8")
    (a.output.parent/"conversion-warnings.txt").write_text("\n".join(errors),encoding="utf-8")
    print("Converted",len(data["atlases"]),"atlases,",len(data["menus"]),"menus,",len(data["animations"]),"animation files;",len(errors),"warnings")
if __name__=="__main__": main()
