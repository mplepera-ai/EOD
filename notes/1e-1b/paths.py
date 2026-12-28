"""Intersect every distinct observed travel segment with fixture obstacles."""
import sys
from pathlib import Path
from stats import read


def box(a,b,x,z,width,height):
    lo,hi=0,1
    for start,end,c,r in zip(a,b,(x,z),(width,height)):
        if end==start:
            if abs(start-c)>r:
                return False
        else:
            u,v=sorted(((c-r-start)/(end-start),(c+r-start)/(end-start)))
            lo,hi=max(lo,u),min(hi,v)
            if lo>hi:
                return False
    return True


def disk(a,b,x,z,r):
    dx,dz=b[0]-a[0],b[1]-a[1]
    t=min(1,max(0,((x-a[0])*dx+(z-a[1])*dz)/(dx*dx+dz*dz)))
    return (a[0]+dx*t-x)**2+(a[1]+dz*t-z)**2<r*r


def route(frames):
    seen=set()
    crossings=0
    for t,row in enumerate(frames[1:],1):
        active=set()
        for i,v in row.items():
            pos=tuple(v[4])
            if v[2]=="arrived":
                assert pos not in active, (t,i,"double booking")
                active.add(pos)
            a,b=tuple(frames[t-1][i][4]),pos
            if a==b:
                continue
            crossings+=1
            if (a,b) in seen:
                continue
            seen.add((a,b))
            for side in [-1,1]:
                for front in [-1,1]:
                    for x,z in [(2500,front*2200-100),(3400,front*2200+100)]:
                        assert not box(a,b,x*side,z,290,260), (t,i,a,b,"house")
                for x,z in [(-2000,-1000),(0,1000),(2000,-1000)]:
                    assert not box(a,b,x+side*785,z,40,755), (t,i,a,b,"fence")
            for x,z,r in [(0,-1200,355),(-1600,900,490),(-900,0,135),(0,0,135),(900,0,135)]:
                assert not disk(a,b,x,z,r), (t,i,a,b,"mill, pond or stone")
    return crossings,len(seen)


if __name__=="__main__":
    for name in sys.argv[2:] or ["village-rain","village-silence","village-repeat"]:
        frames,_=read(Path(sys.argv[1]),name)
        print(name,*route(frames))
