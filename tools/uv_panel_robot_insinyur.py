"""Give the Engineer Bot roof a unique UV island while retaining the old atlas."""
import re

import numpy as np

from impor_medium_tank import load_glb
from impor_unit_fraksi1 import accessor
from siapkan_kamuflase_fraksi1 import write_glb


def slot_for(model, game, size, raster):
    doc, blob = load_glb(model)
    occupied=np.zeros((256,256),bool)
    for mesh in doc["meshes"]:
        for prim in mesh["primitives"]:
            uv=accessor(doc,blob,prim["attributes"]["TEXCOORD_0"])
            ids=accessor(doc,blob,prim["indices"]).reshape(-1,3)
            for face in ids:
                mask=raster(uv[face],256)
                if mask:
                    occupied[mask[0],mask[1]]=True
    lod=game/"objects3d/lod"
    info=(lod/"index.lua").read_text(encoding="utf8")
    match=re.search(r'robot_insinyur = \{parts = \{[^}]+}, vertices = (\d+), indices = (\d+)}',info)
    nv,ni=map(int,match.groups())
    raw=(lod/"robot-insinyur.bin").read_bytes()
    assert len(raw)==(nv*9+ni)*4
    v=np.frombuffer(raw,dtype="<f4",count=nv*9).reshape((-1,9))
    faces=np.frombuffer(raw,dtype="<u4",count=ni,offset=nv*36).reshape((-1,3))
    coords=v[:,6:8].copy()
    coords[:,1]=1-coords[:,1]
    for face in faces:
        mask=raster(coords[face],256)
        if mask:
            occupied[mask[0],mask[1]]=True
    density=size//256
    width,height=40,28
    for y in range(4,256-height-4,2):
        for x in range(4,256-width-4,2):
            if not occupied[y-4:y+height+4,x-4:x+width+4].any():
                return x*density,y*density,width*density,height*density
    raise ValueError("No unused UV tile for Engineer Bot roof")


def pixels_from(image, uv):
    xy=uv*np.array(image.shape[:2][::-1])-.5
    xy=np.clip(xy,0,np.array(image.shape[:2][::-1])-1.001)
    indices=np.floor(xy).astype(int)
    x,y=indices.T
    wx,wy=(xy-indices).T
    out=(image[y,x]*(1-wx[:,None]) + image[y,x+1]*wx[:,None])*(1-wy[:,None])
    out+=(image[y+1,x]*(1-wx[:,None]) + image[y+1,x+1]*wx[:,None])*wy[:,None]
    return np.rint(out).astype(np.uint8)


def remap_roof(source, target, game, tex1, tex2, size, raster):
    x,y,w,h=slot_for(source,game,size,raster)
    doc, blob=load_glb(source)
    data=bytearray(blob[:doc["buffers"][0]["byteLength"]])
    node,=(n for n in doc["nodes"] if n["name"]=="atas")
    primitive,=doc["meshes"][node["mesh"]]["primitives"]
    attributes=primitive["attributes"]
    p=accessor(doc,blob,attributes["POSITION"]).copy()
    n=accessor(doc,blob,attributes["NORMAL"]).copy()
    uv=accessor(doc,blob,attributes["TEXCOORD_0"]).copy()
    f=accessor(doc,blob,primitive["indices"]).reshape(-1,3).copy()
    world=(p[f]+np.asarray(node["translation"]))/8
    normal=np.cross(world[:,1]-world[:,0],world[:,2]-world[:,0])
    area=np.linalg.norm(normal,axis=1)
    found=np.where((area>.24)&(normal[:,2]>.93*area)&(world[:,:,2].min(axis=1)>2.23))[0]
    assert len(found)==2,found
    old_ids=f[found]
    verts=np.unique(old_ids)
    assert len(verts)==4
    xyz=world[found,:,:2]
    lower=xyz.min(axis=(0,1))
    span=xyz.max(axis=(0,1))-lower
    margin=12
    dest=np.array([x+margin,y+margin])+(xyz-lower)/span*np.array([w-2*margin,h-2*margin])
    uv2=dest/size

    # Sample original surface through the old UV, including the tile margin.
    # The two coplanar triangles form one rectangle and share one affine map.
    world_uv=xyz.reshape((-1,2))
    old_uv=uv[old_ids].reshape((-1,2))
    affine=np.linalg.lstsq(np.column_stack((world_uv,np.ones(len(world_uv)))),old_uv,rcond=None)[0]
    assert np.max(np.abs(np.column_stack((world_uv,np.ones(len(world_uv))))@affine-old_uv))<1e-5
    yy,xx=np.mgrid[y:y+h,x:x+w]
    inside=(np.stack((xx+.5,yy+.5),axis=-1)-(x+margin,y+margin))/(w-2*margin,h-2*margin)
    k=(lower+np.clip(inside,0,1)*span).reshape((-1,2))
    atlas_coords=np.column_stack((k,np.ones(len(k))))@affine
    for image in (tex1,tex2):
        copied=pixels_from(image,atlas_coords)
        image[y:y+h,x:x+w]=copied.reshape(h,w,4)

    by_vertex={i:uv2[a,b] for a,row in enumerate(old_ids) for b,i in enumerate(row)}
    new_ids={i:j for j,i in enumerate(verts,len(p))}
    f[found]=np.vectorize(new_ids.__getitem__)(old_ids)
    uv_new=np.vstack((uv,np.array([by_vertex[i] for i in verts])))
    p_new=np.vstack((p,p[verts]))
    n_new=np.vstack((n,n[verts]))
    assert np.array_equal(p_new[f],p[accessor(doc,blob,primitive["indices"]).reshape(-1,3)])
    assert np.array_equal(n_new[f],n[accessor(doc,blob,primitive["indices"]).reshape(-1,3)])

    def add(values, kind, component, bounds=False):
        values=np.asarray(values,dtype="<u4" if component==5125 else "<f4")
        data.extend(b"\0"*(-len(data)%4))
        view={"buffer":0,"byteOffset":len(data),"byteLength":values.nbytes}
        data.extend(values.tobytes())
        vi=len(doc["bufferViews"])
        doc["bufferViews"].append(view)
        entry=dict(bufferView=vi,componentType=component,count=len(values),type=kind)
        if bounds:
            entry.update(min=values.min(0).tolist(),max=values.max(0).tolist())
        i=len(doc["accessors"])
        doc["accessors"].append(entry)
        return i

    assert set(attributes)=={"POSITION","NORMAL","TEXCOORD_0"}
    attributes.update(POSITION=add(p_new,"VEC3",5126,True),NORMAL=add(n_new,"VEC3",5126),
                      TEXCOORD_0=add(uv_new,"VEC2",5126))
    primitive["indices"]=add(f.reshape(-1),"SCALAR",5125)
    doc["buffers"][0]["byteLength"]=len(data)
    write_glb(target,doc,data)
    return dict(roof_faces=len(found),duplicate_uv_vertices=len(verts),xywh=[x,y,w,h])
