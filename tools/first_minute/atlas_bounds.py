"""Generate StoryArt cuts from original sheets. Run from repository root.
python3 tools/first_minute/atlas_bounds.py --source 2cbdbe1
For replacement artwork supply a Git revision containing the unmoved masters.
All edits are integer translations. No resizing, interpolation or alpha edits.
"""
import argparse
from hashlib import sha256
from io import BytesIO
import subprocess
from PIL import Image
from scipy import ndimage as ndi
import numpy as np
from pathlib import Path
ids='party_sheet foes_meadow foes_magic foes_elements bosses_royal bosses_avalon story_cast extra_cast hero_sheet'.split()
def group(a,m):
 im,n=ndi.label(a>=128,np.ones((3,3)))
 sz=np.bincount(im.ravel()); boxes=ndi.find_objects(im)
 idx=sz[1:].argsort()[::-1]+1
 def center(i):
  y,x=boxes[i-1];return ((x.start+x.stop)/2,(y.start+y.stop)/2)
 by_y=sorted(idx[:m],key=lambda i:center(i)[1])
 order=sum([sorted(by_y[k:k+4],key=lambda i:center(i)[0]) for k in range(0,m,4)],[])
 take=np.zeros(n+1,int);take[order]=np.arange(1,m+1)
 for i in idx[m:]:
  x,y=center(i)
  def distance(j):
   v,u=boxes[j-1]
   return max(0,u.start-x,x-u.stop)**2+max(0,v.start-y,y-v.stop)**2
  take[i]=take[min(order,key=distance)]
 return take[im]
def bounds(g):
 return np.array([[x.start-1,y.start-1,x.stop+1,y.stop+1] for y,x in ndi.find_objects(g)])

def shifts(rects, width):
    # Maintain row order, moving only a touching edge or an interlocked pair.
    offsets = np.zeros(len(rects), dtype=int)
    for start in range(0, len(rects), 4):
        right = width
        for k in reversed(range(start, start+4)):
            offsets[k] = min(0, right - rects[k,2])
            right = rects[k,0] + offsets[k]
        left = 0
        for k in range(start,start+4):
            offsets[k] = max(offsets[k], left - rects[k,0])
            left = rects[k,2] + offsets[k]
        assert left <= width
    return offsets


def translate(image, labels, delta, name):
    # Move connected drawings and their soft fringe as intact pixel runs.
    # Complete the permutation with the displaced empty gutter pixels.
    h,w = labels.shape
    nearest = ndi.distance_transform_edt(labels == 0, return_distances=False, return_indices=True)
    owners = labels[tuple(nearest)]
    moved = image.copy().reshape(-1,4)
    original = image.reshape(-1,4)
    # Include fringe pixels wherever a second drawing does not approach.
    distance = ndi.distance_transform_edt(labels == 0)
    occupied = np.zeros(h*w, bool)
    sources = np.zeros(h*w, bool)
    for radius in range(5):
        src = np.flatnonzero((distance <= radius) & ~sources.reshape(h,w))
        dst = src + delta[owners.ravel()[src]-1]
        inside = (dst // w == src // w)
        src,dst = src[inside],dst[inside]
        keep = ~occupied[dst]
        src,dst = src[keep],dst[keep]
        unique,first = np.unique(dst,return_index=True)
        if radius == 0:
            assert len(unique) == np.count_nonzero(labels)
        sources[src[first]] = True
        occupied[unique] = True
        moved[unique] = original[src[first]]
    moved[sources & ~occupied] = original[occupied & ~sources]
    assert np.array_equal(np.sort(moved.view('u4').ravel()),np.sort(original.view('u4').ravel()))
    for i,d in enumerate(delta):
        src = np.flatnonzero(labels == i+1)
        assert np.array_equal(original[src],moved[src+d])
        if d:
            print(name,i,'dx',d,len(src),sha256(original[src].tobytes()).hexdigest())
    return moved.reshape(image.shape)


def build(name, source):
    path = Path('assets/illustrated')/(name+'.png')
    raw = subprocess.check_output(['git','show',source+':'+str(path)])
    image = np.array(Image.open(BytesIO(raw)).convert('RGBA'))
    h,w = image.shape[:2]
    labels = group(image[:,:,3],8 if name in ('extra_cast','hero_sheet') else 16)
    rects = bounds(labels)
    delta = shifts(rects,w)
    rects[:,::2] += delta[:,None]
    if delta.any():
        image = translate(image, labels, delta, name)
    mask = np.zeros((h,w),bool)
    a = image[:,:,3] >= 128
    for x,y,u,v in rects:
        assert 0 <= x < u <= w and 0 <= y < v <= h
        assert not mask[y:v,x:u].any()
        assert not a[[y,v-1],x:u].any() and not a[y:v,[x,u-1]].any()
        mask[y:v,x:u] = True
    assert mask[a].all()
    if delta.any():
        Image.fromarray(image).save(path)
        assert np.array_equal(np.array(Image.open(path)),image)
    else:
        assert np.array_equal(np.array(Image.open(path).convert("RGBA")),image)
    result = []
    for (x,y,u,v), d in zip(rects,delta):
        result.append(f'[{x}, {y}, {u-x}, {v-y}, {d}]')
    return [', '.join(result[i:i+4]) for i in range(0,len(result),4)]


if __name__ == '__main__':
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--source',required=True)
    args = parser.parse_args()
    catalog = Path('ui/illustrated/art_catalog.gd')
    lines = ['const CAST_CUTS := {']
    for name in ids:
        lines.append(f'	"{name}": [')
        lines.extend('		'+row+',' for row in build(name,args.source))
        lines.append('	],')
    lines.append('}')
    text = catalog.read_text()
    start = text.index('const CAST_CUTS :=')
    end = text.index(chr(10)+ '}',start)+2
    catalog.write_text(text[:start]+chr(10).join(lines)+text[end:])
